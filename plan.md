# Workshop: reproducible research with R and AI

Two-day, in-person workshop for academic ecologists (grad students, postdocs, faculty) with intermediate R experience. 

## Goal

Participants leave with a GitHub repository that runs from raw data to a rendered manuscript with one command, built with AI assistance, and with the habits that keep AI-assisted work transparent and reproducible: version control, functions, scripted analysis from raw data to manuscript, code review, and disclosure.

## Design

- **One shared case.** Everyone builds the same project from the same template and dataset. Nobody works on their own data to limit the amount of time lost to uncontrollables during the event. 
- **Two roles of AI.** Claude writes the code; a reproducible method requires that the committed, reviewed code is the method, not the prompt. A local LLM is a step inside the analysis; a reproducible method requires a pinned model, fixed settings, validation, and reporting.
- **Package structure, not package teaching.** The template is laid out as an R package (`R/`, `DESCRIPTION`, `analysis/run.R`, `manuscript/`) and used as an ordinary project with `devtools::load_all()`. Showing that it is a package is a bonus at the end.
- **Checkpoint branches.** The template carries one branch per block (`day1-pm`, `day2-am`, …) holding the expected state at that point. A participant who falls behind switches branch in Positron.
- **Timing.** Days run 8:30–16:30 with two 30-minute breaks that also serve as buffer.

## Tools

- **IDE:** Positron. Other IDEs are allowed for advanced participants, but will not be supported or troubleshooted by inSileco during the event.
- **Claude:** Claude Code in Positron's terminal, with one API key per participant from a dedicated Anthropic Console workspace. inSileco pays for usage. Positron Assistant with the same key is the fallback for participants uncomfortable in a terminal.
- **Local LLM:** Ollama, with a small model pulled from Hugging Face, called from R with `ellmer` (`chat_ollama()`).
- **Manuscript:** Quarto manuscript project, rendered to HTML and Word. No PDF, which would require LaTeX.

## Case study

> **To revise:** the dataset and the case study's question are not settled. The candidate is a plant group in Québec from herbarium records (for example, orchids), because herbarium specimens usually fill the `habitat` field, often in French and English. Its habitat fill rate and file size must be checked, and it may be replaced by better-suited data. The question should stay simple and avoid maps; one option is "how have records of the group changed over time, and in which habitats?", which links Day 1's figure to Day 2's habitat classification. Preparing both is a candidate ticket and could be modified for a better suited project that fits with the workshop plan.

A frozen GBIF occurrence download for one group of species in one region. The pipeline downloads it, cleans it, analyses it (for example, occurrence trends by year or region), and makes a figure. The free-text `habitat` field is classified by the local LLM. If a download cannot be fetched by key without a GBIF account, the file is hosted on inSileco's Nextcloud or an S3 bucket, with a public link that lasts as long as the material is public. A fallback would be to host the data on the GitHub repository; only applicable if the data is small enough. 

## Schedule

### Day 1

**8:30–10:30 · Key ideas about modern AI**

By the end of the block, participants know enough about how LLMs work to see why their output must be checked, have used Claude both as a chat and as an agent, and know the rules for the two days. Talk and practice alternate.

- **8:30–8:55 · Welcome and setup check.** Introductions and the goal of the two days. A demo of the end product: the finished repository, `run.R` running, the manuscript rendering. A five-minute orientation to the parts of Positron used this morning: editor, console, terminal, and the Assistant chat. Everyone sends a first message in Claude Code and in Positron Assistant, with the key received in the pre-work. Helpers fix the setups that fail, and keep doing so during the next talk.
- **8:55–9:15 · AI, briefly (talk).** From the field's beginnings to symbolic AI and expert systems, statistical machine learning, deep learning, transformers, chat assistants, and agents. Each step can be anchored in ecology: random forests and MaxEnt in species distribution models, image classification of camera-trap photos, sound classification in acoustic monitoring. Up for discussion.
- **9:15–9:40 · How an LLM works, just enough (talk and demo).** Next-token prediction: the model produces what is plausible, not what is true. Training data and its cutoff date. The context window: the model sees only what it is given. Demo: Claude asked for an R function or a reference that does not exist.
- **9:40–10:10 · Chat compared with agent (talk, then hands-on).** A chat answers in text; an agent reads files, runs code, edits them, and asks permission before acting. Hands-on: compute species richness per site from the warm-up file, once in Positron Assistant's chat and once in Claude Code. Debrief: which version ran the first time, which looked at the actual data, and what the agent did and asked permission for.
- **10:10–10:30 · Integrity and the rules (talk).** Disclosure and authorship: what publishers require, and why an AI cannot be an author. Data that does not go to a hosted model: locations of sensitive species, data under agreements, including Indigenous data, and collaborators' unpublished data; local models, this afternoon, are one answer. The rules, on a slide kept visible for the two days:
  1. You commit only code you've read and understood. A confident explanation from Claude is not a review.
  2. Raw data is never edited; everything from raw data onward is scripted.
  3. Each change is committed with a message saying what changed and why.
  4. No confidential or sensitive data goes to a hosted model.
  5. AI use is disclosed.

  The rules are to be reviewed and discussed by the instructor team.

