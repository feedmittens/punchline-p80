/* SPDX-License-Identifier: GPL-3.0-only
 * Host-side test: make -C firmware test */
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "../src/keypunch.h"

static int punches, ejects;
static uint16_t last_eject[CARD_COLUMNS];

static void on_punch(void *ctx, int col, uint16_t w) { (void)ctx; (void)col; (void)w; punches++; }
static void on_eject(void *ctx, const uint16_t card[CARD_COLUMNS])
{
    (void)ctx;
    ejects++;
    memcpy(last_eject, card, sizeof last_eject);
}

static void type_str(keypunch_t *kp, const char *s)
{
    for (; *s; s++)
        assert(kp_type(kp, *s, false) == KP_OK);
}

int main(void)
{
    keypunch_t kp;
    kp_init(&kp, (kp_io_t){ on_punch, on_eject, NULL });

    /* No card yet. */
    assert(kp_type(&kp, 'A', false) == KP_ERR_NO_CARD);

    /* Free typing without a program. */
    kp_feed(&kp);
    type_str(&kp, "HELLO");
    assert(kp.col == 5);
    assert(hollerith_decode(kp.card[0]) == 'H');
    assert(kp_type(&kp, '[', false) == KP_ERR_NO_CODE);
    assert(kp_space(&kp) == KP_OK && kp.col == 6);
    assert(kp_backspace(&kp) == KP_OK && kp.col == 5);
    assert(kp_skip(&kp) == KP_OK && kp.col == CARD_COLUMNS);
    assert(kp_type(&kp, 'X', false) == KP_ERR_END_OF_CARD);
    assert(kp_release(&kp) == KP_OK && ejects == 1);
    assert(hollerith_decode(last_eject[4]) == 'O');

    /* Program card:
     *   cols 1-5   alpha field (name), manual
     *   cols 6-10  numeric field, auto-dup
     *   cols 11-20 auto-skip
     *   cols 21-25 numeric, manual
     *   cols 26-80 auto-skip */
    uint16_t prog[CARD_COLUMNS] = {0};
    for (int c = 0; c < 5; c++)   prog[c] = KP_PROG_ALPHA | (c ? KP_PROG_FIELD : 0);
    for (int c = 5; c < 10; c++)  prog[c] = (c > 5) ? KP_PROG_FIELD : KP_PROG_DUP;
    for (int c = 10; c < 20; c++) prog[c] = (c > 10) ? KP_PROG_FIELD : KP_PROG_SKIP;
    for (int c = 21; c < 25; c++) prog[c] = KP_PROG_FIELD;          /* col 20 starts it */
    for (int c = 25; c < 80; c++) prog[c] = (c > 25) ? KP_PROG_FIELD : KP_PROG_SKIP;
    kp_load_program(&kp, prog);
    kp_program_enable(&kp, true);

    /* Previous card (now at the read station) has "12345" in cols 6-10. */
    uint16_t prev[CARD_COLUMNS] = {0};
    hollerith_encode_card("ADA  12345", 10, prev);
    kp_set_prev(&kp, prev);

    kp_feed(&kp);
    assert(kp.col == 0);
    type_str(&kp, "GRACE");                 /* alpha field, then auto-dup, then auto-skip */
    assert(kp.col == 20);
    for (int c = 5; c < 10; c++)
        assert(kp.card[c] == prev[c]);      /* duplicated */
    for (int c = 10; c < 20; c++)
        assert(kp.card[c] == 0);            /* skipped */

    /* Numeric field rejects letters unless ALPHA is held. */
    assert(kp_type(&kp, 'Z', false) == KP_ERR_NUMERIC_FIELD);
    assert(kp_type(&kp, '4', false) == KP_OK);
    assert(kp_type(&kp, 'Z', true) == KP_OK);

    /* Multi-punch the 12-11-0 rows, then SKIP to the end of the field; the
     * next field auto-skips to the end of the card. */
    assert(kp_multipunch(&kp, 0xE00) == KP_OK);
    assert(kp.card[22] == 0xE00);
    assert(kp_skip(&kp) == KP_OK && kp.col == CARD_COLUMNS);

    /* DUP one column at a time from the card at the read station. */
    kp_program_enable(&kp, false);
    kp_feed(&kp);                           /* releases the GRACE card first */
    assert(ejects == 2);                    /* HELLO, GRACE */
    assert(kp_dup(&kp) == KP_OK);
    assert(hollerith_decode(kp.card[0]) == 'G');

    assert(punches > 0);
    puts("keypunch: all tests passed");
    return 0;
}
