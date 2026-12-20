/* SPDX-License-Identifier: GPL-3.0-only
 * Host-side test: make -C firmware test */
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "../src/hollerith.h"

int main(void)
{
    assert(hollerith_encode('A') == 0x900);
    assert(hollerith_encode('a') == 0x900);
    assert(hollerith_encode('9') == 0x001);
    assert(hollerith_encode('[') == HOLLERITH_INVALID);

    const char *chars = " &-/.<(+|!$*);,%_>?:#@'=\"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    for (const char *p = chars; *p; p++)
        assert(hollerith_decode(hollerith_encode(*p)) == *p);

    uint16_t card[CARD_COLUMNS];
    const char *msg = "HELLO, WORLD.";
    assert(hollerith_encode_card(msg, strlen(msg), card) == 0);
    for (size_t i = 0; i < strlen(msg); i++)
        assert(hollerith_decode(card[i]) == msg[i]);
    assert(card[79] == 0);

    puts("hollerith: all tests passed");
    return 0;
}
