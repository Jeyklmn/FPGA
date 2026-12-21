#pragma once
#include "gpio.h"
#include <avr/pgmspace.h>
#include <avr/interrupt.h>
#include <util/atomic.h>

#define KEYS 0x3c
static volatile uint16_t ms;
static volatile uint8_t held, pressed;

// Timer0 CTC из lab2.3. Фильтруем каждую кнопку независимо.
ISR(TIMER0_COMPA_vect)
{
    static uint8_t count[6];
    ++ms;
    uint8_t diff = (~PIND ^ held) & KEYS;
    for (uint8_t i=2; i<=5; ++i) {
        if (!(diff & _BV(i))) count[i]=0;
        else if (++count[i] == 20) {
            count[i]=0;
            held ^= _BV(i);
            pressed |= held & _BV(i);
        }
    }
}

static void put(char c)
{
    // 38400 8N1. Timer1 отсчитывает 417 тактов на бит.
    // PD1 никогда не выдаёт активную единицу даже при смене режима.
    uint16_t bits = ((uint16_t)(uint8_t)c << 1) | 0x200;
    ATOMIC_BLOCK(ATOMIC_RESTORESTATE) {
        uint16_t deadline = TCNT1;
        for (uint8_t i=0; i<10; ++i) {
            if (bits & 1) {
                DDRD &= ~_BV(PD1);
                PORTD |= _BV(PD1);  // вход с подтяжкой
            } else {
                PORTD &= ~_BV(PD1);
                DDRD |= _BV(PD1);   // выход LOW
            }
            bits >>= 1;
            deadline += 417;
            while ((int16_t)(TCNT1 - deadline) < 0) {}
        }
    }
}
static void print_flash(PGM_P s)
{
    char c;
    while ((c=pgm_read_byte(s++))) put(c);
}
#define PRINT(s) print_flash(PSTR(s))

static void init_board(void)
{
    leds_init();
    DDRD &= ~KEYS;
    PORTD |= KEYS;
    DDRD &= ~_BV(PD1);
    UCSR0B=0;
    PORTD |= _BV(PD1);
    TCCR1A=0;
    TCCR1B=_BV(CS10);
    _delay_ms(2);
    TCCR0A=_BV(WGM01);
    OCR0A=249;
    TIMSK0=_BV(OCIE0A);
    TCCR0B=_BV(CS01)|_BV(CS00);
    sei();
}

// Возвращаем все фронты нажатия с предыдущего кадра.
static uint8_t frame(uint16_t period)
{
    static uint16_t last;
    uint16_t now;
    do {
        ATOMIC_BLOCK(ATOMIC_RESTORESTATE) { now=ms; }
    } while ((uint16_t)(now-last)<period);
    last=now;
    uint8_t keys;
    ATOMIC_BLOCK(ATOMIC_RESTORESTATE) { keys=pressed; pressed=0; }
    return keys;
}

static void header(uint16_t score)
{
    PRINT("\033[HScore ");
    for (uint16_t n=10000;n;n/=10) put('0'+score/n%10);
    PRINT("\033[K\r\n");
    leds_write(score);
}
