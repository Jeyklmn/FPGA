#include "calculator.h"

static int8_t plus(int8_t a, int8_t b)     { return a + b; }
static int8_t minus(int8_t a, int8_t b)    { return a - b; }
static int8_t multiply(int8_t a, int8_t b) { return a * b; }
static int8_t divide(int8_t a, int8_t b)   { return a / b; }

static int8_t calculate(enum mode mode, int8_t a, int8_t b)
{
    static int8_t (*const ops[])(int8_t, int8_t) = { plus, minus, multiply, divide };
    return ops[mode](a, b);
}