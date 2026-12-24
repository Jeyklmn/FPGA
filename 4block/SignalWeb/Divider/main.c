#include "lwip/init.h"
#include "lwip/timeouts.h"
#include "lwip/etharp.h"
#include "lwip/tcp.h"
#include "netif/ethernet.h"
#include <string.h>
#include "board.h"
#include "page.h"
#include "signal.h"

#define ADC 0x40012000u
#define DAC 0x40007400u
#define TIM 0x40000000u
#define PB 0x40020400u
#define PC 0x40020800u
static volatile u32 config=0x2011; // K=2, internal test, ratio
static volatile u16 history[512][3];
static volatile u32 cursor, flags;
static void wait_ms(u32 n){u32 t=ms;while(ms-t<n){}}
static void clock84(void){
    R(0x40023c00)=BIT(8)|BIT(9)|BIT(10)|2;
    while((R(0x40023c00)&7)!=2){}
    R(RCC+4)=16|(336<<6)|(1<<16)|(7<<24);
    R(RCC)|=BIT(24);
    while(!(R(RCC)&BIT(25))){}
    R(RCC+8)=(4<<10)|(4<<13)|2;
    while((R(RCC+8)&12)!=8){}
    R(0xe000e014)=83999;R(0xe000e018)=0;
}
static void signals(void){
    analog4();
    AH|=6; AP1|=BIT(29)|1; AP2|=BIT(8)|BIT(9);(void)AP2;
    R(A)|=3<<6; R(PC)|=3<<4; // PA3 ADC1_IN3, PC2 ADC2_IN12
    R(A+12)&=~(3u<<6); R(PC+12)&=~(3u<<4);
    R(ADC+0x304)=6; // dual regular simultaneous, ADC clock 21 MHz
    R(ADC+0x34)=3; R(ADC+0x134)=12;
    R(ADC+0x10)=5<<9; R(ADC+0x10c)=5<<6;
    R(ADC+0x108)=1; R(ADC+8)=1;
    R(DAC)=1;
    wait_ms(2);
    R(ADC+8)|=BIT(30);
    R(TIM+44)=8399; R(TIM+20)=1; R(TIM+16)=0;
    R(TIM+12)=1; IRQ(28); R(TIM)=1; // 84 MHz / 8400 = 10 kHz
}
void TIM2_IRQHandler(void){
    static u32 phase, edges, high, square;
    R(TIM+16)=0;
    u32 cfg=config,k=cfg>>12, mode=cfg&15;
    u32 a=R(ADC+0x4c)&4095,b=R(ADC+0x14c)&4095;
    R(ADC+8)|=BIT(30);
    if(cfg&16){
        phase=(phase+1)%100;
        a=400+48*(phase<50?phase:100-phase);
        b=phase%50<25?800:1600;
    }
    u32 status=0,y;
    if(mode==4){
        if(a<1800)high=0;
        if(!high && a>2300){
            high=1;
            if(++edges>=k)edges=0;
            square=edges<(k+1)/2;
        }
        y=square?3600:400;
    }else{
        edges=high=square=0;
        y=calculate(a,b,mode,k,&status);
    }
    R(DAC+8)=y;
    flags|=status;
    u32 i=cursor;
    history[i][0]=a;history[i][1]=b;history[i][2]=y;
    cursor=(i+1)&511;
}

