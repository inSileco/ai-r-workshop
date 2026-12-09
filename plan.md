# Workshop: reproducible research with R and AI

Two-day, in-person workshop for academic ecologists (grad students, postdocs, faculty) with intermediate R experience.

## Goal

Participants leave with a GitHub repository that runs from raw data to a rendered manuscript draft with one command, built with AI assistance, and with the habits that keep AI-assisted work transparent and reproducible: version control, functions, tests, scripted analysis from raw data to manuscript, code review, and disclosure. They also leave having thought about the place of people when an AI can do the work for them: delegating a task to an AI is not understanding it, and in academia, understanding is the point.

## Design

- **One shared case.** Everyone builds the same project from the same template and dataset. Nobody works on their own data to limit the amount of time lost to uncontrollables during the event.
- **AI and us, at both ends.** The workshop opens on the duality of AI: it completes a task from a one-line request, and the person who asked does not know what was done or how. The rest of the workshop is our answer to it, and the last block comes back to it with what participants did in between. Each session has a talk and time for discussion; neither becomes the focus of the workshop.
- **Two roles of AI.** Claude writes the code; the committed, reviewed code is the method, not the prompt. A local LLM is explored as a possible step of an analysis, outside the pipeline: participants see what it would take to make it a reproducible method, without building it.
- **Package structure, not package teaching.** The template is laid out as an R package (`R/`, `tests/`, `DESCRIPTION`, `analysis/run.R`, `manuscript/`) and used as an ordinary project with `devtools::load_all()`. Tests are the one package feature taught.
- **Exercise sheets fix the interfaces.** Each pipeline step comes with a sheet giving the function's name, arguments, and output. Participants write their own prompts, but every project ends up with the same interfaces, so that the tests and the manuscript draft work for everyone.
- **Timing.** Days run 8:30–16:30 with two 30-minute breaks that also serve as buffer.

> **For team review:** checkpoint branches (one branch per block holding the expected state, which a participant who falls behind switches to) may be dropped. Without them, the catch-up is the reference solution of each function and the Day 2 11:00 block.

## Tools

- **IDE:** Positron. Other IDEs are allowed for advanced participants, but will not be supported or troubleshooted by inSileco during the event.
- **Claude:** Claude Code in Positron's terminal. Participants who have a Claude account use it; inSileco provides access to those who do not, through an API key or a seat on a workshop Team plan, chosen once the material is covered.
- **Local LLM:** Ollama, with two small models pulled from Hugging Face, called from R with `ellmer` (`chat_ollama()`).
- **Manuscript draft:** Quarto manuscript project, rendered to HTML and Word. No PDF, which would require LaTeX.

## Case study

> **To revise:** the dataset and the case study's question are not settled. The candidate is a plant group in Québec from herbarium records (for example, orchids). Its file size must be checked, and it may be replaced by better-suited data. The question should stay simple and avoid maps; one option is "how have records of the group changed over time?". Preparing it is a candidate ticket and could be modified for a better suited project that fits with the workshop plan.

A frozen GBIF occurrence download for one group of species in one region. The pipeline downloads it, cleans it, analyses it (for example, occurrence trends by year or region), makes a figure, and renders a manuscript draft. If a download cannot be fetched by key without a GBIF account, the file is hosted on inSileco's Nextcloud or an S3 bucket, with a public link that lasts as long as the material is public. A fallback would be to host the data on the GitHub repository; only applicable if the data is small enough.

## Schedule

### Day 1

**8:30–10:30 · AI and us**

Participants know enough about how LLMs work to see why their output must be checked, have experienced the duality of AI, and have talked about what delegating work to an AI does to understanding.

