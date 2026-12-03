# Draws the workshop's diagrams as SVG files, in the inSileco colours.
# Run from the repository root: python3 slides/img/make_diagrams.py

from pathlib import Path

OUT = Path("slides/img/diagrams")
OUT.mkdir(parents=True, exist_ok=True)

DARK = "#07485e"
MID = "#396d7e"
LIGHT = "#edf3f7"
LIME = "#ceee60"
LIME_LIGHT = "#ebf8bf"
GREEN = "#67c78e"
BLUE = "#a4d8ff"
BLUE_LIGHT = "#dbefff"
GREY = "#9aa9b0"
FONT = "Poppins, Helvetica, Arial, sans-serif"


def svg(width, height, body):
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}" font-family="{FONT}">
<defs>
  <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M0,0 L10,5 L0,10 z" fill="{DARK}"/>
  </marker>
  <marker id="arrow-grey" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M0,0 L10,5 L0,10 z" fill="{GREY}"/>
  </marker>
</defs>
{body}
</svg>
"""


def box(x, y, w, h, fill, stroke=None, r=14, dash=False):
    s = f' stroke="{stroke}" stroke-width="2.5"' if stroke else ""
    d = ' stroke-dasharray="8 6"' if dash else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"{s}{d}/>'


def text(x, y, lines, size=22, weight=400, fill=DARK, anchor="middle", gap=1.3):
    if isinstance(lines, str):
        lines = [lines]
    out = []
    for i, line in enumerate(lines):
        out.append(
            f'<text x="{x}" y="{y + i * size * gap}" font-size="{size}" font-weight="{weight}" '
            f'fill="{fill}" text-anchor="{anchor}">{line}</text>'
        )
    return "\n".join(out)


def arrow(x1, y1, x2, y2, color=DARK, dash=False, width=3):
    marker = "arrow-grey" if color == GREY else "arrow"
    d = ' stroke-dasharray="9 7"' if dash else ""
    return (
        f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" '
        f'stroke-width="{width}"{d} marker-end="url(#{marker})"/>'
    )


def path(d, color=DARK, dash=False, width=3, end=True):
    marker = "arrow-grey" if color == GREY else "arrow"
    da = ' stroke-dasharray="9 7"' if dash else ""
    m = f' marker-end="url(#{marker})"' if end else ""
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}"{da}{m}/>'


def save(name, content):
    (OUT / name).write_text(content)
    print("wrote", OUT / name)


# 1. Three roles: the model never touches the result directly -------------
b = []
b.append(box(30, 40, 300, 190, BLUE_LIGHT, BLUE))
b.append(text(180, 90, "AI · architect", 26, 600))
b.append(text(180, 135, ["Drafts the plan", "and the code"], 21))
b.append(box(450, 40, 300, 190, LIME_LIGHT, LIME))
b.append(text(600, 90, "Code · executor", 26, 600))
b.append(text(600, 135, ["R runs it the same", "way every time"], 21))
b.append(box(870, 40, 300, 190, LIGHT, MID))
b.append(text(1020, 90, "Result", 26, 600))
b.append(text(1020, 135, ["Figures, tables,", "numbers in the paper"], 21))
b.append(arrow(330, 135, 446, 135))
b.append(text(388, 120, "writes", 17, 400, MID))
b.append(arrow(750, 135, 866, 135))
b.append(text(808, 120, "produces", 17, 400, MID))
b.append(text(180, 208, "not reproducible", 18, 600, GREY))
b.append(text(600, 208, "reproducible", 18, 600, "#2e8b57"))
b.append(text(1020, 208, "reproducible", 18, 600, "#2e8b57"))
b.append(box(30, 330, 1140, 110, DARK, r=16))
b.append(text(600, 378, "You · principal investigator", 26, 600, "#ffffff"))
b.append(text(600, 415, "Owns the question, the method, and the claim", 20, 400, "#ffffff"))
for x, label in [(180, "review the plan"), (600, "read the diff, write the tests"), (1020, "check the numbers")]:
    b.append(arrow(x, 330, x, 236))
    b.append(text(x + 12, 302, label, 17, 600, DARK, "start"))
save("three-roles.svg", svg(1200, 470, "\n".join(b)))


# 2. The workflow loop ----------------------------------------------------
import math

steps = [
    ("1", "Plan", "with Claude"),
    ("2", "Review", "the plan"),
    ("3", "Implement", "one step"),
    ("4", "Read the diff", "and run it"),
    ("5", "Challenge", "the decisions"),
    ("6", "Commit", "with a message"),
]
cx, cy, R = 600, 330, 235
b = []
b.append(f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="none" stroke="{LIGHT}" stroke-width="28"/>')
pos = []
for i, _ in enumerate(steps):
    a = -math.pi / 2 + i * 2 * math.pi / len(steps)
    pos.append((cx + R * math.cos(a), cy + R * math.sin(a), a))
for i in range(len(steps)):
    x1, y1, a1 = pos[i]
    a2 = pos[(i + 1) % len(steps)][2]
    if a2 < a1:
        a2 += 2 * math.pi
    s, e = a1 + 0.36, a2 - 0.36
    sx, sy = cx + R * math.cos(s), cy + R * math.sin(s)
    ex, ey = cx + R * math.cos(e), cy + R * math.sin(e)
    b.append(path(f"M{sx:.1f},{sy:.1f} A{R},{R} 0 0 1 {ex:.1f},{ey:.1f}"))
for (n, t1, t2), (x, y, _) in zip(steps, pos):
    human = n in {"2", "4", "5", "6"}
    b.append(box(x - 110, y - 48, 220, 96, LIME_LIGHT if human else BLUE_LIGHT, LIME if human else BLUE))
    b.append(text(x, y - 6, f"{n} · {t1}", 22, 600))
    b.append(text(x, y + 26, t2, 18))
b.append(text(cx, cy - 18, "One function", 26, 600))
b.append(text(cx, cy + 18, "at a time", 26, 600))
b.append(box(80, 660, 26, 18, BLUE_LIGHT, BLUE, r=4))
b.append(text(116, 675, "Claude leads, you steer", 17, 400, DARK, "start"))
b.append(box(410, 660, 26, 18, LIME_LIGHT, LIME, r=4))
b.append(text(446, 675, "You lead: this is where understanding is built", 17, 400, DARK, "start"))
save("workflow-loop.svg", svg(1200, 700, "\n".join(b)))


# 3. Chat versus agent ----------------------------------------------------
b = []
b.append(text(270, 40, "A chat assistant", 26, 600))
b.append(box(60, 80, 160, 80, LIGHT, MID))
b.append(text(140, 128, "You", 22, 600))
b.append(box(320, 80, 160, 80, BLUE_LIGHT, BLUE))
b.append(text(400, 128, "Model", 22, 600))
b.append(arrow(220, 105, 316, 105))
b.append(text(268, 96, "paste", 16, 400, MID))
b.append(arrow(320, 140, 224, 140))
b.append(text(272, 166, "text", 16, 400, MID))
b.append(box(60, 220, 420, 100, "#ffffff", GREY, dash=True))
b.append(text(270, 262, "Your files and R session", 20, 400, GREY))
b.append(text(270, 292, "untouched: you copy the answer", 18, 400, GREY))
b.append(f'<line x1="560" y1="20" x2="560" y2="460" stroke="{LIGHT}" stroke-width="3"/>')
b.append(text(880, 40, "Claude Code, an agent", 26, 600))
b.append(box(640, 80, 160, 80, LIGHT, MID))
b.append(text(720, 128, "You", 22, 600))
b.append(box(960, 80, 160, 80, BLUE_LIGHT, BLUE))
b.append(text(1040, 128, "Claude", 22, 600))
b.append(arrow(800, 105, 956, 105))
b.append(text(878, 96, "request", 16, 400, MID))
b.append(arrow(960, 140, 804, 140))
b.append(text(882, 166, "asks permission", 16, 400, MID))
loop = [(1040, 225, "Read files"), (1040, 300, "Edit and run"), (1040, 375, "Check the result")]
for x, y, t in loop:
    b.append(box(x - 110, y - 26, 220, 52, LIME_LIGHT, LIME, r=10))
    b.append(text(x, y + 7, t, 19, 600))
b.append(arrow(1040, 160, 1040, 195))
b.append(arrow(1040, 251, 1040, 270))
b.append(arrow(1040, 326, 1040, 345))
b.append(path("M930,375 C860,375 860,225 926,225"))
b.append(text(842, 305, "loop", 16, 400, MID, "end"))
b.append(box(640, 420, 480, 44, "#ffffff", MID, r=10))
b.append(text(880, 449, "Your files and R session: changed", 19, 600, DARK))
save("chat-vs-agent.svg", svg(1180, 490, "\n".join(b)))


# 4. The project: data flows one way ---------------------------------------
b = []
cols = [
    (40, "data-raw/", ["raw data", "never edited"], LIGHT, MID),
    (330, "R/ + run.R", ["functions,", "run in order"], BLUE_LIGHT, BLUE),
    (620, "outputs/", ["figures and", "tables"], LIME_LIGHT, LIME),
    (910, "manuscript/", ["the draft, read", "from outputs/"], LIME_LIGHT, LIME),
]
for x, title, sub, fill, stroke in cols:
    b.append(box(x, 110, 250, 150, fill, stroke))
    b.append(text(x + 125, 162, title, 25, 600))
    b.append(text(x + 125, 202, sub, 19))
for x in (290, 580, 870):
    b.append(arrow(x, 185, x + 36, 185))
b.append(box(40, 16, 250, 56, "#ffffff", MID, r=10, dash=True))
b.append(text(165, 51, "download step", 19, 600))
b.append(arrow(165, 72, 165, 106))
b.append(path("M745,260 L745,320 L165,320 L165,266", color=GREY, dash=True))
b.append(f'<line x1="430" y1="300" x2="470" y2="340" stroke="#c0392b" stroke-width="4"/>')
b.append(f'<line x1="470" y1="300" x2="430" y2="340" stroke="#c0392b" stroke-width="4"/>')
b.append(text(455, 380, "Nothing flows back into data-raw/: every change to the data is code", 19, 600, MID))
b.append(text(1035, 300, "Delete outputs/, run run.R:", 17, 400, MID))
b.append(text(1035, 324, "everything comes back", 17, 400, MID))
save("project-flow.svg", svg(1200, 400, "\n".join(b)))


# 5. Git's three areas, as Positron shows them ------------------------------
b = []
areas = [
    (40, "Working folder", "Changes", ["You or Claude", "edit files"], LIGHT, MID),
    (440, "Staging area", "Staged Changes", ["You choose what", "goes in the commit"], LIME_LIGHT, LIME),
    (840, "History", ".git", ["Snapshots with", "your messages"], BLUE_LIGHT, BLUE),
]
for x, title, positron, sub, fill, stroke in areas:
    b.append(box(x, 60, 320, 190, fill, stroke))
    b.append(text(x + 160, 110, title, 26, 600))
    b.append(text(x + 160, 150, sub, 20))
    b.append(text(x + 160, 228, f"In Positron: {positron}", 17, 600, MID))
b.append(arrow(360, 155, 436, 155))
b.append(text(398, 140, "+", 26, 600))
b.append(arrow(760, 155, 836, 155))
b.append(text(798, 140, "Commit", 16, 600))
b.append(path("M1000,250 L1000,310 L200,310 L200,256", color=GREY, dash=True))
b.append(text(600, 345, "Any snapshot can be viewed or restored", 18, 400, MID))
save("git-areas.svg", svg(1200, 370, "\n".join(b)))


# 6. Push and pull -------------------------------------------------------
b = []
b.append(box(40, 60, 360, 200, LIGHT, MID))
b.append(text(220, 110, "Your computer", 26, 600))
b.append(text(220, 150, ["The project folder", "and its full history"], 20))
b.append(box(800, 60, 360, 200, BLUE_LIGHT, BLUE))
b.append(text(980, 110, "GitHub", 26, 600))
b.append(text(980, 150, ["A copy of the history,", "online"], 20))
b.append(arrow(400, 125, 796, 125))
b.append(text(598, 112, "push: send your new commits", 19, 600))
b.append(arrow(800, 200, 404, 200))
b.append(text(602, 232, "pull: bring back commits made elsewhere", 19, 600))
b.append(text(600, 310, "In Positron, Sync Changes does both", 19, 400, MID))
save("push-pull.svg", svg(1200, 330, "\n".join(b)))


# 7. Where CLAUDE.md files live ---------------------------------------------
b = []
b.append(box(40, 40, 1120, 400, LIGHT, MID, r=18))
b.append(text(70, 84, "~/.claude/CLAUDE.md · you, in every project, not shared", 21, 600, DARK, "start"))
b.append(box(90, 120, 1020, 290, LIME_LIGHT, LIME, r=16))
b.append(text(120, 164, "your-project/", 21, 600, DARK, "start"))
b.append(box(140, 200, 450, 170, "#ffffff", DARK, r=12))
b.append(text(365, 250, "./CLAUDE.md", 24, 600))
b.append(text(365, 290, ["Everyone on the project", "committed with git"], 19))
b.append(box(630, 200, 450, 170, "#ffffff", GREY, r=12, dash=True))
b.append(text(855, 250, "./CLAUDE.local.md", 24, 600, MID))
b.append(text(855, 290, ["You, in this project only", "ignored by git"], 19, 400, MID))
save("claude-md-scopes.svg", svg(1200, 470, "\n".join(b)))
