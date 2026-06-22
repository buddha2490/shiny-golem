#' data_viewer UI Function
#'
#' @description Displays a dataset selector and a DT table of the selected
#'   pharmaverseadam ADaM dataset.
#'
#' @param id Internal parameter for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_data_viewer_ui <- function(id) {
  ns <- NS(id)

  tagList(
    selectInput(
      ns("dataset"),
      label = "Select ADaM Dataset",
      choices = get_adam_datasets(),
      selected = "adsl"
    ),
    DT::DTOutput(ns("table"))
  )
}

#' data_viewer Server Functions
#'
#' @return A reactive returning the currently selected dataset (a data.frame).
#'
#' @noRd
mod_data_viewer_server <- function(id) {
  moduleServer(id, function(input, output, session) {

    # --- Load the selected dataset ---
    selected_data <- reactive({
      req(input$dataset)
      load_adam_dataset(input$dataset)
    })

    # --- Render the data table ---
    output$table <- DT::renderDT({
      DT::datatable(
        selected_data(),
        options = list(
          pageLength = 5,
          scrollX = TRUE,
          dom = "ftip"
        ),
        class = "compact stripe hover",
        rownames = FALSE
      )
    })

    # --- Return the selected dataset + name for other modules to consume ---
    list(
      data = selected_data,
      name = reactive(input$dataset)
    )
  })
}
