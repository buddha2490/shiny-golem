#' The application server-side
#'
#' @param input,output,session Internal parameters for {shiny}.
#'
#' @import shiny
#' @noRd
app_server <- function(input, output, session) {

  # --- Module: Data Viewer ---
  # Returns list(data = reactive(df), name = reactive("adsl"))
  data_info <- mod_data_viewer_server("data_viewer_1")

  # --- Module: Results ---
  # Returns list(set_result = function(df), clear = function())
  results_ctrl <- mod_results_server("results_1")

  # --- Module: Chat ---
  # on_result callback pushes analysis output to the results module

  mod_chat_server("chat_1", data_info, on_result = results_ctrl$set_result)

  # --- Reset button ---
  observeEvent(input$reset_app, {
    # Clear the results table
    results_ctrl$clear()

    # Clear the chat UI (use namespaced id from the module)
    shinychat::chat_clear("chat_1-chat", session = session)
  })
}
