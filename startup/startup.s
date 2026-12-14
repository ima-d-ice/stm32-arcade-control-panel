.syntax unified
.cpu cortex-m4
.thumb

.section .isr_vector, "a", %progbits

.balign 4

.global g_vector_table
g_vector_table:

    .word _estack
    .word Reset_Handler
    .word NMI_Handler
    .word HardFault_Handler
    .word MemManage_Handler
    .word BusFault_Handler
    .word UsageFault_Handler
    
    .word 0
    .word 0
    .word 0
    .word 0
    
    .word SVC_Handler
    .word DebugMon_Handler
    
    .word 0
    
    .word PendSV_Handler
    .word SysTick_Handler
    .word Default_Handler  /* WWDG */
    .word Default_Handler  /* EXTI16 / PVD */
    .word Default_Handler  /* EXTI21 / TAMP_STAMP */
    .word Default_Handler  /* EXTI22 / RTC_WKUP */
    .word Default_Handler  /* FLASH */
    .word Default_Handler  /* RCC */
    .word Default_Handler  /* EXTI0 */
    .word Default_Handler  /* EXTI1 */
    .word Default_Handler  /* EXTI2 */
    .word Default_Handler  /* EXTI3 */
    .word Default_Handler  /* EXTI4 */
    .word Default_Handler  /* DMA1_Stream0 */
    
    /* IRQ 12–18 */

    .word Default_Handler       /* 12: DMA1_Stream1 */
    .word Default_Handler       /* 13: DMA1_Stream2 */
    .word Default_Handler       /* 14: DMA1_Stream3 */
    .word Default_Handler       /* 15: DMA1_Stream4 */
    .word Default_Handler       /* 16: DMA1_Stream5 */
    .word Default_Handler       /* 17: DMA1_Stream6 */
    .word ADC_IRQHandler        /* 18: ADC */

    /* IRQ 19–22: Reserved */

    .word 0
    .word 0
    .word 0
    .word 0

    /* IRQ 23–30 */

    .word Default_Handler       /* 23: EXTI9_5 */
    .word Default_Handler       /* 24: TIM1_BRK_TIM9 */
    .word Default_Handler       /* 25: TIM1_UP_TIM10 */
    .word Default_Handler       /* 26: TIM1_TRG_COM_TIM11 */
    .word Default_Handler       /* 27: TIM1_CC */
    .word TIM2_IRQHandler       /* 28: TIM2 */
    .word Default_Handler       /* 29: TIM3 */
    .word Default_Handler       /* 30: TIM4 */

    /* IRQ 31–38 */

    .word I2C1_EV_IRQHandler    /* 31: I2C1 Event */
    .word I2C1_ER_IRQHandler    /* 32: I2C1 Error */
    .word Default_Handler       /* 33: I2C2 Event */
    .word Default_Handler       /* 34: I2C2 Error */
    .word Default_Handler       /* 35: SPI1 */
    .word Default_Handler       /* 36: SPI2 */
    .word Default_Handler       /* 37: USART1 */
    .word USART2_IRQHandler     /* 38: USART2 */

    .word 0                     /* 39: Reserved */

    .word EXTI15_10_IRQHandler  /* 40: EXTI15_10 */
    .word Default_Handler       /* 41: RTC Alarm */
    .word Default_Handler       /* 42: OTG FS Wakeup */

    /* IRQ 43–46: Reserved */

    .word 0
    .word 0
    .word 0
    .word 0

    /* IRQ 47–55 */

    .word Default_Handler       /* 47: DMA1_Stream7 */
    .word 0                     /* 48: Reserved */
    .word Default_Handler       /* 49: SDIO */
    .word Default_Handler       /* 50: TIM5 */
    .word Default_Handler       /* 51: SPI3 */

    /* IRQ 52–55: Reserved */

    .word 0
    .word 0
    .word 0
    .word 0

    /* IRQ 56–66 */

    .word Default_Handler       /* 56: DMA2_Stream0 */
    .word Default_Handler       /* 57: DMA2_Stream1 */
    .word Default_Handler       /* 58: DMA2_Stream2 */
    .word Default_Handler       /* 59: DMA2_Stream3 */
    .word Default_Handler       /* 60: DMA2_Stream4 */

    /* IRQ 61–66: Reserved */

    .word 0
    .word 0
    .word 0
    .word 0
    .word 0
    .word 0

    /* IRQ 67–73 */

    .word Default_Handler       /* 67: OTG FS */
    .word Default_Handler       /* 68: DMA2_Stream5 */
    .word Default_Handler       /* 69: DMA2_Stream6 */
    .word Default_Handler       /* 70: DMA2_Stream7 */
    .word Default_Handler       /* 71: USART6 */
    .word Default_Handler       /* 72: I2C3 Event */
    .word Default_Handler       /* 73: I2C3 Error */

    /* IRQ 74–80: Reserved */

    .word 0
    .word 0
    .word 0
    .word 0
    .word 0
    .word 0
    .word 0

    /* IRQ 81–84 */

    .word Default_Handler       /* 81: FPU */
    .word 0                     /* 82: Reserved */
    .word 0                     /* 83: Reserved */
    .word Default_Handler       /* 84: SPI4 */

    .size g_vector_table, . - g_vector_table
    
