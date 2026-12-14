#include "gpio.h"

static gpio_status_t gpio_enable_clock(GPIO_TypeDef *port)
{
    if (port == GPIOA)
        RCC_AHB1ENR |= RCC_AHB1ENR_GPIOAEN;

    else if (port == GPIOB)
        RCC_AHB1ENR |= RCC_AHB1ENR_GPIOBEN;

    else if (port == GPIOC)
        RCC_AHB1ENR |= RCC_AHB1ENR_GPIOCEN;

    else
        return GPIO_ERROR_INVALID_PORT;

    (void)RCC_AHB1ENR;

    return GPIO_OK;
}

gpio_status_t gpio_init(
    GPIO_TypeDef *port,
    uint8_t pin,
    gpio_mode_t mode,
    gpio_output_type_t output_type,
    gpio_speed_t speed,
    gpio_pull_t pull,
    uint8_t alternate_function)
{
    if (pin > 15U)
        return GPIO_ERROR_INVALID_PIN;

    if (mode > GPIO_MODE_ANALOG ||
        output_type > GPIO_OPEN_DRAIN ||
        speed > GPIO_SPEED_HIGH ||
        pull > GPIO_PULL_DOWN ||
        alternate_function > 15U)
        return GPIO_ERROR_INVALID_CONFIG;

    gpio_status_t status = gpio_enable_clock(port);

    if (status != GPIO_OK)
        return status;

    uint32_t shift = (uint32_t)pin * 2U;
    uint32_t mask = 3U << shift;

    port->MODER &= ~mask;

    port->OTYPER =
        (port->OTYPER & ~(1U << pin)) |
        ((uint32_t)output_type << pin);

    port->OSPEEDR =
        (port->OSPEEDR & ~mask) |
        ((uint32_t)speed << shift);

    port->PUPDR =
        (port->PUPDR & ~mask) |
        ((uint32_t)pull << shift);

    if (mode == GPIO_MODE_AF)
    {
        uint32_t afr_shift = (uint32_t)(pin % 8U) * 4U;

        volatile uint32_t *afr =
            (pin < 8U) ? &port->AFRL : &port->AFRH;

        *afr =
            (*afr & ~(0xFU << afr_shift)) |
            ((uint32_t)alternate_function << afr_shift);
    }

    port->MODER |= (uint32_t)mode << shift;

    return GPIO_OK;
}

gpio_status_t gpio_write(
    GPIO_TypeDef *port,
    uint8_t pin,
    uint8_t state)
{
    if (pin > 15U)
        return GPIO_ERROR_INVALID_PIN;

    if (port != GPIOA && port != GPIOB && port != GPIOC)
        return GPIO_ERROR_INVALID_PORT;

    if (state)
        port->BSRR = 1U << pin;
    else
        port->BSRR = 1U << (pin + 16U);

    return GPIO_OK;
}

gpio_status_t gpio_read(
    GPIO_TypeDef *port,
    uint8_t pin,
    uint8_t *state)
{
    if (pin > 15U)
        return GPIO_ERROR_INVALID_PIN;

    if (port != GPIOA && port != GPIOB && port != GPIOC)
        return GPIO_ERROR_INVALID_PORT;

    if (state == 0)
        return GPIO_ERROR_INVALID_CONFIG;

    *state = (uint8_t)((port->IDR >> pin) & 1U);

    return GPIO_OK;
}

gpio_status_t gpio_toggle(
    GPIO_TypeDef *port,
    uint8_t pin)
{
    if (pin > 15U)
        return GPIO_ERROR_INVALID_PIN;

    if (port != GPIOA && port != GPIOB && port != GPIOC)
        return GPIO_ERROR_INVALID_PORT;

    if (port->ODR & (1U << pin))
        port->BSRR = 1U << (pin + 16U);
    else
        port->BSRR = 1U << pin;

    return GPIO_OK;
}