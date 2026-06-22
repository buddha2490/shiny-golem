#' The application User-Interface
#'
#' @param request Internal parameter for `{shiny}`.
#'
#' @import shiny
#' @importFrom htmltools tagList tags
#' @importFrom golem activate_js favicon bundle_resources
#' @noRd
app_ui <- function(request) {
  tagList(
    golem_add_external_resources(),
    bslib::page_fluid(
      theme = bslib::bs_theme(
        version = 5,
        bootswatch = "flatly",
        primary = "#2c3e50",
        "font-size-base" = "0.9rem"
      ),

      # --- Header ---
      tags$div(
        class = "d-flex justify-content-between align-items-center py-3 mb-3 border-bottom",
        tags$div(
          tags$h4("ADaM Data Analyst", class = "mb-0"),
          tags$small(
            class = "text-muted",
            "A golem demo app — LLM-powered clinical data analysis"
          )
        ),
        actionButton(
          "reset_app",
          "Clear / Reset",
          icon = icon("rotate-left"),
          class = "btn-outline-secondary btn-sm"
        )
      ),

      # --- Data Viewer (top section) ---
      bslib::card(
        bslib::card_header("Dataset"),
        bslib::card_body(
          mod_data_viewer_ui("data_viewer_1")
        )
      ),

      # --- Chat (middle section) ---
      bslib::card(
        class = "mt-3",
        bslib::card_header("Chat with your data"),
        bslib::card_body(
          mod_chat_ui("chat_1")
        )
      ),

      # --- Results (bottom section) ---
      bslib::card(
        class = "mt-3",
        id = "results_card",
        bslib::card_header("Results"),
        bslib::card_body(
          mod_results_ui("results_1")
        )
      )
    )
  )
}

#' Add external resources to the application
#'
#' This function is internally used to allow you to add external resources
#' inside the Shiny application.
#'
#' @import shiny
#' @importFrom golem add_resource_path bundle_resources favicon
#' @noRd
golem_add_external_resources <- function() {
  add_resource_path("www", app_sys("app/www"))

  tags$head(
    favicon(),
    bundle_resources(
      path = app_sys("app/www"),
      app_title = "ADaM Data Analyst"
    )
  )
}
