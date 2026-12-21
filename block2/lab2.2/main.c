#include "calculator.h"

static int8_t calculate(enum mode mode, int8_t a, int8_t b)
{
    switch (mode) {
        case PLUS:     return a + b;
        case MINUS:    return a - b;
        case MULTIPLY: return a * b;
        case DIVIDE:   return a / b;
    }
    return 0;
}