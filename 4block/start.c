// Standalone GNU Arm build. Do not add to a Keil project with a startup file.
typedef void (*isr)(void);
void run(void);
void SysTick_Handler(void);
void EXTI0_IRQHandler(void);
void fault(void){for(;;){}}
void ADC_IRQHandler(void) __attribute__((weak,alias("fault")));
void USART2_IRQHandler(void) __attribute__((weak,alias("fault")));
void reset407(void){
    for(volatile unsigned *p=(volatile unsigned*)0x20000000;p<(volatile unsigned*)0x20001000;++p)*p=0;
    run();
}
__attribute__((section(".vectors"),used))
const isr vectors[98]={
 [0]=(isr)0x20020000,[1]=reset407,[2 ... 14]=fault,[15]=SysTick_Handler,
 [16 ... 21]=fault,[22]=EXTI0_IRQHandler,[23 ... 33]=fault,[34]=ADC_IRQHandler,
 [35 ... 53]=fault,[54]=USART2_IRQHandler,[55 ... 97]=fault
};
