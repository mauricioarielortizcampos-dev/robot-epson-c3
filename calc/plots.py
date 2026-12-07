"""Draws the README figures from the program parameters. Writes results/*.png"""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import to_rgb
from matplotlib.patches import Polygon, Rectangle

from params import BUILD, P_PNP, PNP, RESULTS, STACK, TRAY_PITCH, jenga_piece, stack_sequence, var

INK, MUTED, GRID = "#12303a", "#48636c", "#dbe5e8"
COL = {"block": "#2867b8", "token": "#ee8327"}
FLOORS = ["#d2382f", "#ee8327", "#f3c52f", "#3c9a57", "#2867b8"]  # colours of the real tower
plt.rcParams.update({"font.size": 11, "text.color": INK, "axes.labelcolor": INK, "xtick.color": MUTED,
                     "ytick.color": MUTED, "axes.edgecolor": MUTED, "axes.spines.top": False,
                     "axes.spines.right": False, "axes.axisbelow": True, "savefig.dpi": 150})


def box(ax, x, y, z, a, b, h, color):
    """Isometric box; draw boxes from back to front and from bottom to top."""
    X, Y, Z = x + a, y + b, z + h
    rgb = to_rgb(color)
    for pts, k in (([(x, Y, z), (X, Y, z), (X, Y, Z), (x, Y, Z)], .80), ([(X, y, z), (X, Y, z), (X, Y, Z), (X, y, Z)], .62),
                   ([(x, y, Z), (X, y, Z), (X, Y, Z), (x, Y, Z)], 1)):
        ax.add_patch(Polygon([((p - q) * .866, r - (p + q) / 2) for p, q, r in pts], fc=[c * k for c in rgb], ec=INK, lw=.8, joinstyle="round"))


L, W, H = (var(BUILD, n) for n in ("LargoPieza", "AnchoPieza", "AltoPieza"))
LEVELS = int(var(BUILD, "NumNiveles"))

# Jenga level plan
fig, axs = plt.subplots(1, 2, figsize=(10, 5.2), sharey=True)
for lv, ax in enumerate(axs):
    for i in range(3):
        x, y, z, turn = jenga_piece(lv, i)
        a, b = (W, L) if turn else (L, W)
        ax.add_patch(Rectangle((x - a / 2, y - b / 2), a, b, fc=FLOORS[lv], ec=INK, alpha=.85))
        ax.plot(x, y, "o", color=INK, ms=6)
        ax.text(x, y + 3, f"{i + 1}\n({x:g}, {y:g})", ha="center", va="bottom", fontsize=10, color=INK)
    ax.plot(0, 0, "s", color=INK, ms=8)
    ax.text(-1, 3, "Jenga_Base", fontsize=10)
    ax.set(xlim=(-6, 84), ylim=(-84, 10), aspect="equal", xlabel="X [mm]",
           title="Odd floors (1st, 3rd, …)" if lv == 0 else "Even floors (2nd, 4th, …), turned 90°")
axs[0].set_ylabel("Y [mm]")
fig.tight_layout()
fig.savefig(RESULTS / "jenga_levels.png")

# Stacking heights
seq = stack_sequence()
fig, axs = plt.subplots(1, 2, figsize=(10, 4.6))
for kind in COL:
    xs = [k + 1 for k, s in enumerate(seq) if s[0] == kind]
    axs[0].plot(xs, [seq[k - 1][1] for k in xs], "o-", lw=2, ms=8, color=COL[kind], label=kind)
    axs[1].bar(xs, [seq[k - 1][2] for k in xs], width=.7, color=COL[kind], label=kind)
axs[0].set(title="Pick height in each pile", xlabel="piece number", ylabel="tool Z [mm]", ylim=(0, 52), xticks=range(1, 13))
axs[1].set(title="Tower height after each piece", xlabel="piece number", ylabel="height [mm]", ylim=(0, 82), xticks=range(1, 13))
axs[1].text(12, seq[-1][2] + 1.5, f"{seq[-1][2]:.0f}", ha="center")
for ax in axs:
    ax.grid(axis="y", color=GRID)
    ax.legend(frameon=False, loc="lower left" if ax is axs[0] else "upper left")
fig.tight_layout()
fig.savefig(RESULTS / "stacking_heights.png")

# Pick and place: taught points in each Local
fig, axs = plt.subplots(1, 3, figsize=(11, 4.4))
for ax, (name, local) in zip(axs, [("Infeed", 1), ("Align", 2), ("Tray", 3)]):
    for kind, suffix in (("token", "Token"), ("block", "Block")):
        p = P_PNP[f"{name}_{suffix}"]
        n = 3 if name == "Tray" else 1
        xs = [p["X"] - TRAY_PITCH * k for k in range(n)]
        ax.plot(xs, [p["Y"]] * n, "o", ms=13, color=COL[kind], label=kind)
        for k, x in enumerate(xs):
            ax.text(x, p["Y"] + 4, f"slot {k}" if n == 3 else f"({x:g}, {p['Y']:g})", ha="center", fontsize=9.5)
    ax.grid(color=GRID)
    ax.set(title=f"{name} (Local {local})", xlabel="X [mm]", ylim=(-60, 5), xlim=(-100, -10) if name == "Tray" else (0, 50))
axs[0].set_ylabel("Y [mm]")
axs[0].legend(frameon=False, loc="lower left")
fig.tight_layout()
fig.savefig(RESULTS / "pick_and_place_points.png")

# Overview: the three results
fig, axs = plt.subplots(1, 3, figsize=(12, 5.4))
row = P_PNP["Tray_Token"]["Y"] - P_PNP["Tray_Block"]["Y"]
for r, kind in enumerate(("token", "block")):
    for k in range(3):
        box(axs[0], k * TRAY_PITCH, r * row, 0, 22, 22, var(PNP, "TokenHeight"), COL[kind])
for kind, _, top in seq:
    s, h = (30 if kind == "block" else 22), var(STACK, "ALTO_BLOQUE")
    box(axs[1], -s / 2, -s / 2, top - h, s, s, h, COL[kind])
for lv in range(LEVELS):
    for i in range(3):
        x, y, z, turn = jenga_piece(lv, i)
        a, b = (W, L) if turn else (L, W)
        box(axs[2], x - a / 2, -y - b / 2, z - H, a, b, H, FLOORS[lv % 5])
for ax, t in zip(axs, ("Pick and place\n3 tokens + 3 blocks in the tray", f"Stacking\n{len(seq)} pieces, {seq[-1][2]:.0f} mm",
                       f"Jenga\n{LEVELS} floors, {LEVELS * 3} pieces, {LEVELS * H:.0f} mm")):
    ax.set_aspect("equal", adjustable="datalim")
    ax.autoscale_view()
    ax.margins(.08)
    ax.set_axis_off()
    ax.set_title(t)
fig.text(.5, .02, "Drawn from the program parameters. Token and block outlines are illustrative, and scales differ.",
         ha="center", color=MUTED, fontsize=10)
fig.tight_layout(rect=(0, .05, 1, 1))
fig.savefig(RESULTS / "overview.png")
