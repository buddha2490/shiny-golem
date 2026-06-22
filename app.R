# Launch the ShinyApp
# This file is used by deployment platforms (Posit Connect, shinyapps.io, etc.)
pkgload::load_all(
  export_all = FALSE,
  helpers = FALSE,
  attach_testthat = FALSE
)

options("golem.app.prod" = TRUE)

print(shinygolem::run_app())
