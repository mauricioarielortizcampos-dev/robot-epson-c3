"""Reads every number from the SPEL+ sources and puntos.csv, so nothing is typed twice."""
import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def source(path):
    return (ROOT / path).read_text(encoding="ascii")


def var(path, name):
    """First 'Name = number' in a .prg, or '#define NAME number' in a .inc."""
    m = re.search(rf"^\s*(?:#define\s+{name}\s+|{name}\s*=\s*)(-?[\d.]+)", source(path), re.M)
    if not m:
        raise KeyError(f"{name} not found in {path}")
    return float(m[1])


def points(path):
    with open(ROOT / path, encoding="utf-8") as f:
        return {r["etiqueta"]: {k: float(r[k]) for k in ("local", *"XYZUVW")} for r in csv.DictReader(f)}


PNP = "pick-and-place/Program.prg"
STACK = "stacking/Config.inc"
BUILD = "jenga/armar-torre/Main.prg"
PULL = "jenga/sacar-piezas/Main.prg"

P_PNP = points("pick-and-place/puntos.csv")
P_STACK = points("stacking/puntos.csv")
P_JENGA = points("jenga/puntos.csv")

TRAY_PITCH = 30.0  # literal in Place_Tray_Token / Place_Tray_Block: +X(-30. * n)
assert "+X(-30. * Tokens)" in source(PNP) and "+X(-30. * Blocks)" in source(PNP)


def jenga_piece(level, i):
    """Centre of piece i in a level (both from 0), as Colocar_Pieza computes it. -> x, y, z_top, turn"""
    length, width, height = (var(BUILD, n) for n in ("LargoPieza", "AnchoPieza", "AltoPieza"))
    step = width + var(BUILD, "Holgura")
    z = (level + 1) * height
    if level % 2 == 0:
        return length / 2, -(width / 2 + i * step), z, 0.0
    return width / 2 + i * step, -length / 2, z, var(BUILD, "GiroNivelImpar")


def stack_sequence():
    """(kind, pick z, tower height after placing) for each piece, as ConstruirTorre does."""
    n = {"block": int(var(STACK, "N_BLOQUES")), "token": int(var(STACK, "N_FICHAS"))}
    h = {"block": var(STACK, "ALTO_BLOQUE"), "token": var(STACK, "ALTO_FICHA")}
    z = {"block": P_STACK["Bloque_Arriba"]["Z"], "token": P_STACK["Ficha_Arriba"]["Z"]}
    used = {"block": 0, "token": 0}
    block_turn, tower, out = var(STACK, "EMPEZAR_CON_BLOQUE") == 1, 0.0, []
    while used != n:
        kind = "block" if (block_turn and used["block"] < n["block"]) or used["token"] >= n["token"] else "token"
        pick = z[kind] - used[kind] * h[kind]
        used[kind] += 1
        tower += h[kind]
        out.append((kind, pick, tower))
        block_turn = kind == "token"
    return out
