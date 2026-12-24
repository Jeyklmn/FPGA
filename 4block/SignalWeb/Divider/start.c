typedef void (*isr)(void);
void run(void), SysTick_Handler(void), EXTI0_IRQHandler(void), TIM2_IRQHandler(void);
extern unsigned _data,_edata,_load,_bss,_end;
static void fault(void){for(;;){}}
void reset407(void){
    unsigned *src=&_load;
    for(unsigned *p=&_data;p<&_edata;p++) *p=*src++;
    for(unsigned *p=&_bss;p<&_end;p++) *p=0;
    run();
    fault();
}
__attribute__((section(".vectors"),used))
const isr vectors[98]={
 [0]=(isr)0x20020000,[1]=reset407,[2 ... 14]=fault,[15]=SysTick_Handler,
 [16 ... 21]=fault,[22]=EXTI0_IRQHandler,[23 ... 43]=fault,
 [44]=TIM2_IRQHandler,[45 ... 97]=fault
};
