# Building a Golem App — Step 3: Deploy
# =============================================================================
# Run these commands interactively to prepare for deployment.

# --- Posit Connect / shinyapps.io -------------------------------------------
golem::add_positconnect_file()
# golem::add_shinyappsio_file()

# --- Docker ------------------------------------------------------------------
# golem::add_dockerfile()
# golem::add_dockerfile_with_renv(output_dir = "deploy")

# --- Final checks before deploy ---------------------------------------------
devtools::check()
renv::status()