**11:00–12:00 · The project, git, and first contact with Claude Code**

By the end of the block, participants know where everything lives in the project, can commit and push through Positron's Git panel, can undo a change they don't want, and have made a first change with Claude Code that they reviewed and committed. Git is taught through Positron's Git panel only, not the command line.

- **11:00–11:15 · Tour of the template (follow along).** `data-raw/` holds the raw data, written only by the download step, never edited by hand, and ignored by git: the download step is how the data is reproduced. `R/` holds the functions. `analysis/run.R` is the one script that runs everything. `outputs/` holds figures and tables that can be deleted and regenerated at any time. `data-llm/` will hold the local model's answers on Day 2. `manuscript/` holds the Quarto manuscript. `DESCRIPTION` lists the packages the project needs. `CLAUDE.md` holds the instructions Claude reads in this project. The principle: everything in `outputs/` and the manuscript comes from `data-raw/` and the code.
- **11:15–11:35 · Git in Positron (talk, then hands-on).** Five minutes on what a repository, a commit, a push, and the history are, and why git is the safety net when an AI edits your files. Then:
  1. The Git panel already shows the files Claude created during the warm-up: git sees every change, whoever made it. Participants discard them, then delete `warmup/`, commit, and push.
  2. Participants add their name and a one-line description to `README.md`, read the diff, commit, push, and check the commit on GitHub.
- **11:35–11:55 · First Claude Code session in the project (hands-on).**
  - Read `CLAUDE.md` together: project structure, conventions (functions in `R/`, each documented with a roxygen comment, relative paths, raw data never edited, ask before adding a package), the review checklist, and the rules.
  - Ask Claude to explain the project's structure and how `run.R` is meant to work.
  - Ask Claude to fill in the title, description, and authors in `DESCRIPTION`. Look at what it asks permission for, read the diff in the Git panel, commit, and push.
  - Instructor demo: Claude can also write the commit message and commit. Participants still commit through the panel during the workshop, so that they read each change before it is recorded.
- **11:55–12:00 · Checkpoint.** Every participant's repository on GitHub shows their commits. The `day1-pm` branch holds the state expected at 13:00.

> **For team review:** twenty minutes of git may be too short for participants who have never used it. If so, the first Claude Code session could be shortened by moving its "explain the project" step to block 1's chat-compared-with-agent exercise.

**13:00–15:00 · Building the pipeline with Claude**

By the end of the block, `analysis/run.R` downloads the data, cleans it, analyses it, and saves the figure, from a clean start, and every function in `R/` was planned, reviewed, and committed by the participant.

Each step comes with an exercise sheet that fixes what the step must produce: the function's name, its arguments, and its output (file names, columns). Participants write their own prompts, but every project ends up with the same interfaces, so that the checkpoint branches, the local LLM step, and the manuscript work for everyone.

- **13:00–13:15 · The working loop (talk and demo).** Ask Claude for a plan in plan mode, review the plan, let it write the code, read the diff against the review checklist, run, commit. The review checklist is handed out. Live demo of a real mistake caught in a diff.
- **13:15–13:45 · Step 1, download.** `download_data()` fetches the frozen file into `data-raw/`. Check: the file is there and git does not show it.
- **13:45–14:15 · Step 2, clean.** `clean_occurrences()` applies the cleaning rules given on the sheet (for example, records without coordinates, duplicates, records outside the region or the year range). Check: row counts before and after each rule, as the checklist asks.
- **14:15–14:45 · Step 3, analyse and plot.** A summary function and a plot function answer the case study's question; the figure is saved to `outputs/`.
- **14:45–15:00 · Clean-start run.** Delete `data-raw/` and `outputs/`, run `run.R`, and the figure comes back. Commit and push.

