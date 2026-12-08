"""Differences between the mgcc we have (March 2001) and the one that
built the library code of Iron Soldier 3 and Space Invaders XL (the May
2001 SDK's: their NISE, and some of their C library), applied to mgcc's
assembly before llama (nuon-libmatch.py and nuon-cmatch.py --fixup).

- Leaf functions: that compiler leaves a nop between restoring the
  saved registers (ld_v (r31),v7) and rts; ours doesn't.
- Signed 16-bit loads: where ours loads the halfword (ld_w (rA),rB) and
  sign-extends it (asr #16,rB), that compiler loads the word into the
  address register and keeps its upper half (ld_s (rA),rA; and
  #$ffff0000,rA,rB), when nothing in between uses either register.
"""
import re


def short_loads(text):
    lines = text.split("\n")
    for i, line in enumerate(lines):
        m = re.match(r"^\tld_w \((r\d+)\),(r\d+)$", line)
        if not m or m.group(1) == m.group(2):
            continue
        addr, dest = m.groups()
        for j in range(i + 1, min(i + 12, len(lines))):
            later = lines[j]
            if later.endswith(":") or later.strip().startswith(
                    ("bra", "jsr", "jmp", "rts")):
                break
            if later == "\tasr #16,%s" % dest:
                between = lines[i + 1:j]
                if not any(re.search(r"\b(%s|%s)\b" % (addr, dest), b)
                           for b in between):
                    lines[i] = "\tld_s (%s),%s" % (addr, addr)
                    lines.insert(j, "\tand #$ffff0000,%s,%s" % (addr, dest))
                break
    return "\n".join(lines)


def fix(text):
    text = re.sub(r"(\tld_v \(r31\),v7\n)(\trts\n)", r"\1\tnop\n\2", text)
    return short_loads(text)
