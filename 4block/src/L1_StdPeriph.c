// Separate Keil target. STSW-STM32065, STM32F40_41xxx.
#include "stm32f4xx_gpio.h"
#include "stm32f4xx_rcc.h"
int main(void){
    GPIO_InitTypeDef out;
    RCC_AHB1PeriphClockCmd(RCC_AHB1Periph_GPIOD,ENABLE);
    GPIO_StructInit(&out);
    out.GPIO_Pin=GPIO_Pin_12|GPIO_Pin_13|GPIO_Pin_14|GPIO_Pin_15;
    out.GPIO_Mode=GPIO_Mode_OUT;
    out.GPIO_OType=GPIO_OType_PP;
    out.GPIO_PuPd=GPIO_PuPd_NOPULL;
    GPIO_Init(GPIOD,&out);
    for(unsigned i=0;;i++){
        GPIO_ResetBits(GPIOD,out.GPIO_Pin);
#ifdef DEMO
        if(!(i&1)) GPIO_SetBits(GPIOD,GPIO_Pin_14);
#else
        GPIO_SetBits(GPIOD,(uint16_t)(GPIO_Pin_12<<(i&3)));
#endif
        for(volatile unsigned j=0;j<6000000;j++){}
    }
}
