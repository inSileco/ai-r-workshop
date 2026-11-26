# Check that this computer is ready for the workshop
# "Reproducible research with R and AI".
#
# Run it in R, in Positron:
#   source("https://raw.githubusercontent.com/inSileco/ai-r-workshop/main/setup/check_setup.R")
#
# It changes nothing on your computer. At the end, copy the block between the
# two lines of dashes and paste it into the setup form.

local({

  # The R packages of the workshop project, from its DESCRIPTION file
  packages <- c(
    "dplyr", "ggplot2", "readr", "tidyr",
    "devtools", "ellmer", "knitr", "quarto", "rmarkdown", "roxygen2", "testthat",
    "pak", "gh", "jsonlite"
  )

  # The two local models, pulled with Ollama
  models <- c("SMALL-MODEL", "LARGE-MODEL") # set when the models are chosen (CST-929)

  results <- list()
  record <- function(step, ok, detail = "", hint = "") {
    results[[length(results) + 1]] <<- list(step = step, ok = ok, detail = detail, hint = hint)
    cat(if (isTRUE(ok)) "[ok]     " else if (is.na(ok)) "[note]   " else "[failed] ", step,
        if (nzchar(detail)) paste0(": ", detail) else "", "\n", sep = "")
    if (!isTRUE(ok) && nzchar(hint)) cat("         ", hint, "\n", sep = "")
  }
  attempt <- function(expr) tryCatch(expr, error = function(e) e)
  failed <- function(x) inherits(x, "error")
  run <- function(cmd, args, timeout = 0) {
    out <- attempt(suppressWarnings(system2(cmd, args, stdout = TRUE, stderr = TRUE, timeout = timeout)))
    if (failed(out)) return(out)
    status <- attr(out, "status")
    if (!is.null(status) && status != 0) return(simpleError(paste(out, collapse = " ")))
    out
  }
  restart_hint <- "If you installed it a moment ago, quit Positron, open it again, and rerun this check."

  cat("\nChecking your setup for the workshop...\n\n")

  # 1. R
  record("R 4.4 or later", getRversion() >= "4.4", R.version.string,
         "Install the latest R from https://cran.r-project.org.")

  # 2. R packages
  missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
  record("R packages", length(missing) == 0,
         if (length(missing)) paste("missing:", paste(missing, collapse = ", ")) else paste(length(packages), "packages"),
         "Run step 6 of the instructions again.")

  # 3. git and its identity
  git <- Sys.which("git")
  if (!nzchar(git)) {
    record("git", FALSE, "not found", paste("Install git (step 3 of the instructions).", restart_hint))
  } else {
    record("git", TRUE, paste(run(git, "--version"), collapse = " "))
    name <- run(git, c("config", "--global", "user.name"))
    email <- run(git, c("config", "--global", "user.email"))
    ok <- !failed(name) && !failed(email) && length(name) && length(email) && nzchar(name[1]) && nzchar(email[1])
    record("git name and email", ok, if (ok) paste0(name[1], " <", email[1], ">") else "not set",
           "Run usethis::use_git_config(user.name = \"Your Name\", user.email = \"you@example.com\").")
  }

  # 4. GitHub token
  if (requireNamespace("gh", quietly = TRUE)) {
    me <- attempt(gh::gh_whoami())
    ok <- !failed(me) && !is.null(me$login)
    record("GitHub token", ok, if (ok) paste("signed in as", me$login) else "no working token",
           "Run usethis::create_github_token(), then gitcreds::gitcreds_set() (step 5 of the instructions).")
  } else {
    record("GitHub token", FALSE, "the gh package is missing", "Run step 6 of the instructions again.")
  }

  # 5. Quarto
  if (requireNamespace("quarto", quietly = TRUE)) {
    path <- attempt(quarto::quarto_path())
    ok <- !failed(path) && !is.null(path) && nzchar(path)
    record("Quarto", ok, if (ok) paste("version", as.character(quarto::quarto_version())) else "not found",
           paste("Install Quarto from https://quarto.org/docs/get-started/.", restart_hint))
  } else {
    record("Quarto", FALSE, "the quarto package is missing", "Run step 6 of the instructions again.")
  }

  # 6. Ollama and the two models
  tags <- attempt(suppressWarnings(jsonlite::fromJSON("http://localhost:11434/api/tags")))
  if (failed(tags)) {
    record("Ollama", FALSE, "not running",
           paste("Install Ollama from https://ollama.com and open it (step 7 of the instructions).", restart_hint))
  } else {
    record("Ollama", TRUE, "running")
    pulled <- if (length(tags$models)) tags$models$name else character(0)
    absent <- models[!models %in% pulled & !paste0(models, ":latest") %in% pulled]
    record("Local models", length(absent) == 0,
           if (length(absent)) paste("missing:", paste(absent, collapse = ", ")) else paste(models, collapse = ", "),
           paste0("In a terminal, run: ", paste0("ollama pull ", absent, collapse = " ; ")))
    if (length(absent) == 0 && requireNamespace("ellmer", quietly = TRUE)) {
      answer <- attempt(ellmer::chat_ollama(model = models[1], echo = "none")$chat("Reply with the single word OK."))
      record("Local model from R", !failed(answer),
             if (failed(answer)) conditionMessage(answer) else trimws(as.character(answer)))
    }
  }

  # 7. Claude Code, with a real call to Claude when the participant is logged in
  claude <- Sys.which("claude")
  if (!nzchar(claude)) {
    record("Claude Code", FALSE, "not found", paste("Install Claude Code (step 8 of the instructions).", restart_hint))
  } else {
    version <- run(claude, "--version")
    record("Claude Code", !failed(version), if (failed(version)) conditionMessage(version) else version[1])
    answer <- run(claude, c("-p", shQuote("Reply with the single word OK.")), timeout = 120)
    text <- paste(if (failed(answer)) conditionMessage(answer) else answer, collapse = " ")
    ok <- !failed(answer) && grepl("OK", text, ignore.case = TRUE)
    logged_out <- !ok && grepl("log ?in|logged|/login|api key|auth", text, ignore.case = TRUE)
    if (ok) {
      record("Call to Claude", TRUE, "answered")
    } else if (logged_out) {
      record("Call to Claude", NA, "not logged in",
             "Expected if you have no Claude account: say so in the setup form. Otherwise, log in as in step 9 of the instructions.")
    } else {
      record("Call to Claude", FALSE, substr(text, 1, 200),
             "Log in as in step 9 of the instructions, then run this check again.")
    }
  }

  # 8. Positron, reported only
  in_positron <- nzchar(Sys.getenv("POSITRON"))
  cat(if (in_positron) "[ok]     " else "[note]   ", "Positron: ",
      if (in_positron) "this check runs in Positron" else "this check does not run in Positron; open Positron and run it there",
      "\n", sep = "")

  # Summary to paste into the setup form
  n_failed <- sum(vapply(results, function(r) identical(r$ok, FALSE), logical(1)))
  cat("\n", if (n_failed == 0) "Everything is ready." else paste(n_failed, "step(s) failed. Fix them, then run this check again; if you are stuck, paste the block below into the form anyway."), "\n", sep = "")
  cat("\nCopy everything between the two lines into the setup form:\n")
  cat(strrep("-", 60), "\n", sep = "")
  info <- Sys.info()
  cat("system: ", info[["sysname"]], " ", info[["release"]], " (", info[["machine"]], ")\n", sep = "")
  cat("R: ", R.version.string, "\n", sep = "")
  cat("Positron: ", if (in_positron) "yes" else "no", "\n", sep = "")
  for (r in results) cat(if (isTRUE(r$ok)) "ok     " else if (is.na(r$ok)) "note   " else "FAILED ", r$step, if (nzchar(r$detail)) paste0(": ", r$detail) else "", "\n", sep = "")
  cat(strrep("-", 60), "\n", sep = "")
  invisible(results)
})