Participants who fall behind within the block copy that step's function from the reference solution in the materials repository and continue.

**15:30–16:30 · Opening the box: a local LLM - Willian**

By the end of the block, participants know what a local model is and what it is made of, have seen how its size and temperature change its answers, and have called it from R. No model is downloaded during the workshop: participants pulled two small models in the pre-work.

- **15:30–15:50 · Local models (talk).** Running locally: the model is a file of weights on your disk, it runs on your laptop, and nothing leaves it. Open-weight models compared with hosted ones such as Claude. Hugging Face as the place models are published, and the model card: who trained it, on what, its licence, intended use, and limitations. Size in parameters, and quantization as the compression that makes a model fit in a laptop's memory. Ollama as the program that runs models. Temperature: the model picks each token from a probability distribution; at 0 it takes the most likely one every time, higher values let it pick less likely ones. Instructor demo: pulling a model from Hugging Face with Ollama.
- **15:50–16:05 · Exploring the models (hands-on, in the terminal).** List the two models and their sizes, and open their model cards. Ask both the same ecology question; ask the same question three times at temperature 1, then at 0. Note where an answer is confidently wrong. Instructor demo: a larger model answering the same question.
- **16:05–16:25 · A local model from R (hands-on).** Create a chat with `ellmer::chat_ollama()`, set the temperature, and ask a question from R. Then a first look at tomorrow: ask the model to put a few `habitat` descriptions from the cleaned data into a category, and compare answers across participants.
- **16:25–16:30 · Day 1 wrap-up.** What the project does now, what tomorrow adds, commit and push. The `day2-am` branch holds the state expected at 8:30.

> **To revise:** the two models are not chosen. They must run on a laptop with 8 GB of memory, handle habitat text in French and English, and take about 4 GB of disk together.

### Day 2

**8:30–10:30 · The local LLM as a step in the analysis - Willian**

By the end of the block, the pipeline classifies the `habitat` field with the local model, the classification is reproducible and validated, and participants can say when an LLM is the wrong tool.

- **8:30–8:45 · Day 1 recap and the plan for Day 2.** Participants who did not finish Day 1 switch to the `day2-am` branch.
- **8:45–9:05 · An LLM as a method (talk).** Yesterday, the prompt was not the method, because Claude wrote code that was reviewed and committed. Today, the model's answer is data, so the prompt and the model are part of the method. Asking Claude Code to classify the descriptions itself would give answers nobody can reproduce. What makes the step a method: fixed categories, answers constrained to those categories (structured output), a pinned model and version, temperature 0 and a fixed seed, a versioned prompt file, cached answers, validation, and a log. Ecology anchor: an LLM classifying habitat is like a field observer; you would measure their agreement with a reference before trusting them.
- **9:05–9:50 · Building the step (hands-on).** From an exercise sheet, Claude writes `classify_habitat()`: it reads the prompt file, classifies each unique description once with `ellmer`, restricts answers to the categories, caches them in `data-llm/`, and writes the model, its version, the temperature, the seed, and the date to a log. Participants add it to `run.R`, run it, review, and commit. A ready-made cache is available for laptops too slow to classify everything in time. The cache is committed to git: it is the record of the model's answers, it is small, and a fresh clone does not have to rerun the classification.
- **9:50–10:10 · Validating the step (hands-on).** `validate_classification()` compares the model's answers with the hand-labelled sample provided in the template: agreement rate and a table of where it disagrees. Participants compare their numbers across the room and discuss what level of agreement is acceptable.
- **10:10–10:25 · The same step with Claude.** Change one line to `ellmer::chat_anthropic()` and classify the validation sample only. This comparison is not part of `run.R`, which never calls a hosted model. Compare agreement, time, cost, and where the data went; the data is public here, which would not always be the case.
- **10:25–10:30 · When not to use an LLM (discussion).** When a simple rule or lookup table works, when people cannot agree on the categories either, when the answers cannot be validated, when the data cannot leave the laptop and no local model is good enough, and when the model used cannot be kept and cited.

If time runs short, the comparison with Claude becomes an instructor demo; validation is not shortened.

