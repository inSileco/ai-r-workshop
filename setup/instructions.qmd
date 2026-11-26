---
title: "Workshop setup"
subtitle: "Reproducible research with R and AI · December 10 and 11, 2026"
---

Set up your laptop before the workshop, which runs on December 10 and 11, 2026, at the University of Guelph. Setup takes about an hour, most of it downloads. There is nothing to read and no exercise.

When you are done, run the setup check (step 10) and send its result through the setup form by **DATE**. If a step fails, write to **SUPPORT ADDRESS**, or join the online drop-in session on **DATE**.

## Requirements

- A laptop running macOS, Windows, or Linux, with at least 8 GB of memory and 15 GB of free disk space.
- The right to install software on it. University-managed laptops often lack it: if yours does, ask your IT department now.
- The API key you received by email. It is yours alone: do not share it or post it.

## Steps

### 1. R

Install R 4.4 or later from [CRAN](https://cran.r-project.org). If you already have R, check its version with `R.version.string` and update it if it is older.

### 2. Positron

Install [Positron](https://positron.posit.co/download.html), the editor used during the workshop, and open it. It finds R on its own.

### 3. git

- **macOS:** in a terminal, run `xcode-select --install`, and accept.
- **Windows:** install [Git for Windows](https://git-scm.com/downloads/win) with its default options.
- **Linux:** install the `git` package of your distribution, for example `sudo apt install git`.

### 4. Quarto

Install [Quarto](https://quarto.org/docs/get-started/), which renders the manuscript draft.

Then quit Positron and open it again, so that it finds git and Quarto.

### 5. GitHub

1. If you do not have one, create an account on [GitHub](https://github.com).
2. In Positron, in the R console, run these lines one at a time, with your own name and the email of your GitHub account:

   ```r
   install.packages("usethis")
   usethis::use_git_config(user.name = "Your Name", user.email = "you@example.com")
   usethis::create_github_token()
   ```

3. The last line opens GitHub in your browser: keep the suggested settings, select **Generate token**, and copy the token.
4. Back in R, run `gitcreds::gitcreds_set()` and paste the token when asked.

### 6. R packages

In the R console:

```r
install.packages("pak")
pak::pak(c(
  "dplyr", "ggplot2", "readr", "tidyr",
  "devtools", "ellmer", "knitr", "quarto", "rmarkdown", "roxygen2", "testthat",
  "gh", "jsonlite"
))
```

### 7. Ollama and the two local models

1. Install [Ollama](https://ollama.com/download) and open it.
2. In a terminal (in Positron: **Terminal > New Terminal**), pull the two models, about 4 GB together:

   ```sh
   ollama pull SMALL-MODEL
   ollama pull LARGE-MODEL
   ```

### 8. Claude Code

In a terminal:

- **macOS and Linux:** `curl -fsSL https://claude.ai/install.sh | bash`
- **Windows**, in PowerShell: `irm https://claude.ai/install.ps1 | iex`

Then quit Positron and open it again.

### 9. Your API key

In the R console, replace `PASTE-YOUR-KEY` with the key from your email, and run:

```r
home <- if (.Platform$OS.type == "windows") Sys.getenv("USERPROFILE") else path.expand("~")
dir.create(file.path(home, ".claude"), showWarnings = FALSE)
jsonlite::write_json(
  list(env = list(ANTHROPIC_API_KEY = "PASTE-YOUR-KEY")),
  file.path(home, ".claude", "settings.json"),
  auto_unbox = TRUE, pretty = TRUE
)
```

This replaces any Claude Code settings you already have. If you already use Claude Code, write to **SUPPORT ADDRESS** before running it.

### 10. Check your setup

In the R console, in Positron, run:

```r
source("https://raw.githubusercontent.com/inSileco/ai-r-workshop/main/setup/check_setup.R")
```

It checks each step, including a short call to Claude and to a local model, and changes nothing on your computer. Fix what it reports as failed, and run it again. Then copy the block it prints at the end into the [setup form](https://tally.so/r/xVYYRv).
