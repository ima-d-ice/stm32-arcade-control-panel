#ifndef GPIO_H
#define GPIO_H

#include <stdint.h>
#include "stm32f401.h"

typedef enum
{
    GPIO_MODE_INPUT  = 0,
    GPIO_MODE_OUTPUT = 1,
    GPIO_MODE_AF     = 2,
    GPIO_MODE_ANALOG = 3
} gpio_mode_t;

typedef enum
{
    GPIO_PUSH_PULL,
    GPIO_OPEN_DRAIN
} gpio_output_type_t;

typedef enum
{
    GPIO_SPEED_LOW,
    GPIO_SPEED_MEDIUM,
    GPIO_SPEED_FAST,
    GPIO_SPEED_HIGH
} gpio_speed_t;

typedef enum
{
    GPIO_NO_PULL,
    GPIO_PULL_UP,
    GPIO_PULL_DOWN
} gpio_pull_t;

typedef enum
{
    GPIO_OK = 0,
    GPIO_ERROR_INVALID_PORT,
    GPIO_ERROR_INVALID_PIN,
    GPIO_ERROR_INVALID_CONFIG
} gpio_status_t;

gpio_status_t gpio_init(
    GPIO_TypeDef *port,
    uint8_t pin,
    gpio_mode_t mode,
    gpio_output_type_t output_type,
    gpio_speed_t speed,
    gpio_pull_t pull,
    uint8_t alternate_function
);

gpio_status_t gpio_write(
    GPIO_TypeDef *port,
    uint8_t pin,
    uint8_t state
);

gpio_status_t gpio_read(
    GPIO_TypeDef *port,
    uint8_t pin,
    uint8_t *state
);

gpio_status_t gpio_toggle(
    GPIO_TypeDef *port,
    uint8_t pin
);

#endif