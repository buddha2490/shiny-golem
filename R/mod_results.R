#' results UI Function
#'
#' @description Displays the most recent analysis result as a DT table.
#'
#' @param id Internal parameter for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_results_ui <- function(id) {
  ns <- NS(id)

  tagList(
    uiOutput(ns("results_header")),
    DT::DTOutput(ns("results_table"))
  )
}

#' results Server Functions
#'
#' @param id Internal parameter for {shiny}.
#'
#' @return A list with `set_result(df)` to push new results and `clear()` to
#'   reset.
#'
#' @noRd
mod_results_server <- function(id) {
  moduleServer(id, function(input, output, session) {

    result_data <- reactiveVal(NULL)

    output$results_header <- renderUI({
      req(result_data())
      tags$div(
        class = "d-flex justify-content-between align-items-center mb-2",
        tags$h6(
          class = "mb-0",
          sprintf("Analysis Result (%d rows)", nrow(result_data()))
        )
      )
    })

    output$results_table <- DT::renderDT({
      req(result_data())
      DT::datatable(
        result_data(),
        options = list(
          pageLength = 10,
          scrollX = TRUE,
          dom = "ftip"
        ),
        class = "compact stripe hover",
        rownames = FALSE
      )
    })

    # --- Return control functions for the parent to call ---
    list(
      set_result = function(df) result_data(df),
      clear      = function() result_data(NULL)
    )
  })
}