> **To revise:** the habitat categories, the prompt, and the hand-labelled sample (about 100 descriptions, labelled by the instructors) depend on the dataset. Classification time on an ordinary laptop must be measured during the dry run; the number of unique descriptions may need to be capped.

**11:00–12:00 · Reproducible research with AI**

By the end of the block, participants can list what makes their project reproducible and what it still lacks, know how to disclose each kind of AI use, and have rendered the manuscript skeleton once.

- **11:00–11:20 · What makes this project reproducible (talk).** A walk through the project as built: the data source pinned by its DOI and fetched by the download step; functions in `R/`; `run.R` from raw data to outputs; the git history, which records what changed, when, and why, including Claude's changes; `DESCRIPTION`; `CLAUDE.md`, the versioned instructions given to the AI; the prompt file and the model log; `sessionInfo()`. What it still lacks, as next steps not used in the workshop: `renv` for package versions, automated runs on GitHub, and an archived release cited at publication.
- **11:20–11:30 · Claude as a reviewer (hands-on).** Participants ask Claude Code to check the project against that list and report what is missing, without changing anything. Answers are compared across the room.
- **11:30–11:45 · Disclosing AI use (talk).** Two kinds of use, disclosed differently. AI that helped write the code: a statement naming the tool, its version, what it was used for, and that the authors reviewed the code. AI as a method: reported in the methods like any instrument, with the model, its version, the settings, the prompt, and the validation results. Examples of publishers' policies, and wording participants can reuse this afternoon.
- **11:45–12:00 · The manuscript skeleton.** A tour of `manuscript/`: the Quarto file, `references.bib`, and the project settings, and how figures and numbers will come from `outputs/`. Everyone renders the empty skeleton once, so that Quarto problems surface before lunch and helpers can fix them during the break.

**13:00–15:00 · Writing the manuscript from the pipeline**

By the end of the block, `run.R` goes from raw data to a rendered manuscript, in which every figure, number, and reference comes from the pipeline or from a verified source, and every sentence of the methods matches the code.

The template's manuscript has its sections in place, with a short introduction and discussion already written by the instructors: participants spend their time on what comes from the pipeline, not on writing ecology prose.

- **13:00–13:15 · How the manuscript gets its content (talk and demo).** Code chunks read the files in `outputs/`; they do not rerun the analysis. Numbers are written inline from R. Figures are cross-referenced, and references are cited from `references.bib`.
- **13:15–13:45 · Results (hands-on).** From an exercise sheet listing the numbers and the figure the results must give, participants have Claude write the chunks, then check each number against the outputs. Results include the figure from Day 1 and the habitat classification and its agreement rate from this morning.
- **13:45–14:25 · Methods, drafted by Claude and checked by people (hands-on).** Claude Code drafts the methods from `R/`, `run.R`, the prompt file, and the model log. Participants then check every sentence against the code and correct what does not match, such as a cleaning rule described differently from the one applied, or a version number nobody recorded. The section ends with the two AI disclosure statements, using the wording from the morning.
- **14:25–14:45 · References (hands-on).** References are never typed from memory, by a person or by Claude. The GBIF download is cited from its DOI, R and its packages from tools that generate their references, and the local model from its model card.
- **14:45–15:00 · One command.** The last step of `run.R` renders the manuscript. Participants delete `data-raw/` and `outputs/`, run `run.R`, and get the manuscript. Commit and push.

**15:30–16:30 · Fresh-clone test and wrap-up**

By the end of the workshop, each participant's project has run on someone else's laptop, and participants leave with what they need to work this way on their own projects.

