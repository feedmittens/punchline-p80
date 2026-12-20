/* SPDX-License-Identifier: GPL-3.0-only */
#include <string.h>
#include "keypunch.h"

void kp_init(keypunch_t *kp, kp_io_t io)
{
    memset(kp, 0, sizeof *kp);
    kp->io = io;
}

void kp_load_program(keypunch_t *kp, const uint16_t prog[CARD_COLUMNS])
{
    memcpy(kp->prog, prog, sizeof kp->prog);
}

void kp_program_enable(keypunch_t *kp, bool on) { kp->prog_on = on; }

void kp_set_prev(keypunch_t *kp, const uint16_t card[CARD_COLUMNS])
{
    memcpy(kp->prev, card, sizeof kp->prev);
}

static bool field_start(const keypunch_t *kp, int col)
{
    return !(kp->prog[col] & KP_PROG_FIELD);
}

/* First column after the field that contains `col`. */
static int field_end(const keypunch_t *kp, int col)
{
    int c = col + 1;
    while (c < CARD_COLUMNS && !field_start(kp, c))
        c++;
    return c;
}

static void punch_col(keypunch_t *kp, int col, uint16_t word)
{
    kp->card[col] |= word;          /* a hole, once punched, stays punched */
    if (word && kp->io.punch)
        kp->io.punch(kp->io.ctx, col, word);
}

/* Run automatic skip/dup fields starting at the current column. */
static void run_program(keypunch_t *kp)
{
    while (kp->prog_on && kp->col < CARD_COLUMNS && field_start(kp, kp->col)) {
        uint16_t p = kp->prog[kp->col];
        int end = field_end(kp, kp->col);
        if (p & KP_PROG_SKIP) {
            kp->col = end;
        } else if (p & KP_PROG_DUP) {
            for (int c = kp->col; c < end; c++)
                punch_col(kp, c, kp->prev[c]);
            kp->col = end;
        } else {
            break;               /* manual field: wait for the operator */
        }
    }
}

static kp_result_t ready(const keypunch_t *kp)
{
    if (!kp->card_in)
        return KP_ERR_NO_CARD;
    if (kp->col >= CARD_COLUMNS)
        return KP_ERR_END_OF_CARD;
    return KP_OK;
}

static void advance(keypunch_t *kp)
{
    kp->col++;
    run_program(kp);
}

kp_result_t kp_feed(keypunch_t *kp)
{
    if (kp->card_in)
        kp_release(kp);
    memset(kp->card, 0, sizeof kp->card);
    kp->card_in = true;
    kp->col = 0;
    run_program(kp);
    return KP_OK;
}

kp_result_t kp_type(keypunch_t *kp, char c, bool alpha)
{
    kp_result_t r = ready(kp);
    if (r != KP_OK)
        return r;
    uint16_t w = hollerith_encode(c);
    if (w == HOLLERITH_INVALID)
        return KP_ERR_NO_CODE;
    bool letter = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z');
    if (letter && kp->prog_on && !(kp->prog[kp->col] & KP_PROG_ALPHA) && !alpha)
        return KP_ERR_NUMERIC_FIELD;
    punch_col(kp, kp->col, w);
    advance(kp);
    return KP_OK;
}

kp_result_t kp_multipunch(keypunch_t *kp, uint16_t word)
{
    kp_result_t r = ready(kp);
    if (r != KP_OK)
        return r;
    punch_col(kp, kp->col, word & 0xFFF);
    advance(kp);
    return KP_OK;
}

kp_result_t kp_space(keypunch_t *kp)
{
    kp_result_t r = ready(kp);
    if (r != KP_OK)
        return r;
    advance(kp);
    return KP_OK;
}

kp_result_t kp_backspace(keypunch_t *kp)
{
    if (!kp->card_in)
        return KP_ERR_NO_CARD;
    if (kp->col == 0)
        return KP_ERR_START_OF_CARD;
    kp->col--;                   /* no program run: backspacing never auto-skips */
    return KP_OK;
}

kp_result_t kp_skip(keypunch_t *kp)
{
    kp_result_t r = ready(kp);
    if (r != KP_OK)
        return r;
    kp->col = kp->prog_on ? field_end(kp, kp->col) : CARD_COLUMNS;
    run_program(kp);
    return KP_OK;
}

kp_result_t kp_dup(keypunch_t *kp)
{
    kp_result_t r = ready(kp);
    if (r != KP_OK)
        return r;
    punch_col(kp, kp->col, kp->prev[kp->col]);
    advance(kp);
    return KP_OK;
}

kp_result_t kp_release(keypunch_t *kp)
{
    if (!kp->card_in)
        return KP_ERR_NO_CARD;
    if (kp->io.eject)
        kp->io.eject(kp->io.ctx, kp->card);
    memcpy(kp->prev, kp->card, sizeof kp->prev);  /* it is now at the read station */
    kp->card_in = false;
    kp->col = CARD_COLUMNS;
    return KP_OK;
}