#define ETH 0x40028000u
#define DMA (ETH+0x1000)
#define OWN BIT(31)
#define N 4
typedef struct {volatile u32 stat,len,buf,next;} desc;
static desc rx[N],tx[N];
static u8 rb[N][1536],tb[N][1536];
static u32 ri,ti,phy;
static struct netif nic;
static u8 mac[6]={2,0x40,0x70,0,0,0};
u32 sys_now(void){return ms;}
unsigned net_random(void){
    static u32 seed;
    seed=1664525u*(seed^R(0xe000e018)^R(0x1fff7a10))+1013904223u;
    return seed;
}
static void barrier(void){__asm volatile("dmb":::"memory");}
static void af11(u32 port,u32 pin){
    u32 reg=port+32+4*(pin/8),shift=(pin%8)*4;
    R(reg)=(R(reg)&~(15u<<shift))|(11u<<shift);
    R(port+8)|=3u<<(2*pin);
    R(port)=(R(port)&~(3u<<(2*pin)))|(2u<<(2*pin));
}
static int busy(u32 addr){
    u32 t=ms;
    while(R(addr)&1)if(ms-t>50)return 1;
    return 0;
}
static int mdio(u32 reg,int val){
    if(busy(ETH+16))return -1;
    if(val>=0)R(ETH+20)=val;
    R(ETH+16)=(phy<<11)|(reg<<6)|1|(val>=0?2:0); // HCLK / 42
    if(busy(ETH+16))return -1;
    return R(ETH+20)&65535;
}
static void setup_eth(void){
    R(0x40013804)|=BIT(23);
    af11(A,1); af11(A,2); af11(A,7);
    af11(PB,11); af11(PB,12); af11(PB,13);
    af11(PC,1); af11(PC,4); af11(PC,5);
    AH|=7u<<25;(void)AH;
    R(DMA)=1;
    if(busy(DMA)){for(;;)leds(RED);}
    wait_ms(100);
    for(phy=0;phy<32;phy++)
        if(mdio(2,-1)==0x2000 && (mdio(3,-1)&0xfff0)==0x5c90)break;
    if(phy==32){for(;;)leds(RED|ORANGE);}
    mdio(0x17,mdio(0x17,-1)|BIT(5));
    mdio(0,0x1200);
    for(u32 i=0;i<N;i++){
        rx[i]=(desc){OWN,BIT(14)|1536,(u32)rb[i],(u32)&rx[(i+1)%N]};
        tx[i]=(desc){BIT(20),0,(u32)tb[i],(u32)&tx[(i+1)%N]};
    }
    for(u32 i=3;i<6;i++)mac[i]=*(volatile u8*)(0x1fff7a10u+i-3);
    R(ETH+0x40)=mac[4]|(mac[5]<<8);
    R(ETH+0x44)=mac[0]|(mac[1]<<8)|(mac[2]<<16)|((u32)mac[3]<<24);
    R(DMA)=BIT(16)|(4<<8);
    R(DMA+12)=(u32)rx; R(DMA+16)=(u32)tx;
    R(DMA+24)=BIT(21)|BIT(25);
}
static void link_check(void){
    int s=mdio(16,-1); // PHYSTS
    if(s<0 || !(s&1)){
        if(netif_is_link_up(&nic))netif_set_link_down(&nic);
        leds(ORANGE);return;
    }
    if(!netif_is_link_up(&nic)){
        R(ETH)=BIT(2)|BIT(3)|((s&2)?0:BIT(14))|((s&4)?BIT(11):0);
        (void)R(ETH);wait_ms(1);
        R(DMA+24)|=BIT(13)|BIT(1);
        netif_set_link_up(&nic);
    }
    leds(GREEN|((config&16)?BLUE:0));
}
static err_t send_frame(struct netif *n,struct pbuf *p){
    desc *d=&tx[ti];
    if((d->stat&OWN)||p->tot_len>1536)return ERR_MEM;
    pbuf_copy_partial(p,tb[ti],p->tot_len,0);
    d->len=p->tot_len;
    barrier();d->stat=OWN|BIT(28)|BIT(29)|BIT(20);
    barrier();R(DMA+20)=BIT(2);R(DMA+4)=0;
    ti=(ti+1)%N;return ERR_OK;
}
static void receive_frame(void){
    desc *d=&rx[ri];u32 s=d->stat;
    if(s&OWN)return;
    barrier();
    u32 len=(s>>16)&0x3fff;
    if((s&(BIT(15)|BIT(9)|BIT(8)))==0x300 && len>=18 && len<=1536){
        struct pbuf *p=pbuf_alloc(PBUF_RAW,len-4,PBUF_POOL);
        if(p){
            if(pbuf_take(p,rb[ri],len-4)!=ERR_OK || nic.input(p,&nic)!=ERR_OK)pbuf_free(p);
        }
    }
    barrier();d->stat=OWN;barrier();
    ri=(ri+1)%N;R(DMA+20)=BIT(7);R(DMA+8)=0;
}
static err_t net_init(struct netif *n){
    n->name[0]='e';n->name[1]='0';n->mtu=1500;
    n->hwaddr_len=6;memcpy(n->hwaddr,mac,6);
    n->flags=NETIF_FLAG_BROADCAST|NETIF_FLAG_ETHARP|NETIF_FLAG_ETHERNET;
    n->output=etharp_output;n->linkoutput=send_frame;return ERR_OK;
}

