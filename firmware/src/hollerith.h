/* SPDX-License-Identifier: GPL-3.0-only
 *
 * Hollerith (IBM 029) column codes for the P-80.
 * A column is a 12-bit word: bit 11 = row 12, bit 10 = row 11,
 * bit 9 = row 0, bits 8..0 = rows 1..9. Matches tools/hollerith.py.
 */
#ifndef PUNCHLINE_HOLLERITH_H
#define PUNCHLINE_HOLLERITH_H

#include <stddef.h>
#include <stdint.h>

#define CARD_COLUMNS 80
#define HOLLERITH_INVALID 0xFFFF

/* Code for one ASCII char (lowercase folds to upper); HOLLERITH_INVALID if none. */
uint16_t hollerith_encode(char c);

/* Char for one 12-bit column; '\0' if the combination is not in IBM 029. */
char hollerith_decode(uint16_t word);

/* Encode up to 80 chars into out[80], space-padded. Returns the number of
 * characters that had no code (punched as blank columns). */
size_t hollerith_encode_card(const char *text, size_t len, uint16_t out[CARD_COLUMNS]);

#endif
