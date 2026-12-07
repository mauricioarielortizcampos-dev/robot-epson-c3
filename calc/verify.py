"""Checks the programs' geometry without the robot. Writes results/verification.md"""
import re
from itertools import combinations

from params import (BUILD, P_JENGA, PNP, PULL, RESULTS, STACK, jenga_piece, source,
                    stack_sequence, var)

rows = []


def check(task, what, measured, target, status):
    rows.append((f"C{len(rows) + 1}", task, what, measured, target, status))


# Pick and place
tokens, blocks = int(var(PNP, "Tokens")) + 1, int(var(PNP, "Blocks")) + 1
check("Pick and place", "Pieces moved per cycle", f"{tokens} tokens + {blocks} blocks", "3 + 3",
      "PASS" if tokens == blocks == 3 else "REVISE")
low = [ln.strip() for ln in source(PNP).splitlines() if re.search(r"(?<!')-Z\(", ln)]
check("Pick and place", "Moves below the taught plane", f"{len(low)}: `{low[0]}`" if low else "0", "0",
      "REVISE" if low else "PASS")

# Stacking
seq = stack_sequence()
alternates = all(a[0] != b[0] for a, b in zip(seq, seq[1:]))
check("Stacking", "Sequence alternates block and token", f"{len(seq)} pieces, {'no' if alternates else 'some'} repeats",
      "no repeats", "PASS" if alternates else "REVISE")
want = var(STACK, "N_BLOQUES") * var(STACK, "ALTO_BLOQUE") + var(STACK, "N_FICHAS") * var(STACK, "ALTO_FICHA")
check("Stacking", "Final tower height", f"{seq[-1][2]:.0f} mm", f"{want:.0f} mm", "PASS" if seq[-1][2] == want else "REVISE")
sim = "stacking/simulador/Config.inc"
last = min(p for k, p, _ in seq if k == "block")
bottom = var(sim, "BLQ_Z0") + var(sim, "ALTO_BLOQUE")
check("Stacking", "Last block pick height vs simulator cell", f"{last:.0f} mm", f"{bottom:.0f} mm",
      "PASS" if last == bottom else "REVISE")

# Jenga: build
L, W, H = (var(BUILD, n) for n in ("LargoPieza", "AnchoPieza", "AltoPieza"))
levels = int(var(BUILD, "NumNiveles"))
gaps = []
for lv in (0, 1):
    for a, b in combinations([jenga_piece(lv, i) for i in range(3)], 2):
        gaps.append((abs(a[1] - b[1]) if lv == 0 else abs(a[0] - b[0])) - W)
check("Jenga build", "Smallest gap between pieces in a level", f"{min(gaps):.1f} mm", "> 0 mm", "PASS" if min(gaps) > 0 else "REVISE")
travel = P_JENGA["Retract_Safe"]["Z"]
clear = travel - H - levels * H
fit = int((travel - H) // H)
check("Jenga build", f"Carried piece clears the finished {levels}-level tower", f"{clear:.1f} mm (fits up to {fit} levels)",
      "> 0 mm", "PASS" if clear > 0 else "REVISE")
tool = {p: re.search(r"^\s*Tool (\d+)", source(p), re.M)[1] for p in (PNP, BUILD, PULL)}
check("Jenga build", "Same tool as the other programs", f"Tool {tool[BUILD]}", f"Tool {tool[PNP]}",
      "PASS" if len(set(tool.values())) == 1 else "REVISE")

# Jenga: pull
pulled = var(PULL, "LargoPieza") + var(PULL, "Aprox")
check("Jenga pull", "Straight pull vs piece length", f"{pulled:.0f} mm", f"> {var(PULL, 'LargoPieza'):.0f} mm",
      "PASS" if pulled > var(PULL, "LargoPieza") else "REVISE")
floors = [int(x) for x in re.findall(r"PlanPiso\(\d\) = (\d+)", source(PULL))]
right_ready = "DerechaLista = True\n" in re.sub(r"[ \t]*'.*", "", source(PULL))
reach = [3 if right_ready else sum((d1 + f - 1) % 2 == 0 for f in floors) for d1 in (0, 1)]
check("Jenga pull", f"Planned pieces reachable (floors {', '.join(map(str, floors))})",
      f"{min(reach)} or {max(reach)} of 3, by tower orientation" if min(reach) < 3 else "3 of 3", "3 of 3",
      "PASS" if min(reach) == 3 else "PENDING")

md = "| Check | Task | What | Measured | Target | Status |\n|---|---|---|---|---|---|\n"
md += "".join(f"| {a} | {b} | {c} | {d} | {e} | **{f}** |\n" for a, b, c, d, e, f in rows)
(RESULTS / "verification.md").write_text(md, encoding="utf-8")
print(md)
print(sum(r[-1] == "PASS" for r in rows), "of", len(rows), "pass")
