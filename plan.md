# Workshop: reproducible research with R and AI

Two-day, in-person workshop for academic ecologists (grad students, postdocs, faculty) with intermediate R experience.

## Goal

Participants leave with a GitHub repository that runs from raw data to a rendered manuscript draft with one command, built with AI assistance, and with the habits that keep AI-assisted work transparent and reproducible: version control, functions, tests, scripted analysis from raw data to manuscript, code review, and disclosure. They also leave having thought about the place of people when an AI can do the work for them: delegating a task to an AI is not understanding it, and in academia, understanding is the point.

## Design

- **One shared case.** Everyone builds the same project from the same template and dataset. Nobody works on their own data to limit the amount of time lost to uncontrollables during the event.
- **AI and us, at both ends.** The workshop opens and closes on the place of people when AI does most tasks well: what it means to get an answer without knowing how it was produced, and what that means for learning and for academic work. Each session has a talk and time for discussion; neither becomes the focus of the workshop.
- **Two roles of AI.** Claude writes the code; the committed, reviewed code is the method, not the prompt. A local LLM is explored as a possible step of an analysis, outside the pipeline: participants see what it would take to make it a reproducible method, without building it.
- **Package structure, not package teaching.** The template is laid out as an R package (`R/`, `tests/`, `DESCRIPTION`, `analysis/run.R`, `manuscript/`) and used as an ordinary project with `devtools::load_all()`. Tests are the one package feature taught.
- **Checkpoint branches.** The template carries one branch per block (`day1-pm`, `day2-am`, …) holding the expected state at that point. A participant who falls behind switches branch in Positron.
- **Timing.** Days run 8:30–16:30 with two 30-minute breaks that also serve as buffer.

## Tools

- **IDE:** Positron. Other IDEs are allowed for advanced participants, but will not be supported or troubleshooted by inSileco during the event.
- **Claude:** Claude Code in Positron's terminal, with one API key per participant from a dedicated Anthropic Console workspace. inSileco pays for usage.
- **Local LLM:** Ollama, with two small models pulled from Hugging Face, called from R with `ellmer` (`chat_ollama()`).
- **Manuscript draft:** Quarto manuscript project, rendered to HTML and Word. No PDF, which would require LaTeX.

## Case study

> **To revise:** the dataset and the case study's question are not settled. The candidate is a plant group in Québec from herbarium records (for example, orchids). Its file size must be checked, and it may be replaced by better-suited data. The question should stay simple and avoid maps; one option is "how have records of the group changed over time?". The local LLM exploration needs a sample of free-text `habitat` descriptions, which herbarium records usually provide, often in French and English. Preparing both is a candidate ticket and could be modified for a better suited project that fits with the workshop plan.

A frozen GBIF occurrence download for one group of species in one region. The pipeline downloads it, cleans it, analyses it (for example, occurrence trends by year or region), makes a figure, and renders a manuscript draft. If a download cannot be fetched by key without a GBIF account, the file is hosted on inSileco's Nextcloud or an S3 bucket, with a public link that lasts as long as the material is public. A fallback would be to host the data on the GitHub repository; only applicable if the data is small enough.

## Schedule

| | Day 1 | Day 2 |
| --- | --- | --- |
| 8:30–10:30 | AI and us | Exploring a local LLM |
| 11:00–12:00 | The project, git, and first contact with Claude Code | Reproducible research with AI |
| 13:00–15:00 | Building the pipeline with Claude | Tests, then extending the project |
| 15:30–16:30 | Manuscript draft from the pipeline, and ready for Day 2 | AI and us, revisited, and wrap-up |

### Day 1

**8:30–10:30 · AI and us**

By the end of the block, participants know enough about how LLMs work to see why their output must be checked, have thought and talked about what delegating work to an AI does to understanding, have used Claude Code for the first time, and know the rules for the two days.