- **Welcome and intro.** Introductions, the goal of the two days, and the end product: the finished repository, `run.R` running, the manuscript draft rendering. Everyone copies the template with GitHub's "Use this template" and clones it from Positron. Helpers fix the setups that still fail.
- **History and philosophy of AI (talk).** From expert systems to agents, anchored in ecology; how an LLM works, just enough to see that it produces what is plausible, not what is true; what has already gone wrong; the duality between delegating a task and understanding it; the place of people in decisions, and why it matters in academia.
- **Claude Code on raw data (exercise).** In an empty folder outside the project, holding only the warm-up file `sites.csv`, everyone gives Claude Code the same one-line request, "write an HTML report of species richness per site from `sites.csv`", and opens the report. The debrief asks who decided how zeros, spelling variants, and repeated visits were counted, where the code is, and in which language it was written: the report looks right and explains itself, but the decisions were Claude's and the method is not in the folder.
- **AI and us (discussion).** In small groups, then together: what would you never delegate to an AI? How would you know you understood a result Claude produced?

**11:00–12:00 · Reproducible work with R and AI**

Participants are introduced to how inSileco answers the duality, and the tools it relies on, and have made a first change with Claude Code that they reviewed and committed.

- **Our answer to the AI duality (talk).** Work reproducibly, so that every step Claude takes can be seen, checked, and run again: a project structure, git to see every change, instructions to Claude in `CLAUDE.md`, a review of each diff, and tests. The workshop's rules.
- **Tools of the trade (talk and hands-on).** The template's structure; git through Positron's Git panel; `CLAUDE.md`; a first change made by Claude Code in the project, read in the diff, committed, and pushed.

**13:00–16:30 · Building the pipeline with R and Claude, part 1**

`analysis/run.R` downloads the data, cleans it, analyses it, and saves the figure, from a clean start, and every function in `R/` was planned, reviewed, and committed by the participant.

- **Project objective, afternoon plan, and how-to (instructions).** The case study's question, the exercise sheets, and the working loop: ask Claude for a plan, review it, let it write the code, read the diff against the review checklist, run, commit. 
- **Building the pipeline (exercise).** Download, clean, analyse, plot, one function per step, each planned and reviewed with Claude. The block ends with a clean-start run: empty `data-raw/` and `outputs/`, run `run.R`, and the figure comes back.
- **Close of Day 1 (talk, 10 minutes).** What was built, and what Day 2 does with it. Everyone commits and pushes.

### Day 2

**8:30–10:30 · Building the pipeline with R and Claude, part 2**

The pipeline's functions have tests whose expectations the participants wrote, and `run.R` renders a manuscript draft whose methods match the code and that discloses the use of AI.

- **Testing what Claude wrote.** A test states what a function must return, so a change made by Claude cannot silently alter a result; writing one requires knowing the right answer first. Participants write down on small made-up inputs what `clean_occurrences()` and the summary function must return, have Claude write the tests from those expectations, review them, and run `devtools::test()`.
- **Drafting the manuscript methods from the code.** The template's manuscript draft holds the introduction, the discussion, and the figure read from `outputs/`. Claude drafts the methods from `R/` and `run.R`; participants check every sentence against the code. They add an AI-use statement naming the tool, what it was used for, and what they reviewed. The last step of `run.R` renders the manuscript draft.

**11:00–12:00 · New analysis, updated pipeline**

Participants have used the whole method on their own, without an exercise sheet.

- **One new request, start to finish with the method.** Each participant picks a new question from a short list (for example, records by region, the most-recorded species, or seasonal patterns) and answers it with the method: plan, review, test, and update the manuscript draft. 
- **Catching up.** Participants who are behind finish their pipeline instead.

**13:00–15:00 · New frontiers: local LLMs - Willian**

Participants know what a local model is, have tried one on a classification task from R, and know what it would take to use it as a reproducible step of an analysis. 

- **Background talk.** What a local model is, Hugging Face and model cards, size, and temperature.
- **Exploration (hands-on).** To be determined. 

**15:30–16:30 · AI and us in academia**

Participants have revisited the opening questions in light of the two days, and leave with what they need to work this way on their own projects.

- **Discussion.** The warm-up compared with the method: where Claude saved time, where checking its work took understanding. AI use in research: what participants will delegate, what they will keep, and how to disclose it.
- **Wrap-up and feedback form.** The take-home checklist, how to keep using AI once the workshop's access is removed, and links to the public material.

## Rules

Shown in the 11:00 talk on Day 1, kept visible for the two days, and written in the template's `CLAUDE.md`.

