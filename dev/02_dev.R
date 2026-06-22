# Building a Golem App — Step 2: Development
# =============================================================================
# Run these commands interactively as you develop.

# --- Add modules -------------------------------------------------------------
golem::add_module(name = "data_viewer", with_test = TRUE)
golem::add_module(name = "chat", with_test = TRUE)
golem::add_module(name = "results", with_test = TRUE)

# --- Add helpers -------------------------------------------------------------
golem::add_utils("helpers", with_test = TRUE)

# --- Add CSS -----------------------------------------------------------------
golem::add_css_file("custom")

# --- Update dependencies in DESCRIPTION -------------------------------------
attachment::att_amend_desc()

# --- Run tests ---------------------------------------------------------------
devtools::test()

# --- Build documentation -----------------------------------------------------
devtools::document()

# --- Check package -----------------------------------------------------------
devtools::check()