- **8:30–8:50 · Welcome and setup check.** Introductions and the goal of the two days. A demo of the end product: the finished repository, `run.R` running, the manuscript draft rendering. A five-minute orientation to Positron: editor, console, and terminal. Everyone sends a first message in Claude Code with the key received in the pre-work. Helpers fix the setups that fail, and keep doing so during the talk.
- **8:50–9:35 · AI and us (talk).**
  - AI, briefly: from symbolic AI and expert systems to statistical machine learning, deep learning, transformers, chat assistants, and agents, anchored in ecology (random forests and MaxEnt in species distribution models, camera-trap image classification, acoustic monitoring).
  - How an LLM works, just enough: it produces what is plausible, not what is true; it sees only what it is given. Demo: Claude asked for an R function or a reference that does not exist. Demo: the same task in a chat and in Claude Code, which reads the files, runs code, and asks permission before acting.
  - What has already gone wrong: fabricated references, AI-written text in published papers, agents acting on data.
  - The duality: an AI completes a task from a one-line prompt and returns an answer, while the person who asked has no grasp of what was done or how, and learns nothing from it.
  - The place of people in decisions when AI is better than us at most of the tasks we do, and why it matters in academia, where in-depth understanding is the point.
  - Integrity: disclosure, authorship, and data that does not go to a hosted model (locations of sensitive species, data under agreements, including Indigenous data, collaborators' unpublished data).
- **9:35–10:00 · Discussion.** In small groups, then together, on questions such as: what would you never delegate to an AI? How would you know you understood a result Claude produced? What does a PhD certify if an AI did the analysis?
- **10:00–10:20 · First use of Claude Code (hands-on).** Compute species richness per site from the warm-up file in Claude Code, then ask Claude to explain how it computed it, and check the explanation against the code.
- **10:20–10:30 · The rules**, on a slide kept visible for the two days:
  1. You commit only code you've read and understood. A confident explanation from Claude is not a review.
  2. Raw data is never edited; everything from raw data onward is scripted.
  3. Each change is committed with a message saying what changed and why.
  4. No confidential or sensitive data goes to a hosted model.
  5. AI use is disclosed.

  The rules are to be reviewed and discussed by the instructor team.

> **To revise:** the examples of what has gone wrong must be verified before they go on slides.

**11:00–12:00 · The project, git, and first contact with Claude Code**

By the end of the block, participants know where everything lives in the project, can commit and push through Positron's Git panel, can undo a change they don't want, and have made a first change with Claude Code that they reviewed and committed. Git is taught through Positron's Git panel only, not the command line.

- **11:00–11:15 · Tour of the template (follow along).** `data-raw/` holds the raw data, written only by the download step, never edited by hand, and ignored by git: the download step is how the data is reproduced. `R/` holds the functions, and `tests/` their tests. `analysis/run.R` is the one script that runs everything. `outputs/` holds figures and tables that can be deleted and regenerated at any time. `manuscript/` holds the Quarto manuscript draft. `DESCRIPTION` lists the packages the project needs. `CLAUDE.md` holds the instructions Claude reads in this project. The principle: everything in `outputs/` and the manuscript draft comes from `data-raw/` and the code.
- **11:15–11:35 · Git in Positron (talk, then hands-on).** Five minutes on what a repository, a commit, a push, and the history are, and why git is the safety net when an AI edits your files. Then:
  1. The Git panel already shows the files Claude created during the warm-up: git sees every change, whoever made it. Participants discard them, then delete `warmup/`, commit, and push.
  2. Participants add their name and a one-line description to `README.md`, read the diff, commit, push, and check the commit on GitHub.
- **11:35–11:55 · First Claude Code session in the project (hands-on).**
  - Read `CLAUDE.md` together: project structure, conventions (functions in `R/`, each documented with a roxygen comment, relative paths, raw data never edited, ask before adding a package), the review checklist, and the rules.
  - Ask Claude to explain the project's structure and how `run.R` is meant to work.
  - Ask Claude to fill in the title, description, and authors in `DESCRIPTION`. Look at what it asks permission for, read the diff in the Git panel, commit, and push.
  - Instructor demo: Claude can also write the commit message and commit. Participants still commit through the panel during the workshop, so that they read each change before it is recorded.
- **11:55–12:00 · Checkpoint.** Every participant's repository on GitHub shows their commits. The `day1-pm` branch holds the state expected at 13:00.

> **For team review:** twenty minutes of git may be too short for participants who have never used it. If so, the first Claude Code session could be shortened by moving its "explain the project" step to the 10:00 hands-on.

**13:00–15:00 · Building the pipeline with Claude**

By the end of the block, `analysis/run.R` downloads the data, cleans it, analyses it, and saves the figure, from a clean start, and every function in `R/` was planned, reviewed, and committed by the participant.

Each step comes with an exercise sheet that fixes what the step must produce: the function's name, its arguments, and its output (file names, columns). Participants write their own prompts, but every project ends up with the same interfaces, so that the checkpoint branches, the tests, and the manuscript draft work for everyone.

- **13:00–13:15 · The working loop (talk and demo).** Ask Claude for a plan in plan mode, review the plan, let it write the code, read the diff against the review checklist, run, commit. The review checklist is handed out. Live demo of a real mistake caught in a diff.
- **13:15–13:45 · Step 1, download.** `download_data()` fetches the frozen file into `data-raw/`. Check: the file is there and git does not show it.
- **13:45–14:15 · Step 2, clean.** `clean_occurrences()` applies the cleaning rules given on the sheet (for example, records without coordinates, duplicates, records outside the region or the year range). Check: row counts before and after each rule, as the checklist asks.
- **14:15–14:45 · Step 3, analyse and plot.** A summary function and a plot function answer the case study's question; the figure is saved to `outputs/`.
- **14:45–15:00 · Clean-start run.** Delete `data-raw/` and `outputs/`, run `run.R`, and the figure comes back. Commit and push.

Participants who fall behind within the block copy that step's function from the reference solution in the materials repository and continue.

**15:30–16:30 · Manuscript draft from the pipeline, and ready for Day 2**

By the end of the day, `run.R` goes from raw data to a rendered manuscript draft, and every participant's local model answers from the terminal and from R.

The template's manuscript draft has its sections in place, with a short introduction and discussion already written by the instructors: participants spend their time on what comes from the pipeline, not on writing ecology prose.

- **15:30–16:10 · Manuscript draft (talk, then hands-on).** Code chunks read the files in `outputs/`; they do not rerun the analysis. Participants have Claude add the figure and a results paragraph whose numbers are computed inline, check each number against the outputs, and cite the dataset from its DOI. References are never typed from memory, by a person or by Claude. The last step of `run.R` renders the manuscript draft; a clean-start run checks it. Commit and push.
- **16:10–16:25 · Ready for Day 2 (Willian).** Five minutes on what a local model is. Everyone runs one of the two models from the terminal and from R with `ellmer::chat_ollama()`, so that a failing setup is fixed before Day 2.
- **16:25–16:30 · Day 1 wrap-up.** The `day2-am` branch holds the state expected at 8:30.

### Day 2

**8:30–10:30 · Exploring a local LLM - Willian**

By the end of the block, participants know what a local model is and what it is made of, have seen how its size and temperature change its answers, have tried it on a classification task from R, and know what it would take to use it as a reproducible step of an analysis. The exploration lives in its own script; `run.R` does not change. No model is downloaded during the workshop: participants pulled two small models in the pre-work.

- **8:30–8:40 · Day 1 recap.** Participants who did not finish Day 1 switch to the `day2-am` branch.
- **8:40–9:00 · Local models (talk).** Running locally: the model is a file of weights on your disk, it runs on your laptop, and nothing leaves it. Open-weight models compared with hosted ones such as Claude. Hugging Face and the model card: who trained it, on what, its licence, intended use, and limitations. Size in parameters, and quantization. Ollama. Temperature: the model picks each token from a probability distribution; at 0 it takes the most likely one every time. Instructor demo: pulling a model from Hugging Face with Ollama.
- **9:00–9:25 · Exploring the models (hands-on, in the terminal).** List the two models and their sizes, and open their model cards. Ask both the same ecology question; ask the same question three times at temperature 1, then at 0. Note where an answer is confidently wrong. Instructor demo: a larger model answering the same question.
- **9:25–10:10 · Classifying habitat descriptions from R (hands-on).** In `explore/habitat.R`, classify a sample of `habitat` descriptions into fixed categories with `ellmer`, with answers restricted to those categories. Run it twice, and at two temperatures; compare the two models; compare with Claude through `ellmer::chat_anthropic()`; measure agreement with a small hand-labelled sample.
- **10:10–10:30 · An LLM as a method (talk and discussion).** What it would take to put this step in the pipeline: a pinned model and version, temperature 0 and a fixed seed, a versioned prompt, cached answers, validation against a reference, and a log, reported in the methods like any instrument. Ecology anchor: an LLM classifying habitat is like a field observer whose agreement with a reference you would measure before trusting them. When not to use an LLM: when a simple rule works, when people cannot agree on the categories either, when the answers cannot be validated, when the data cannot leave the laptop and no local model is good enough, and when the model cannot be kept and cited.

> **To revise:** the habitat categories and the hand-labelled sample (30 to 50 descriptions, labelled by the instructors) depend on the dataset.

**11:00–12:00 · Reproducible research with AI**

By the end of the block, participants can list what makes their project reproducible and what it still lacks, have checked an AI-written methods section against their own code, and know how to disclose each kind of AI use.

- **11:00–11:20 · What makes this project reproducible (talk).** A walk through the project as built: the data source pinned by its DOI and fetched by the download step; functions in `R/`; `run.R` from raw data to the manuscript draft; the git history, which records what changed, when, and why, including Claude's changes; `DESCRIPTION`; `CLAUDE.md`, the versioned instructions given to the AI; `sessionInfo()`. Would it run on someone else's machine? Instructor demo: a fresh clone of a participant's repository, run from scratch. What it still lacks, as next steps not used in the workshop: `renv` for package versions, automated runs on GitHub, and an archived release cited at publication.
- **11:20–11:30 · Claude as a reviewer (hands-on).** Participants ask Claude Code to check the project against that list and report what is missing, without changing anything. Answers are compared across the room.
- **11:30–11:50 · Methods drafted by Claude, checked against the code (hands-on).** Claude Code drafts the methods from `R/` and `run.R`. Participants check every sentence against the code and correct what does not match, such as a cleaning rule described differently from the one applied, or a version number nobody recorded.
- **11:50–12:00 · Disclosing AI use (talk).** AI that helped write the code: a statement naming the tool, its version, what it was used for, and that the authors reviewed the code. AI as a method: reported like any instrument, as in the morning. Examples of publishers' policies. Participants add the disclosure statement to their manuscript draft.

**13:00–15:00 · Tests, then extending the project**

By the end of the block, the pipeline's functions have tests that participants wrote the expectations for, and participants have used the working loop with less guidance.

- **13:00–13:15 · Why tests (talk).** A test states what a function must return, so a change made by Claude cannot silently alter a result. Writing one requires knowing the right answer first: the opposite of delegating without understanding. `tests/testthat/` and `devtools::test()`.
- **13:15–14:15 · Writing tests (hands-on).** For `clean_occurrences()` and the summary function, participants write down on small made-up inputs what the result must be, then have Claude write the tests from those expectations, review them, and run them. Then they ask Claude to change a cleaning rule and watch which tests fail, and why. Commit and push.
- **14:15–15:00 · Extending the project (hands-on).** Each participant picks a new question from a short list (for example, records by region, the most-recorded species, or seasonal patterns) and adds its function, test, figure, and paragraph in the manuscript draft with the working loop and the review checklist, without a step-by-step sheet. This segment absorbs any delay from earlier in the day.

**15:30–16:30 · AI and us, revisited, and wrap-up**

By the end of the workshop, participants have revisited the opening questions in light of the two days, and leave with what they need to work this way on their own projects.

- **15:30–15:40 · Back to the opening questions (talk).** What the two days showed: where Claude saved time, where checking its work took understanding, and what participants learned by doing compared with what they delegated.
- **15:40–16:10 · Discussion.** In small groups, then together: what will you delegate to an AI in your own research, what will you keep, and how will you know the difference?
- **16:10–16:25 · Wrap-up.** The two days on one slide: the working loop, the review checklist, tests, the rules, and the two roles of AI. Bonus: the project is a package, shown with `devtools::check()`. The take-home checklist for starting their own project this way. How to keep using AI after the workshop, when its API keys are revoked: a lab's Claude account, Positron Assistant with a personal key, or local models. Links to the public material.
- **16:25–16:30 · Feedback form.**

## Review checklist

Applied to every change Claude proposes, before accepting it. It is a one-page handout and a section of the template's `CLAUDE.md`.

| Check | Example in this project | How to check |
| --- | --- | --- |
| Paths | `read.csv("/Users/.../gbif.csv")`, `setwd()` | No absolute paths; everything relative to the project |
| Rows lost without warning | `filter(year > 2000)` drops missing years; `inner_join()` drops unmatched species; `drop_na()` | Row counts before and after each step |
| Hard-coded values | Bounding box or threshold inside a function; a count typed in the text | Values are arguments or computed |
| Invented functions or arguments | `rgbif::occ_clean()`; a misnamed argument silently ignored | Run it; read `?function` |
| Scope | Asked to fix the figure, it also rewrote cleaning, edited raw data, or added an unlisted package | Read the whole diff |

## Pre-workshop setup

Setup only: no reading and no exercises.

**Requirements.** A laptop running macOS, Windows, or Linux, with at least 8 GB of memory, 15 GB of free disk space, and the right to install software. University-managed laptops often lack that right; participants must check with their IT department in time.

**Steps.**

1. Install R ≥ 4.4, Positron, git, and Quarto.
2. Create a GitHub account and a token (`usethis::create_github_token()`, `gitcreds::gitcreds_set()`).
3. Make a public copy of the template with GitHub's "Use this template", with "Include all branches" ticked, and clone it locally from Positron.
4. Install the packages listed in `DESCRIPTION` (`devtools::install_deps()`).
5. Install Ollama and pull the two workshop models.
6. Install Claude Code, and paste the API key received with the instructions into the template's `.claude/settings.local.json`, which git ignores.
7. Run `check_setup.R`, which checks each step, including a real call to Claude from Claude Code and to a local model from R, and submit its output through the setup form.

**API keys.** Each participant receives one key with the instructions. The Console workspace's spend limit stays low until Day 1 (for example, $20 for all participants together), is raised to the workshop budget on Day 1 morning, and all keys are revoked at the end of Day 2.

**Timeline.**

| When | What |
| --- | --- |
| Three weeks before | Instructions and API keys sent to participants |
| One week before | Deadline to submit the setup check |
| A few days before | One-hour online drop-in session for participants whose check failed |
| Day 1, before 8:30 | Spend limit raised to the workshop budget |
| Day 2, after 16:30 | All keys revoked |

Participants with a setup problem write to a single support address; one instructor answers.

## Material to build

### Template repository

Public and marked as a template on GitHub. It holds only what participants copy: no slides, no instructor notes, no solutions outside the checkpoint branches.

| Item | Notes |
| --- | --- |
| Project structure: `R/`, `tests/testthat/`, `analysis/run.R` with empty steps, `outputs/`, `manuscript/`, `explore/`, `DESCRIPTION`, `README.md`, `.gitignore` | `data-raw/` ignored by git |
| `CLAUDE.md` | Structure, conventions, review checklist, and rules |
| `.claude/settings.local.json` placeholder for the API key | Ignored by git |
| Download step pointing to the frozen dataset | Data hosted on GBIF, Nextcloud, or S3 |
| Warm-up file (sites × species CSV) in `warmup/` | |
| Habitat categories, a sample of descriptions, and its hand labels, in `explore/` | 30 to 50 descriptions, labelled by the instructors |
| Manuscript draft skeleton, with the introduction and discussion written | |
| Checkpoint branches `day1-pm`, `day2-am`, … | Cut from the reference solution |

### Materials repository

Public after the workshop.

| Item | Notes |
| --- | --- |
| Reference solution of the full project | Pipeline, tests, manuscript draft, and the exploration script; source of the checkpoint branches and of the per-function catch-up files |
| Slides per block | inSileco brand |
| Demo prompts for Day 1, with screenshots | Tested before the workshop |
| Exercise sheets for the pipeline, the manuscript draft, the exploration, the tests, and the extension questions | Function names, arguments, outputs, cleaning rules, expected numbers |
| Setup instructions and `check_setup.R` | Tested on macOS, Linux, and Windows |
| Review checklist, Git panel cheat sheet, take-home checklist | One page each |
| Discussion questions for the opening and closing sessions | |
| Examples of publishers' AI policies, and reusable disclosure wording | |
| Instructor notes and timings | |

### Elsewhere

| Item | Where |
| --- | --- |
| Console workspace, spend limit, and one key per participant | Anthropic Console |
| Setup form, collecting each participant's `check_setup.R` output | Tally |
| Feedback form | Tally |
| Frozen dataset, if not fetched from GBIF | Nextcloud or S3, public link |

## Risks

| Risk | Mitigation |
| --- | --- |
| Windows: no instructor uses it | Run the full pre-work at least once on a borrowed Windows laptop or a virtual machine. A browser fallback (for example, a GitHub Codespace built from the template) is offered only once tested. |
| Participants without the right to install software | Stated as a requirement; the setup check deadline leaves time to involve their IT department. |
| A setup that still fails on Day 1 | Helpers fix it during the welcome and the first talk. |
| The Console no longer allows a spend limit per workspace | Check during preparation; otherwise, a separate Console organization holding only the workshop credit. |
| Venue Wi-Fi | Models are pulled in the pre-work; the dataset is small enough for 15 simultaneous downloads; Claude needs a working connection, to be confirmed with the venue. |
| Live demos give a different answer than planned | Screenshots of the expected answer are ready. |
| The discussions run over | Each has a fixed slot; the extension exercise on Day 2 absorbs delays. |
| Participants fall behind | Reference solution per function within a block, checkpoint branches between blocks, the extension exercise, and the two 30-minute breaks as buffer. |

## Tickets

Planned tickets of CST-752, in suggested order. All unassigned until the team assigns them.

- **Create the template and materials repositories.** Both under the inSileco organization; the plan lives in the materials repository.
- **Select the case-study dataset and question.** Check file size and the `habitat` descriptions; freeze the download and choose where it is hosted.
- **Choose the two local models.** A smaller and a larger model that run on 8 GB of memory and handle French and English habitat text.
- **Review the workshop rules and review checklist as a team.**
- **Set up the Anthropic Console workspace and API keys.** One key per participant, low spend limit until Day 1.
- **Prepare the habitat exploration sample.** Categories, 30 to 50 descriptions, and their hand labels.
- **Build the reference pipeline and its tests.** The finished project that participants rebuild, with the exploration script.
- **Write the reference manuscript draft.** Introduction and discussion for the template, and the reference results and methods.
- **Build the template repository and its checkpoint branches.**
- **Write the exercise sheets.** Pipeline, manuscript draft, exploration, tests, and extension questions, with catch-up files.
- **Write the setup instructions and `check_setup.R`.** Tested on macOS, Linux, and Windows.
- **Create the workshop's Tally forms.** Setup check and feedback.
- **Make the slides, one ticket per block**, so instructors can share them out:
  - Day 1, AI and us, with the discussion questions, the tested demos, verified examples of what has gone wrong, and publishers' AI policies.
  - Day 1, the project, git, and first contact with Claude Code.
  - Day 1, building the pipeline with Claude, with the live demo of a mistake caught in a diff.
  - Day 1, manuscript draft from the pipeline, and ready for Day 2.
  - Day 2, exploring a local LLM, with the Hugging Face and larger-model demos.
  - Day 2, reproducible research with AI, with the fresh-clone demo and the reusable disclosure wording.
  - Day 2, tests, then extending the project.
  - Day 2, AI and us, revisited, with the closing discussion questions.
- **Write the one-page handouts.** Review checklist, Git panel cheat sheet, take-home checklist.
- **Run a dry run of the workshop.** Timings and API spend; sets the spend limit.
- **Run the pre-workshop setup with participants.** Instructions and keys, setup follow-up, drop-in session, venue Wi-Fi.
- **Deliver the workshop.** Raise the limit, run the two days, revoke the keys, publish the material.
