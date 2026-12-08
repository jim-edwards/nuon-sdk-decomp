"""Differences between the mgcc we have (March 2001) and the one that
built the library code of Iron Soldier 3 and Space Invaders XL (their NISE,
and some of their C library), applied to mgcc's assembly before llama
(nuon-libmatch.py and nuon-cmatch.py --fixup).

- Leaf functions: that compiler leaves a nop between restoring the
  saved registers (ld_v (r31),v7) and rts; ours doesn't.
"""
import re


def fix(text):
    return re.sub(r"(\tld_v \(r31\),v7\n)(\trts\n)", r"\1\tnop\n\2", text)
