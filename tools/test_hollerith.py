# SPDX-License-Identifier: GPL-3.0-only
import string
import unittest

import hollerith as h


class TestHollerith(unittest.TestCase):
    def test_letters(self):
        self.assertEqual(h.encode_char("A"), {12, 1})
        self.assertEqual(h.encode_char("J"), {11, 1})
        self.assertEqual(h.encode_char("S"), {0, 2})
        self.assertEqual(h.encode_char("Z"), {0, 9})

    def test_roundtrip_every_char(self):
        for ch in h.TABLE:
            self.assertEqual(h.decode_column(h.encode_char(ch)), ch)

    def test_codes_unique(self):
        self.assertEqual(len(h.REVERSE), len(h.TABLE))

    def test_card_roundtrip(self):
        msg = "HELLO, WORLD. DATA YOU CAN DROP ON THE FLOOR."
        self.assertEqual(h.decode_card(h.encode_card(msg)), msg)

    def test_word_roundtrip(self):
        for ch in string.ascii_uppercase + string.digits:
            p = h.encode_char(ch)
            self.assertEqual(h.word_to_punches(h.column_word(p)), p)

    def test_word_layout(self):
        self.assertEqual(h.column_word({12}), 0x800)
        self.assertEqual(h.column_word({9}), 0x001)
        self.assertEqual(h.column_word(h.encode_char("A")), 0x900)

    def test_too_long(self):
        with self.assertRaises(ValueError):
            h.encode_card("X" * 81)

    def test_deck(self):
        self.assertEqual(len(h.text_to_deck("A\n" + "B" * 170)), 4)


if __name__ == "__main__":
    unittest.main()