.section .text.Reset_Handler, "ax", %progbits

.global Reset_Handler
.type Reset_Handler, %function
.thumb_func

Reset_Handler:
    b .
    
.extern _sidata
.extern _sdata
.extern _edata
.extern _sbss
.extern _ebss
.extern main

    /* Copy .data from Flash to SRAM */

    ldr r0, =_sidata
    ldr r1, =_sdata
    ldr r2, =_edata

data_copy:
    cmp r1, r2
    bcs bss_init

    ldr r3, [r0], #4
    str r3, [r1], #4
    b data_copy


    /* Clear .bss */

bss_init:
    ldr r1, =_sbss
    ldr r2, =_ebss
    movs r3, #0

bss_clear:
    cmp r1, r2
    bcs call_main

    str r3, [r1], #4
    b bss_clear


    /* Enter application */

call_main:
    bl main

halt:
    b halt
    
.section .text.Default_Handler, "ax", %progbits

.global Default_Handler
.type Default_Handler, %function
.thumb_func

Default_Handler:
    b Default_Handler
    
    
.weak NMI_Handler
.thumb_set NMI_Handler, Default_Handler

.weak HardFault_Handler
.thumb_set HardFault_Handler, Default_Handler

.weak MemManage_Handler
.thumb_set MemManage_Handler, Default_Handler

.weak BusFault_Handler
.thumb_set BusFault_Handler, Default_Handler

.weak UsageFault_Handler
.thumb_set UsageFault_Handler, Default_Handler

.weak SVC_Handler
.thumb_set SVC_Handler, Default_Handler

.weak PendSV_Handler
.thumb_set PendSV_Handler, Default_Handler

.weak SysTick_Handler
.thumb_set SysTick_Handler, Default_Handler

.weak DebugMon_Handler
.thumb_set DebugMon_Handler, Default_Handler
.weak ADC_IRQHandler
.thumb_set ADC_IRQHandler, Default_Handler

.weak TIM2_IRQHandler
.thumb_set TIM2_IRQHandler, Default_Handler

.weak I2C1_EV_IRQHandler
.thumb_set I2C1_EV_IRQHandler, Default_Handler

.weak I2C1_ER_IRQHandler
.thumb_set I2C1_ER_IRQHandler, Default_Handler

.weak USART2_IRQHandler
.thumb_set USART2_IRQHandler, Default_Handler

.weak EXTI15_10_IRQHandler
.thumb_set EXTI15_10_IRQHandler, Default_Handler