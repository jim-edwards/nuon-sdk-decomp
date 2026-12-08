"""Differences between the mgcc we have (March 2001) and the one that
built the library code of Iron Soldier 3 and Space Invaders XL (the May
2001 SDK's: their NISE, and some of their C library), applied to mgcc's
assembly before llama (nuon-libmatch.py and nuon-cmatch.py --fixup).

- Leaf functions: that compiler leaves a nop between restoring the
  saved registers (ld_v (r31),v7) and rts; ours doesn't.
- Signed 16-bit loads: where ours loads the halfword (ld_w (rA),rB) and
  sign-extends it (asr #16,rB), that compiler loads the word into the
  address register and keeps its upper half (ld_s (rA),rA; and
  #$ffff0000,rA,rB), when nothing in between uses either register. Where
  ours copies the address after the load (mv_s rA,rC), that compiler
  copies it before, and when the load starts a block, at the end of each
  block that leads to it (the instruction before the label, and the delay
  slots of a branch to it, which take the copy in place of their nop).
"""
import re


def short_loads(text):
    lines = text.split("\n")
    i = 0
    while i < len(lines):
        m = re.match(r"^\tld_w \((r\d+)\),(r\d+)$", lines[i])
        if m and m.group(1) != m.group(2):
            i = short_load(lines, i, *m.groups())
        i += 1
    return "\n".join(lines)


def short_load(lines, i, addr, dest):
    """Rewrites the load at line i if it can; returns its new index."""
    for j in range(i + 1, min(i + 12, len(lines))):
        later = lines[j]
        if later.endswith(":") or later.strip().startswith(
                ("bra", "jsr", "jmp", "rts")):
            return i
        if later == "\tasr #16,%s" % dest:
            break
    else:
        return i
    between = lines[i + 1:j]
    copies = [b for b in between
              if re.match(r"^\tmv_s %s,(r\d+)$" % addr, b)]
    rest = [b for b in between if b not in copies]
    if any(re.search(r"\b(%s|%s)\b" % (addr, dest), b) for b in rest):
        return i
    del lines[j]
    for k in reversed(range(i + 1, j)):
        if lines[k] in copies:
            del lines[k]
    n = len(lines)
    if copies and not hoist(lines, i, copies):
        lines[i + 1:i + 1 + len(rest)] = between + ["\tasr #16,%s" % dest]
        return i
    i += len(lines) - n
    lines[i] = "\tld_s (%s),%s" % (addr, addr)
    lines[i + 1:i + 1 + len(rest)] = rest + [
        "\tand #$ffff0000,%s,%s" % (addr, dest), "\tasr #16,%s" % dest]
    return i


def hoist(lines, i, copies):
    """Puts copies before line i, or before the label starting its block and
    into the delay slots of the branches there; False if a branch to the
    label doesn't have a nop in its delay slots to give up."""
    if not lines[i - 1].endswith(":"):
        lines[i:i] = copies
        return True
    label = lines[i - 1][:-1]
    before = lines[i - 2]
    branches = [k for k, b in enumerate(lines)
                if re.match(r"^\tbra_l (\w+,)?%s$" % re.escape(label), b)]
    if len(copies) != 1 or any(lines[k + 1] != "\tnop" or
                               lines[k + 2] != before for k in branches):
        return False
    lines[i - 1:i - 1] = copies
    for k in reversed(branches):
        lines[k + 1:k + 3] = [before] + copies
    return True


def fix(text):
    text = re.sub(r"(\tld_v \(r31\),v7\n)(\trts\n)", r"\1\tnop\n\2", text)
    return short_loads(text)
