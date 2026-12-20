/* SPDX-License-Identifier: GPL-3.0-only */
#include "hollerith.h"

#define R12 0x800
#define R11 0x400
#define R0  0x200
#define RN(n) (1u << (9 - (n)))   /* rows 1..9 */

/* ASCII 0x20..0x5F (space through underscore). 0 = blank, HOLLERITH_INVALID = no code. */
static const uint16_t table[64] = {
    /* ' ' */ 0,                     /* '!' */ R11 | RN(2) | RN(8),
    /* '"' */ RN(7) | RN(8),         /* '#' */ RN(3) | RN(8),
    /* '$' */ R11 | RN(3) | RN(8),   /* '%' */ R0 | RN(4) | RN(8),
    /* '&' */ R12,                   /* ''' */ RN(5) | RN(8),
    /* '(' */ R12 | RN(5) | RN(8),   /* ')' */ R11 | RN(5) | RN(8),
    /* '*' */ R11 | RN(4) | RN(8),   /* '+' */ R12 | RN(6) | RN(8),
    /* ',' */ R0 | RN(3) | RN(8),    /* '-' */ R11,
    /* '.' */ R12 | RN(3) | RN(8),   /* '/' */ R0 | RN(1),
    /* '0'..'9' */ R0, RN(1), RN(2), RN(3), RN(4), RN(5), RN(6), RN(7), RN(8), RN(9),
    /* ':' */ RN(2) | RN(8),         /* ';' */ R11 | RN(6) | RN(8),
    /* '<' */ R12 | RN(4) | RN(8),   /* '=' */ RN(6) | RN(8),
    /* '>' */ R0 | RN(6) | RN(8),    /* '?' */ R0 | RN(7) | RN(8),
    /* '@' */ RN(4) | RN(8),
    /* A-I */ R12 | RN(1), R12 | RN(2), R12 | RN(3), R12 | RN(4), R12 | RN(5),
              R12 | RN(6), R12 | RN(7), R12 | RN(8), R12 | RN(9),
    /* J-R */ R11 | RN(1), R11 | RN(2), R11 | RN(3), R11 | RN(4), R11 | RN(5),
              R11 | RN(6), R11 | RN(7), R11 | RN(8), R11 | RN(9),
    /* S-Z */ R0 | RN(2), R0 | RN(3), R0 | RN(4), R0 | RN(5), R0 | RN(6),
              R0 | RN(7), R0 | RN(8), R0 | RN(9),
    /* '[' */ HOLLERITH_INVALID,     /* '\' */ HOLLERITH_INVALID,
    /* ']' */ HOLLERITH_INVALID,     /* '^' */ HOLLERITH_INVALID,
    /* '_' */ R0 | RN(5) | RN(8),
};

uint16_t hollerith_encode(char c)
{
    if (c == '|')
        return R12 | RN(7) | RN(8);
    if (c >= 'a' && c <= 'z')
        c = (char)(c - 'a' + 'A');
    if (c < 0x20 || c > 0x5F)
        return HOLLERITH_INVALID;
    return table[c - 0x20];
}

char hollerith_decode(uint16_t word)
{
    if (word == (R12 | RN(7) | RN(8)))
        return '|';
    for (int i = 0; i < 64; i++)
        if (table[i] == word)
            return (char)(0x20 + i);
    return '\0';
}

size_t hollerith_encode_card(const char *text, size_t len, uint16_t out[CARD_COLUMNS])
{
    size_t bad = 0;
    for (size_t i = 0; i < CARD_COLUMNS; i++) {
        uint16_t w = 0;
        if (i < len) {
            w = hollerith_encode(text[i]);
            if (w == HOLLERITH_INVALID) {
                w = 0;
                bad++;
            }
        }
        out[i] = w;
    }
    return bad;
}