// One HTTP request per connection. Accumulate fragmented request lines.
typedef struct {char line[96];u32 used,age,active;} request;
static request slots[6];
static void release(void *arg,err_t e){if(arg)((request*)arg)->active=0;}
static err_t finish(struct tcp_pcb *c,void *arg){
    tcp_arg(c,0);tcp_err(c,0);tcp_recv(c,0);tcp_poll(c,0,0);
    release(arg,ERR_OK);
    if(tcp_close(c)!=ERR_OK){tcp_abort(c);return ERR_ABRT;}
    return ERR_OK;
}
static err_t timeout(void *arg,struct tcp_pcb *c){
    if(++((request*)arg)->age>=4)return finish(c,arg);
    return ERR_OK;
}
static err_t serve(void *arg,struct tcp_pcb *c,struct pbuf *p,err_t err){
    request *r=arg;
    if(!p)return finish(c,arg);
    u32 take=sizeof(r->line)-1-r->used;
    if(take>p->tot_len)take=p->tot_len;
    r->used+=pbuf_copy_partial(p,r->line+r->used,take,0);
    tcp_recved(c,p->tot_len);pbuf_free(p);
    char *s=r->line;s[r->used]=0;
    if(!strchr(s,10)&&r->used<95)return ERR_OK;
    static u16 snapshot[2+3*256];
    const void *body="Invalid request";u32 len=15;
    const char *header="HTTP/1.0 400 Bad Request\r\nConnection: close\r\n\r\n";
    if(!strncmp(s,"GET / HTTP/",11)){
        header="HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n";
        body=page;len=sizeof(page);
    }else{
        int valid=!strncmp(s,"GET /live HTTP/",15);
        if(!strncmp(s,"GET /set/",9) && r->used>=19 && !strncmp(s+13," HTTP/",6)
           && (s[9]=='1'||s[9]=='2'||s[9]=='4') && (s[10]=='0'||s[10]=='1')
           && s[11]>='0' && s[11]<='9' && s[12]>='0' && s[12]<='9'){
            u32 k=(s[11]-48)*10+s[12]-48;
            if(k>=2 && k<=32){
                config=(k<<12)|((s[10]-48)<<4)|(s[9]-48);valid=1;
            }
        }
        if(valid){
            header="HTTP/1.0 200 OK\r\nContent-Type: application/octet-stream\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n";
            snapshot[0]=config>>12 | ((config&31)<<8);
            __asm volatile("cpsid i":::"memory");
            snapshot[1]=flags;flags=0;
            __asm volatile("cpsie i":::"memory");
            u32 first=cursor+256;
            for(u32 i=0;i<256;i++)for(u32 j=0;j<3;j++)
                snapshot[2+i*3+j]=history[(first+i)&511][j];
            body=snapshot;len=sizeof(snapshot);
        }
    }
    if(tcp_write(c,header,strlen(header),TCP_WRITE_FLAG_COPY|TCP_WRITE_FLAG_MORE)!=ERR_OK ||
       tcp_write(c,body,len,TCP_WRITE_FLAG_COPY)!=ERR_OK){
        tcp_abort(c);return ERR_ABRT;
    }
    return finish(c,arg);
}
static err_t accept_client(void *arg,struct tcp_pcb *c,err_t e){
    if(!c)return ERR_MEM;
    for(u32 i=0;i<6;i++)if(!slots[i].active){
        slots[i]=(request){.active=1};tcp_arg(c,&slots[i]);tcp_err(c,release);
        tcp_recv(c,serve);tcp_poll(c,timeout,2);return ERR_OK;
    }
    tcp_abort(c);return ERR_ABRT;
}
void run(void){
    board();clock84();signals();setup_eth();lwip_init();
    ip4_addr_t ip,mask,gw;
    IP4_ADDR(&ip,192,168,10,40);IP4_ADDR(&mask,255,255,255,0);IP4_ADDR(&gw,0,0,0,0);
    netif_add(&nic,&ip,&mask,&gw,0,net_init,ethernet_input);
    netif_set_default(&nic);netif_set_up(&nic);
    struct tcp_pcb *c=tcp_new();
    if(!c || tcp_bind(c,IP_ADDR_ANY,80)!=ERR_OK || !(c=tcp_listen(c)))for(;;)leds(RED|BLUE);
    tcp_accept(c,accept_client);
    u32 last=ms-500;
    for(;;){
        if(ms-last>=500){last=ms;link_check();}
        receive_frame();sys_check_timeouts();
    }
}
