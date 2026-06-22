# setup.R — Golem Project Scaffolding Reference
# =============================================================================
# This file documents how the shinygolem project was constructed.
# Run these commands interactively (line by line) in a fresh R session.
# Do NOT source this file as a script.
#
# Prerequisites:
#   - R >= 4.1.0
#   - RStudio or Positron IDE recommended
#   - An OpenAI API key set as OPENAI_API_KEY env var (for the chat feature)
# =============================================================================

# --- Step 1: Create the golem project ----------------------------------------
# Normally you would run:
#   golem::create_golem("shiny-golem")
#
# This generates the package skeleton: DESCRIPTION, NAMESPACE, R/, inst/, dev/.
# For this demo we built the structure manually to show every piece.

# --- Step 2: Fill in DESCRIPTION ---------------------------------------------
# The DESCRIPTION file declares all runtime dependencies. golem apps are R
# packages, so every package used in code must appear under Imports:.
# See: DESCRIPTION

# --- Step 3: Add modules -----------------------------------------------------
# golem::add_module() creates module files with the correct naming convention.
# We created three modules:
#
#   golem::add_module(name = "data_viewer", with_test = TRUE)
#     -> R/mod_data_viewer.R
#     -> Dataset selector + DT table showing the selected ADaM dataset
#
#   golem::add_module(name = "chat", with_test = TRUE)
#     -> R/mod_chat.R
#     -> shinychat + ellmer integration for LLM-powered data analysis
#
#   golem::add_module(name = "results", with_test = TRUE)
#     -> R/mod_results.R
#     -> Displays analysis results (data frames) from the chat

# --- Step 4: Add utility files -----------------------------------------------
# golem::add_utils("helpers")
#   -> R/utils_helpers.R
#   -> Shared helper functions (dataset loading, safe code execution)

# --- Step 5: Configure the app ------------------------------------------------
# The golem config lives in inst/golem-config.yml.
# Access values with get_golem_config("key").
# The active config is selected by the R_CONFIG_ACTIVE env var.

# --- Step 6: Add front-end assets --------------------------------------------
# golem::add_css_file("custom")
#   -> inst/app/www/custom.css
#   -> Custom styles for the chat and layout

# --- Step 7: Set up dev scripts -----------------------------------------------
# dev/01_start.R   — one-time project setup (fill DESCRIPTION, add license, etc.)
# dev/02_dev.R     — ongoing dev commands (add modules, run tests)
# dev/03_deploy.R  — deployment commands (Dockerfile, rsconnect)
# dev/run_dev.R    — quick launcher for development

# --- Step 8: Set up renv ------------------------------------------------------
# renv::init()
# renv::snapshot(type = "explicit")   # reads from DESCRIPTION
#
# The lockfile (renv.lock) pins every dependency version. Commit it alongside
# the code per project rules.

# --- Step 9: Run the app ------------------------------------------------------
# Option A: From the R console
#   golem::run_dev()
#
# Option B: Source the entry point
#   source("app.R")
#
# Option C: Install and run as a package
#   devtools::install()
#   shinygolem::run_app()

# --- Directory structure (result) ---------------------------------------------
#
# shiny-golem/
# ├── DESCRIPTION              # Package metadata + dependency declarations
# ├── NAMESPACE                # Exports and imports (roxygen2-generated)
# ├── app.R                    # Thin entry point for deployment
# ├── setup.R                  # THIS FILE — scaffolding documentation
# ├── .Rprofile                # renv activation
# ├── R/
# │   ├── app_config.R         # app_sys() + get_golem_config()
# │   ├── app_ui.R             # app_ui() + golem_add_external_resources()
# │   ├── app_server.R         # app_server() — wires all modules
# │   ├── run_app.R            # Exported run_app() entry point
# │   ├── mod_data_viewer.R    # Dataset selector + data table module
# │   ├── mod_chat.R           # Chat module (shinychat + ellmer)
# │   ├── mod_results.R        # Analysis results display module
# │   └── utils_helpers.R      # Shared helpers
# ├── inst/
# │   ├── golem-config.yml     # Environment-specific config
# │   └── app/www/
# │       └── custom.css       # Custom styles
# ├── dev/
# │   ├── 01_start.R           # One-time setup commands
# │   ├── 02_dev.R             # Ongoing development commands
# │   ├── 03_deploy.R          # Deployment commands
# │   └── run_dev.R            # Dev launcher
# ├── man/                     # roxygen2-generated docs
# └── tests/
#     └── testthat/            # Unit tests