1. Commit only code you have read and understood. The AI's explanation of its own code is not a review: check the change against the checklist.
2. Raw data stays as downloaded: code reads it but never changes it.
3. Commit each change on its own, with a message saying what changed and why.
4. Never give confidential or sensitive data (personal data, locations of threatened species) to a hosted model such as Claude or ChatGPT.
5. Disclose AI use in the manuscript and in each commit made with AI.

> **For team review:** the rules and the review checklist are to be reviewed and discussed by the instructor team.

## Review checklist

Applied to every change Claude proposes, before accepting it. It is a one-page handout and a section of the template's `CLAUDE.md`.

| Check | Example in this project | How to check |
| --- | --- | --- |
| Paths | `read.csv("/Users/.../gbif.csv")`, `setwd()` | Look for paths starting with `/`, `~` or `C:`, and for `setwd()` |
| Rows lost or added without warning | `filter(year > 2000)` drops missing years; `inner_join()` drops unmatched species; `drop_na()`; a join on a non-unique key duplicates rows | Count rows before and after each step |
| Hard-coded values | Bounding box or threshold inside a function; a count typed in the text | Look for numbers inside functions and in the manuscript text |
| Invented functions or arguments | `rgbif::occ_clean()`; a misnamed argument silently ignored | Run it; read `?function` |
| Packages | A package that does not exist or is not the one meant; a GitHub package not updated in years; a new package missing from `DESCRIPTION` | Look it up on CRAN or GitHub: it exists, it is the one meant, it is maintained; it is in `DESCRIPTION` |
| Scope | Asked to fix the figure, it also rewrote cleaning, edited raw data, or added an unlisted package | Read the whole diff |

> **To review**

## Pre-workshop setup

Setup only: no reading and no exercises. The instructions, `setup/instructions.qmd`, and the setup check, `setup/check_setup.R`, are in the materials repository, which is public by the time the setup goes out. Participants read the instructions at <https://ai-r-workshop.app.insileco.io/?private_link_token=K5HnWenHVY2XWLXDVRb5MYQ7fpCsD3C6mLnWTx3MXo091PJZwsfBQMzyQZoTgSvT>, published on Posit Connect from `main`.

**Requirements.** A laptop running macOS, Windows, or Linux, with at least 8 GB of memory, 15 GB of free disk space, and the right to install software. University-managed laptops often lack that right; participants must check with their IT department in time.

**Steps.**

1. Install R ≥ 4.4, Positron, git, and Quarto.
2. Create a GitHub account, set the name and email git signs commits with (`usethis::use_git_config()`), and create a token (`usethis::create_github_token()`, `gitcreds::gitcreds_set()`).
3. Install, with `pak`, every R package the template's `DESCRIPTION` lists, from Imports and Suggests. The list in the instructions and in `check_setup.R` matches `DESCRIPTION`, so nothing is installed on Day 1.
4. Install Ollama and pull the two workshop models.
5. Install Claude Code, and log in with their own Claude account if they have one: a personal Pro or Max plan, or a Team or Enterprise plan through their institution. The setup form asks which, if any.
6. Run `check_setup.R` from the materials repository with one `source()` line, and submit its output through the setup form. It checks each step, including a real call to Claude from Claude Code when the participant is logged in, and to a local model from R. Not being logged in is reported as a note, not a failure.

Participants copy the template on Day 1, during the welcome, so that it can be completed until the day before the workshop: a copy made with "Use this template" does not receive later changes.

**Claude access.** Participants without a Claude account are contacted after their setup form, and given an API key or a seat on a workshop Team plan, never a seat in inSileco's own organization. Whatever is given is removed at the end of Day 2. Pro plans can reach their usage limits over two days of steady use; a few spare API keys cover anyone who runs out.

## Material to build

### Template repository

Public and marked as a template on GitHub. It holds only what participants copy on Day 1: no slides, no instructor notes, and no solutions.

