# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

**shinygolem** — a golem-based R Shiny app (R package) that provides an LLM-powered chat interface for analyzing pharmaverseadam ADaM clinical datasets. Users select a dataset, view it in a DT table, ask analysis questions in natural language via shinychat/ellmer, and see results rendered below.

Requires an `ANTHROPIC_API_KEY` env var for the chat feature (uses `ellmer::chat_anthropic` with Claude Sonnet).

## Common Commands

```bash
# Run the app (development mode)
Rscript -e 'golem::run_dev()'
# Or: Rscript -e 'source("dev/run_dev.R")'

# Run all tests
Rscript -e 'devtools::test()'

# Run a single test file
Rscript -e 'devtools::load_all(); testthat::test_file("tests/testthat/test-utils-helpers.R")'

# Rebuild roxygen docs + NAMESPACE
Rscript -e 'devtools::document()'

# Full package check
Rscript -e 'devtools::check()'

# Lint
Rscript -e 'lintr::lint_dir("R/")'

# renv — after any package change
Rscript -e 'renv::snapshot(type = "explicit")'
Rscript -e 'renv::status()'
```

## Architecture

This is a **golem app** (an R package). It does NOT use the three-file `global.R`/`ui.R`/`server.R` layout — it uses golem's package structure with `app_ui()`, `app_server()`, and `run_app()`.

### Entry points
- `app.R` — thin deployment shim (`pkgload::load_all()` + `run_app()`)
- `dev/run_dev.R` — dev launcher (`golem::run_dev()`)
- `R/run_app.R` — exported `run_app()`, wraps `shinyApp()` in `golem::with_golem_options()`

### Module data flow
```
app_server.R orchestrates three modules:

  mod_data_viewer  ──→  returns list(data=reactive(df), name=reactive("adsl"))
         │
         ▼
  mod_chat         ──→  receives data_info + on_result callback
         │                 uses ellmer::chat_anthropic for LLM streaming
         │                 extracts R code from response, runs via safe_execute()
         │
         ▼ (on_result callback)
  mod_results      ──→  returns list(set_result=fn, clear=fn)
                          displays analysis output as DT table
```

### Key files
- `R/utils_helpers.R` — `get_adam_datasets()`, `load_adam_dataset()`, `safe_execute()`, `build_system_prompt()`, `extract_r_code()`. The `safe_execute()` function runs LLM-generated R code in a sandboxed environment with whitelisted dplyr/base functions.
- `R/app_config.R` — `app_sys()` for inst/ paths, `get_golem_config()` for config values
- `inst/golem-config.yml` — environment config (default/production/dev)

### Dependencies declared in DESCRIPTION (not library() calls)
Since this is a golem/package app, use `renv::snapshot(type = "explicit")` which reads from `DESCRIPTION` Imports. Add new deps to `DESCRIPTION` Imports first, then snapshot.

### Testing
- Unit tests + `testServer()` tests in `tests/testthat/`
- Test runner: `devtools::test()` (package-based, not `testthat::test_dir()`)
- Test data uses factory functions (e.g., `make_test_data()`), not top-level objects

## Acceptance Gate

A change is "done" when:
1. `devtools::test()` passes with no failures
2. `devtools::check()` has no errors (warnings acceptable during dev)
3. The app launches with `golem::run_dev()` and all three sections work: dataset selector loads data, chat accepts input, results display renders

## Project Rules

Detailed rules live in `.claude/rules/` — these are auto-loaded. Key points:
- **Git:** branch off `main`, Conventional Commits, atomic commits (code + tests + renv.lock together)
- **renv:** `renv::snapshot(type = "explicit")` after any package change; lockfile committed with code
- **Style:** tidyverse style, `%>%` pipe, `snake_case`, 2-space indent, `library()` not `require()`
- **Namespace conflicts:** see `.claude/rules/namespace-conflicts.md` for the resolution table
- **Error handling:** `with_error_handling()` for risky ops, catalog codes `ERR-<DOMAIN>-<NNN>`, never log PHI
- **Logging:** log4r via `init_logger()`/`log_event()`, threshold from `LOG_LEVEL` env var
