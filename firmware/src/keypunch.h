/* SPDX-License-Identifier: GPL-3.0-only
 *
 * Keypunch logic for the K-29 (and the P-80's front-panel keys).
 * Hardware-independent: it decides what to punch and when; the caller's
 * callbacks drive the punch module and the transport.
 *
 * Program card (IBM 029 "program 1" rows), one 12-bit word per column:
 *   row 12  field definition: this column continues the field started to its left
 *   row 11  (first column of a field) start automatic skip
 *   row 0   (first column of a field) start automatic duplication
 *   row 1   alphabetic shift for this column; columns without it are numeric
 * A column with no row-12 punch starts a new field.
 */
#ifndef PUNCHLINE_KEYPUNCH_H
#define PUNCHLINE_KEYPUNCH_H

#include <stdbool.h>
#include <stdint.h>
#include "hollerith.h"

#define KP_PROG_FIELD 0x800 /* row 12 */
#define KP_PROG_SKIP  0x400 /* row 11 */
#define KP_PROG_DUP   0x200 /* row 0  */
#define KP_PROG_ALPHA 0x100 /* row 1  */

typedef struct {
    /* Punch `word` (12-bit) into column `col` (0..79) of the card at the punch. */
    void (*punch)(void *ctx, int col, uint16_t word);
    /* Card released: it moves on to the read station. */
    void (*eject)(void *ctx, const uint16_t card[CARD_COLUMNS]);
    void *ctx;
} kp_io_t;

typedef enum {
    KP_OK = 0,
    KP_ERR_NO_CARD,        /* nothing at the punch: press FEED */
    KP_ERR_END_OF_CARD,    /* already past column 80: press REL */
    KP_ERR_NO_CODE,        /* character has no IBM 029 code */
    KP_ERR_NUMERIC_FIELD,  /* letter typed in a numeric field */
    KP_ERR_START_OF_CARD   /* backspace at column 1 */
} kp_result_t;

typedef struct {
    uint16_t card[CARD_COLUMNS]; /* what has been punched into the current card */
    uint16_t prev[CARD_COLUMNS]; /* card at the read station (source for DUP) */
    uint16_t prog[CARD_COLUMNS]; /* program card */
    bool prog_on;
    bool card_in;
    int col;                     /* 0-based column under the punch; 80 = end */
    kp_io_t io;
} keypunch_t;

void kp_init(keypunch_t *kp, kp_io_t io);
void kp_load_program(keypunch_t *kp, const uint16_t prog[CARD_COLUMNS]);
void kp_program_enable(keypunch_t *kp, bool on);
/* The read station read a card (e.g. one fed in to be duplicated). */
void kp_set_prev(keypunch_t *kp, const uint16_t card[CARD_COLUMNS]);

kp_result_t kp_feed(keypunch_t *kp);                       /* FEED */
kp_result_t kp_type(keypunch_t *kp, char c, bool alpha);   /* a character key; alpha = ALPHA key held */
kp_result_t kp_multipunch(keypunch_t *kp, uint16_t word);  /* row pad: any rows in one column */
kp_result_t kp_space(keypunch_t *kp);                      /* advance one column, no punch */
kp_result_t kp_backspace(keypunch_t *kp);                  /* back one column (can't unpunch) */
kp_result_t kp_skip(keypunch_t *kp);                       /* SKIP to the next field */
kp_result_t kp_dup(keypunch_t *kp);                        /* DUP one column from prev */
kp_result_t kp_release(keypunch_t *kp);                    /* REL: eject the card */

#endif