| Item | Notes |
| --- | --- |
| Project structure: `R/`, `tests/testthat/`, `analysis/run.R` with empty steps, `outputs/`, `manuscript/`, `explore/`, `data-raw/`, `DESCRIPTION`, `README.md`, `.gitignore` | The contents of `data-raw/` ignored by git |
| `CLAUDE.md` | Structure, conventions, review checklist, and rules |
| Download step pointing to the frozen dataset | Data hosted on GBIF, Nextcloud, or S3 |
| The local LLM exercise's data and script, in `explore/` | Proposed by Willian |
| Manuscript draft skeleton, with the introduction, the discussion, and the figure written | |
| Checkpoint branches, if the team keeps them | Cut from the reference solution |

### Materials repository

Public before the setup goes out, since participants run `setup/check_setup.R` from it. The reference solution is on its own branch. Decks are in `slides/`, one per block, started from `slides/_template.qmd`; decks and HTML documents use the inSileco brand extension in `_extensions/`.

| Item | Notes |
| --- | --- |
| Reference solution of the full project | Pipeline, tests, manuscript draft, and the new-analysis questions; source of the per-function catch-up files |
| Slides per block | inSileco brand |
| Warm-up file `sites.csv`, with its generator, instructor key, and example reports, in `warmup/` | Handed out on Day 1, outside the template. Ambiguities, not errors: abundances of 0, spelling variants, identifications to genus, repeated visits, sedges not surveyed, and an elevation column |
| Demo prompts for Day 1, with screenshots | Tested before the workshop |
| Exercise sheets for the pipeline, the tests, the manuscript methods, and the local LLM exercise, and the list of new-analysis questions | Function names, arguments, outputs, cleaning rules, expected numbers |
| Setup instructions and `check_setup.R`, in `setup/` | Tested on macOS, Linux, and Windows |
| Review checklist, Git panel cheat sheet, take-home checklist | One page each |
| Discussion questions for the opening and closing sessions | |
| Examples of publishers' AI policies, and reusable wording for the AI-use statement | |
| Instructor notes and timings | |

### Elsewhere

| Item | Where |
| --- | --- |
| Claude access for participants without an account: API keys or workshop Team seats | Anthropic Console or a workshop Team plan |
| Setup form, collecting each participant's `check_setup.R` output | Tally |
| Feedback form | Tally |
| Frozen dataset, if not fetched from GBIF | Nextcloud or S3, public link |


## Tickets

Planned tickets of CST-752, in suggested order. All unassigned until the team assigns them.

- **Create the template and materials repositories.** Both under the inSileco organization; the plan lives in the materials repository.
- **Select the case-study dataset and question.** Check file size; freeze the download and choose where it is hosted.
- **Review the workshop rules and review checklist as a team.**
- **Provide Claude access to participants without an account.** API keys or seats on a workshop Team plan, chosen by cost once the material is covered; spare keys for participants who reach their plan's limits.
- **Define the local LLM exercise and choose its models.** Proposed by Willian; the exercise may use other data than the case study, and both models run on 8 GB of memory.
- **Build the reference pipeline and its tests.** The finished project that participants rebuild, with the new-analysis questions.
- **Write the reference manuscript draft.** Introduction, discussion, and figure for the template, and the reference methods and AI-use statement.
- **Build the template repository.** With its checkpoint branches, if the team keeps them.
- **Write the exercise sheets.** Pipeline, tests, and manuscript methods, the list of new-analysis questions, and the catch-up files.
- **Write the setup instructions and `check_setup.R`.** Tested on macOS, Linux, and Windows.
- **Create the workshop's Tally forms.** Setup check and feedback.
- **Make the slides, one ticket per block**, so instructors can share them out:
  - Day 1, AI and us, with the discussion questions and verified examples of what has gone wrong.
  - Day 1, reproducible work with R and AI, with the rules.
  - Day 1, building the pipeline with R and Claude, part 1, with the live demo of a mistake caught in a diff and the close of Day 1.
  - Day 2, building the pipeline with R and Claude, part 2, with publishers' AI policies and the wording of the AI-use statement.
  - Day 2, new analysis, updated pipeline.
  - Day 2, new frontiers: local LLMs.
  - Day 2, AI and us in academia, with the closing discussion questions.
- **Run the pre-workshop setup with participants.** Instructions, setup follow-up, Claude access for those without an account, drop-in session, venue Wi-Fi.
