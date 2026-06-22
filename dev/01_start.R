# Building a Golem App — Step 1: Start
# =============================================================================
# Run these commands interactively, one at a time.

# --- Fill in the DESCRIPTION -------------------------------------------------
golem::fill_desc(
  pkg_name       = "shinygolem",
  pkg_title      = "ADaM Data Analyst - A Golem Demo App",
  pkg_description = "LLM-powered chat interface for analyzing ADaM datasets.",
  authors        = person("Brian", "Carter", role = c("aut", "cre"),
                          email = "bcarter6@me.com"),
  repo_url       = NULL,
  pkg_version    = "0.0.0.9000"
)

# --- Set common golem options ------------------------------------------------
golem::set_golem_options()

# --- Add license -------------------------------------------------------------
usethis::use_mit_license("Brian Carter")

# --- Init testing ------------------------------------------------------------
usethis::use_testthat()
golem::use_recommended_tests()

# --- Init renv ---------------------------------------------------------------
# renv::init()
# renv::snapshot(type = "explicit")
