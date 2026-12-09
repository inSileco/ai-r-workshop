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
cx, cy, R = 380, 300, 235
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
b.append(box(150, 630, 26, 18, BLUE_LIGHT, BLUE, r=4))
b.append(text(186, 645, "Claude leads, you steer", 17, 400, DARK, "start"))
b.append(box(150, 662, 26, 18, LIME_LIGHT, LIME, r=4))
b.append(text(186, 677, "You lead: this is where understanding is built", 17, 400, DARK, "start"))
save("workflow-loop.svg", svg(760, 700, "\n".join(b)))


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


# 8. Icons for the business slide: rerun, hand over, audit -----------------
# A lime disc behind a dark line drawing, 120 x 120.
def icon(body):
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120" width="120" height="120">
<circle cx="60" cy="60" r="56" fill="{LIME_LIGHT}"/>
<g fill="none" stroke="{DARK}" stroke-width="6" stroke-linecap="round" stroke-linejoin="round">
{body}
</g>
</svg>
"""


# Rerun: a circular arrow around a play triangle.
save("icon-rerun.svg", icon(
    '<path d="M88 44 A32 32 0 1 0 92 66"/>'
    '<path d="M90 26 L89 45 L70 43"/>'
    f'<path d="M52 46 L74 60 L52 74 Z" fill="{DARK}"/>'
))

# Hand over: a folder passed from one person to another.
save("icon-handover.svg", icon(
    '<circle cx="30" cy="42" r="9"/><path d="M14 86 C14 66 46 66 46 86"/>'
    '<circle cx="90" cy="42" r="9"/><path d="M74 86 C74 66 106 66 106 86"/>'
    f'<path d="M48 54 L72 54" />'
    '<path d="M64 46 L72 54 L64 62"/>'
))

# Audit: a magnifying glass over a document.
save("icon-audit.svg", icon(
    '<path d="M32 22 L66 22 L80 36 L80 92 L32 92 Z"/>'
    '<path d="M42 44 L66 44 M42 56 L60 56"/>'
    f'<circle cx="68" cy="72" r="14" fill="{LIME_LIGHT}"/>'
    '<path d="M78 82 L94 98"/>'
))


# 9. Temperature 0 still forks: He 2025, Thinking Machines Lab ----------------
# Redrawn from the result reported in the blog post (Qwen3-235B, 1,000 requests,
# prompt "Tell me about Richard Feynman"): identical for 102 tokens, then a split.
fork = [
    text(20, 34, "1,000 identical requests · temperature 0", size=20, weight=600, anchor="start"),
    box(20, 70, 430, 96, LIGHT, stroke=DARK),
    text(40, 108, "“… Feynman was born on", size=22, anchor="start"),
    text(40, 140, "May 11, 1918, in”", size=22, anchor="start"),
    text(235, 196, "Tokens 1 to 102: the same in all 1,000", size=17, fill=MID),
    # Branches: line width follows the number of completions.
    path("M450 118 C520 118 520 70 590 70", width=14, end=False),
    path("M450 118 C520 118 520 166 590 166", width=3, end=False),
    box(590, 40, 300, 60, LIME, r=12),
    text(740, 79, "Queens, New York", size=22, weight=600),
    box(590, 140, 300, 52, LIGHT, stroke=GREY, r=12),
    text(740, 173, "New York City", size=21),
    text(905, 79, "992", size=26, weight=600, anchor="start"),
    text(905, 175, "8", size=26, weight=600, anchor="start"),
    text(740, 230, "Token 103 onwards: 80 different texts", size=17, fill=MID),
]
save("temperature-zero-fork.svg", svg(980, 250, "\n".join(fork)))


# 10. Practice up, exam down: Bastani et al. 2025, PNAS ----------------------
# Change in grades relative to the control group (no AI). Practice: +48% (GPT
# Base) and +127% (GPT Tutor), from the abstract. Exam: −17% (GPT Base); GPT
# Tutor −0.004 out of 1, statistically indistinguishable from control, about −1%.
def gy(v):  # value in % to y pixel
    return 300 - v * 1.75


XP, XE = 310, 650
chart = [
    text(20, 30, "Grades compared with the control group", size=23, fill=MID, anchor="start"),
    # Axis labels for the two moments.
    text(XP, 400, "Practice, with AI", size=26, weight=600),
    text(XE, 400, "Exam, without AI", size=26, weight=600),
    # Control baseline.
    f'<line x1="150" y1="{gy(0)}" x2="850" y2="{gy(0)}" stroke="{GREY}" stroke-width="2" stroke-dasharray="7 6"/>',
    text(150, gy(0) + 26, "Control group, no AI", size=21, fill=GREY, anchor="start"),
    # GPT Tutor (hints, not answers).
    path(f"M{XP} {gy(127)} L{XE} {gy(-1)}", color=GREEN, width=5, end=False),
    f'<circle cx="{XP}" cy="{gy(127)}" r="9" fill="{GREEN}"/>',
    f'<circle cx="{XE}" cy="{gy(-1)}" r="9" fill="{GREEN}"/>',
    text(XP - 22, gy(127) + 8, "+127%", size=31, weight=600, anchor="end"),
    text(XE + 22, gy(-1) - 14, "no difference", size=25, weight=600, fill=DARK, anchor="start"),
    text(XP - 22, gy(127) + 40, ["Tutor:", "hints, not answers"], size=23, fill=MID, anchor="end", gap=1.25),
    # GPT Base (standard chat interface).
    path(f"M{XP} {gy(48)} L{XE} {gy(-17)}", color=DARK, width=5, end=False),
    f'<circle cx="{XP}" cy="{gy(48)}" r="9" fill="{DARK}"/>',
    f'<circle cx="{XE}" cy="{gy(-17)}" r="9" fill="{DARK}"/>',
    text(XP - 22, gy(48) + 8, "+48%", size=31, weight=600, anchor="end"),
    text(XE + 22, gy(-17) + 28, "−17%", size=31, weight=600, anchor="start"),
    text(XP - 22, gy(48) + 40, ["Standard", "chatbot"], size=23, fill=MID, anchor="end", gap=1.25),
]
save("practice-exam-bastani.svg", svg(900, 420, "\n".join(chart)))


# 11. Three illusions of understanding: Messeri & Crockett 2024, Nature ---------
def illusion(x, title, visual, think, fact):
    out = [
        box(x, 0, 380, 330, LIGHT, r=16),
        text(x + 190, 42, title, size=25, weight=600),
        visual,
        text(x + 30, 196, "YOU THINK", size=14, weight=600, fill=MID, anchor="start"),
        text(x + 30, 222, think, size=19, anchor="start"),
        text(x + 30, 266, "IN FACT", size=14, weight=600, fill=MID, anchor="start"),
        text(x + 30, 292, fact, size=19, weight=600, anchor="start", gap=1.25),
    ]
    return "\n".join(out)


def depth(x):  # what you think you understand versus what you do
    return (
        box(x + 130, 66, 46, 92, "none", stroke=GREY, r=6, dash=True)
        + box(x + 204, 124, 46, 34, DARK, r=6)
        + f'<line x1="{x + 110}" y1="160" x2="{x + 270}" y2="160" stroke="{DARK}" stroke-width="2"/>'
    )


def breadth(x):  # all questions, and the few the tool can test
    dots = []
    for i, (dx, dy) in enumerate([(-40, -22), (-12, -36), (22, -30), (44, -6), (36, 22), (6, 36),
                                  (-28, 26), (-48, 6), (-14, 0), (16, 4), (-2, 20), (12, -14)]):
        dots.append(f'<circle cx="{x + 190 + dx}" cy="{112 + dy}" r="5" fill="{GREY}"/>')
    return (
        f'<circle cx="{x + 190}" cy="112" r="58" fill="white" stroke="{GREY}" stroke-width="2"/>'
        + f'<circle cx="{x + 214}" cy="104" r="22" fill="{LIME}"/>'
        + "".join(dots)
        + f'<circle cx="{x + 206}" cy="98" r="5" fill="{DARK}"/><circle cx="{x + 222}" cy="110" r="5" fill="{DARK}"/>'
    )


def objectivity(x):  # a balance that looks level but is not
    cx = x + 190
    return (
        f'<g stroke="{DARK}" stroke-width="4" stroke-linecap="round" fill="none">'
        f'<path d="M{cx} 70 L{cx} 156 M{cx - 30} 156 L{cx + 30} 156"/>'
        f'<path d="M{cx - 62} 92 L{cx + 62} 76"/>'
        f'<path d="M{cx - 62} 92 L{cx - 78} 128 L{cx - 46} 128 Z M{cx + 62} 76 L{cx + 46} 112 L{cx + 78} 112 Z"/>'
        f'</g><circle cx="{cx}" cy="70" r="6" fill="{DARK}"/>'
    )


ill = [
    illusion(0, "Explanatory depth", depth(0),
             "you understand the analysis", ["you understand the model’s", "explanation of it"]),
    illusion(410, "Exploratory breadth", breadth(410),
             "you explore every question", ["you explore the questions", "the tool can test"]),
    illusion(820, "Objectivity", objectivity(820),
             "the tool has no standpoint", ["it carries those of its", "training data and makers"]),
]
save("three-illusions.svg", svg(1200, 330, "\n".join(ill)))


# 12. AI joins an ecosystem of reproducibility tools --------------------------
# Years: R 1.0.0 (Feb 2000); Sweave (Leisch 2002); git (2005); testthat
# (Wickham 2011, R Journal); research compendium (Marwick, Boettiger & Mullen 2018).
TOOLS = [
    ("2000", "Scripts", "R"),
    ("2002", "Literate reports", "Sweave, now Quarto"),
    ("2005", "Version control", "git"),
    ("2011", "Tests", "testthat"),
    ("2018", "Project structure", "research compendium"),
]
eco = [
    box(400, 0, 400, 92, LIME, r=16),
    text(600, 40, "AI agent · 2025", size=26, weight=600),
    text(600, 72, "drafts the code, files and commits", size=19),
]
for i, (year, name, example) in enumerate(TOOLS):
    x = i * 246
    cx = x + 108
    eco += [
        path(f"M600 92 C600 140 {cx} 130 {cx} 182", color=GREY, width=2.5),
        box(x, 190, 216, 140, LIGHT, r=14),
        text(cx, 236, year, size=30, weight=600),
        text(cx, 274, name, size=20, weight=600),
        text(cx, 304, example, size=16, fill=MID),
    ]
eco += [
    box(0, 352, 1200, 64, DARK, r=14),
    text(600, 393, "Your project: reproducible with or without the AI", size=22, weight=600, fill="white"),
]
save("ai-ecosystem.svg", svg(1200, 416, "\n".join(eco)))


# 13. The logistic curve and its three parameters -----------------------------
# A made-up curve, not the round goby data: asym is the ceiling, xmid the year
# of the fastest rise (the curve is at half the ceiling), scal the pace.
X0, X1, YB, YT = 100, 790, 450, 110  # plot area: left, right, bottom, ceiling


def logistic_path(scal, mid=0.5, n=120):
    pts = []
    for i in range(n + 1):
        t = i / n
        v = 1 / (1 + math.exp((mid - t) / scal))
        pts.append(f"{X0 + t * (X1 - X0):.1f},{YB - v * (YB - YT):.1f}")
    return "M" + " L".join(pts)


xm = X0 + 0.5 * (X1 - X0)
ym = (YB + YT) / 2
lg = [
    path(f"M{X0},{YB + 10} L{X0},40", end=False),
    path(f"M{X0 - 10},{YB} L{X1 + 20},{YB}", end=False),
    text(X1 + 20, YB + 40, "Year", 19, 400, MID, "end"),
    f'<text x="0" y="0" font-size="19" fill="{MID}" text-anchor="end" transform="translate(68,40) rotate(-90)">Watersheds reached</text>',
    f'<line x1="{X0}" y1="{YT}" x2="{X1 + 20}" y2="{YT}" stroke="{MID}" stroke-width="2.5" stroke-dasharray="8 6"/>',
    text(X0 + 14, YT - 14, "<tspan font-weight='600'>asym</tspan>: the ceiling", 21, 400, DARK, "start"),
    f'<line x1="{xm}" y1="{YB}" x2="{xm}" y2="{ym}" stroke="{MID}" stroke-width="2.5" stroke-dasharray="8 6"/>',
    path(logistic_path(0.19), color=GREY, dash=True, end=False),
    path(logistic_path(0.085), end=False, width=5),
    f'<circle cx="{xm}" cy="{ym}" r="9" fill="{LIME}" stroke="{DARK}" stroke-width="3"/>',
    text(xm, YB + 40, "<tspan font-weight='600'>xmid</tspan>: the year of the fastest rise", 21),
    text(560, 320, "<tspan font-weight='600'>scal</tspan>: the pace", 21, 400, DARK, "start"),
    path("M560,349 L600,349", end=False, width=5),
    text(612, 355, "small: a fast rise", 18, 400, DARK, "start"),
    path("M560,381 L600,381", color=GREY, dash=True, end=False),
    text(612, 387, "large: a slow rise", 18, 400, MID, "start"),
]
save("logistic-parameters.svg", svg(820, 500, "\n".join(lg)))


# 14. What cleaning does to a few made-up records -----------------------------
MONO = "JetBrains Mono, Menlo, Consolas, monospace"
RED = "#c0392b"


def cell(x, y, w, h, value, fill="#ffffff", colour=DARK, mono=True, weight=400, size=19):
    family = MONO if mono else FONT
    return (
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{LIGHT}" stroke-width="2"/>'
        f'<text x="{x + 12}" y="{y + h / 2 + 7}" font-size="{size}" font-weight="{weight}" '
        f'fill="{colour}" font-family="{family}">{value}</text>'
    )


def badge(x, y, n, fill=DARK):
    return (
        f'<circle cx="{x}" cy="{y}" r="14" fill="{fill}"/>'
        f'<text x="{x}" y="{y + 6}" font-size="17" font-weight="600" fill="white" text-anchor="middle">{n}</text>'
    )


H = 44
cl = [text(0, 26, "As read", 22, 600, DARK, "start")]
cols = [("coordinates", 190), ("date", 150), ("state", 120), ("status", 160)]
rows = [
    ("42.1, −82.4", "2004-7-15", "ON", "established"),
    ("43.2, −79.1", "2005-7", "QC", "—"),
    ("42.3, −83.0", "2006", "Michigan", "established"),
    ("45.0, −74.6", "2007-1-1", "ONT", "failed"),
    ("42.1, −82.4", "2004-7-15", "ON", "established"),
]
y = 40
x = 0
for name, w in cols:
    cl.append(cell(x, y, w, H, name, LIGHT, DARK, False, 600, 18))
    x += w
for r, values in enumerate(rows):
    y = 40 + H * (r + 1)
    x = 0
    removed = r >= 3
    for (name, w), v in zip(cols, values):
        colour = GREY if removed or v == "—" else DARK
        cl.append(cell(x, y, w, H, v, "#ffffff", colour))
        x += w
    if removed:
        cl.append(f'<line x1="6" y1="{y + H / 2}" x2="{x - 6}" y2="{y + H / 2}" stroke="{RED}" stroke-width="3"/>')
        cl.append(badge(x + 28, y + H / 2, "3" if r == 3 else "4", RED))
        cl.append(text(x + 52, y + H / 2 + 7, "failed" if r == 3 else "duplicate", 18, 400, RED, "start"))
top_end = 40 + H * 6
cl.append(arrow(310, top_end + 14, 310, top_end + 66))
cl.append(f'<text x="330" y="{top_end + 48}" font-size="19" fill="{MID}" font-family="{MONO}">clean_occurrences()</text>')
y0 = top_end + 110
cl.append(text(0, y0 - 14, "Cleaned", 22, 600, DARK, "start"))
cols2 = [("date", 160), ("year", 90), ("month", 100), ("state", 140), ("status", 160)]
x = 0
for name, w in cols2:
    cl.append(cell(x, y0, w, H, name, LIGHT, DARK, False, 600, 18))
    x += w
cl.append(badge(160 - 24, y0 + H / 2, "1"))
cl.append(badge(160 + 90 + 100 + 140 - 24, y0 + H / 2, "2"))
rows2 = [
    (("2004-07-15", 0), ("2004", 0), ("7", 0), ("Ontario", 1), ("established", 0)),
    (("2005-07-01", 1), ("2005", 0), ("7", 0), ("Quebec", 1), ("—", 0)),
    (("2006-01-01", 1), ("2006", 0), ("NA", 1), ("Michigan", 0), ("established", 0)),
]
for r, values in enumerate(rows2):
    y = y0 + H * (r + 1)
    x = 0
    for (name, w), (v, changed) in zip(cols2, values):
        colour = GREY if v == "—" else DARK
        cl.append(cell(x, y, w, H, v, LIME_LIGHT if changed else "#ffffff", colour))
        x += w
save("cleaning-rules.svg", svg(800, y0 + H * 4 + 4, "\n".join(cl)))


# 15. The last line of devtools::test() ------------------------------------
# The console lines are the real output of devtools::test(filter =
# "clean_occurrences") on the template's day2 branch, with ProgressReporter.
te = [box(0, 0, 900, 250, "#ffffff", LIGHT, r=12)]
console = [
    ("> devtools::test()", MID),
    ("ℹ Testing workshop", DARK),
    ("✔ | F W  S  OK | Context", DARK),
    ("✔ |          5 | clean_occurrences", DARK),
    ("══ Results ════════════════════════", DARK),
]
for i, (line, colour) in enumerate(console):
    te.append(
        f'<text x="28" y="{44 + i * 34}" font-size="21" fill="{colour}" font-family="{MONO}" '
        f'style="white-space: pre" xml:space="preserve">{line}</text>'
    )
segments = [("FAIL 0", 70), ("WARN 0", 270), ("SKIP 0", 470), ("PASS 5", 670)]
yl = 222
te.append(f'<text x="28" y="{yl}" font-size="24" font-weight="700" fill="{DARK}" font-family="{MONO}">[</text>')
for i, (seg, sx) in enumerate(segments):
    te.append(box(sx - 12, yl - 30, 150, 42, LIME_LIGHT, LIME, r=8))
    te.append(f'<text x="{sx}" y="{yl}" font-size="24" font-weight="700" fill="{DARK}" font-family="{MONO}">{seg}</text>')
    if i < 3:
        te.append(f'<text x="{sx + 160}" y="{yl}" font-size="24" fill="{DARK}" font-family="{MONO}">|</text>')
te.append(f'<text x="{670 + 160}" y="{yl}" font-size="24" font-weight="700" fill="{DARK}" font-family="{MONO}">]</text>')
labels = [
    ["expectations", "not met"],
    ["warnings, even", "when tests pass"],
    ["tests", "not run"],
    ["expectations", "met"],
]
for (seg, sx), lab in zip(segments, labels):
    te.append(arrow(sx + 63, yl + 18, sx + 63, yl + 62))
    te.append(text(sx + 63, yl + 94, lab, 23, 400, DARK))
save("test-results.svg", svg(900, 375, "\n".join(te)))