- **15:30–16:00 · Fresh-clone test (in pairs).** Participants' repositories are public, so that a neighbour can clone them; participants may make them private or delete them after the workshop. Each participant clones their neighbour's repository from GitHub, opens it in Positron, and runs `run.R`. Whatever fails is reported to the owner, who fixes it in their own repository, commits, and pushes; the neighbour pulls and runs again. Typical failures: a package missing from `DESCRIPTION`, an absolute path, a file never committed.
- **16:00–16:10 · Bonus: the project is a package.** Participants run `devtools::document()` and open the help page of one of their own functions, generated from its roxygen comment. Instructor demo of `devtools::check()`.
- **16:10–16:25 · Wrap-up.** The two days on one slide: the two roles of AI, the working loop, the review checklist, and the rules. The take-home checklist for starting their own project this way. How to keep using AI after tonight, when the workshop's API keys are revoked: a lab's Claude account, Positron Assistant with a personal key, or local models. Links to the public material.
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
7. Enable Positron Assistant and give it the same key in its settings.
8. Run `check_setup.R`, which checks each step, including a real call to Claude from Claude Code and from Positron Assistant, and submit its output through the setup form.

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
| Project structure: `R/`, `analysis/run.R` with empty steps, `outputs/`, `data-llm/`, `manuscript/`, `DESCRIPTION`, `README.md`, `.gitignore` | `data-raw/` ignored by git |
| `CLAUDE.md` | Structure, conventions, review checklist, and rules |
| `.claude/settings.local.json` placeholder for the API key | Ignored by git |
| Download step pointing to the frozen dataset | Data hosted on GBIF, Nextcloud, or S3 |
| Warm-up file (sites × species CSV) in `warmup/` | |
| Habitat categories and prompt file | |
| Hand-labelled `habitat` sample | About 100 descriptions, labelled by the instructors |
| Manuscript skeleton, with the introduction and discussion written | |
| Checkpoint branches `day1-pm`, `day2-am`, … | Cut from the reference solution |

### Materials repository

Public after the workshop.

| Item | Notes |
| --- | --- |
| Reference solution of the full project | Source of the checkpoint branches and of the per-function catch-up files |
| Slides per block | inSileco brand |
| Demo prompts for Day 1, with screenshots | Tested before the workshop |
| Exercise sheets for the pipeline, the classification step, and the manuscript | Function names, arguments, outputs, cleaning rules, expected numbers |
| Ready-made classification cache | For laptops too slow to classify in time |
| Setup instructions and `check_setup.R` | Tested on macOS, Linux, and Windows |
| Review checklist, Git panel cheat sheet, take-home checklist | One page each |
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
| The local model is too slow on some laptops | Unique descriptions only, a capped number, and the ready-made cache. |
| Participants fall behind | Reference solution per function within a block, checkpoint branches between blocks, and the two 30-minute breaks as buffer. |

## Tickets

Planned tickets of CST-752, in suggested order. All unassigned until the team assigns them.

- **Create the template and materials repositories.** Both under the inSileco organization; the plan moves to the materials repository.
- **Select the case-study dataset and question.** Check habitat fill rate, unique descriptions, and size; freeze the download and choose where it is hosted.
- **Choose the two local models.** A smaller and a larger model that run on 8 GB of memory and handle French and English habitat text.
- **Review the workshop rules and review checklist as a team.**
- **Set up the Anthropic Console workspace and API keys.** One key per participant, low spend limit until Day 1.
- **Define the habitat categories, prompt, and validation sample.** About 100 descriptions labelled by two instructors.
- **Build the reference pipeline from download to habitat classification.** The finished project that participants rebuild.
- **Write the reference manuscript.** Introduction and discussion for the template, and the reference results, methods, and references.
- **Build the template repository and its checkpoint branches.**
- **Write the exercise sheets.** Function names, arguments, and outputs per step, with catch-up files.
- **Write the setup instructions and `check_setup.R`.** Tested on macOS, Linux, and Windows.
- **Create the workshop's Tally forms.** Setup check and feedback.
- **Make the slides, one ticket per block**, so instructors can share them out:
  - Day 1, key ideas about modern AI, with the tested demos and publishers' AI policies.
  - Day 1, the project, git, and first contact with Claude Code.
  - Day 1, building the pipeline with Claude, with the live demo of a mistake caught in a diff.
  - Day 1, opening the box with a local LLM, with the Hugging Face and larger-model demos.
  - Day 2, the local LLM as a step in the analysis.
  - Day 2, reproducible research with AI, with the reusable disclosure wording.
  - Day 2, writing the manuscript from the pipeline.
  - Day 2, fresh-clone test and wrap-up.
- **Write the one-page handouts.** Review checklist, Git panel cheat sheet, take-home checklist.
- **Run a dry run of the workshop.** Timings, API spend, and classification time; sets the spend limit.
- **Run the pre-workshop setup with participants.** Instructions and keys, setup follow-up, drop-in session, venue Wi-Fi.
- **Deliver the workshop.** Raise the limit, run the two days, revoke the keys, publish the material.
