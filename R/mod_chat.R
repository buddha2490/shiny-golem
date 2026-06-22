#' chat UI Function
#'
#' @description Provides a shinychat interface for asking analysis questions
#'   about the selected ADaM dataset.
#'
#' @param id Internal parameter for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_chat_ui <- function(id) {
  ns <- NS(id)

  tagList(
    shinychat::chat_ui(
      ns("chat"),
      placeholder = "Ask a question about the data (e.g., 'How many subjects per treatment arm?')",
      fill = FALSE,
      height = "350px"
    )
  )
}

#' chat Server Functions
#'
#' @param id Internal parameter for {shiny}.
#' @param data_info A list with `data` (reactive data.frame) and `name`
#'   (reactive dataset name), as returned by mod_data_viewer_server.
#' @param on_result A callback function(df) invoked when analysis produces a
#'   data.frame result.
#'
#' @noRd
mod_chat_server <- function(id, data_info, on_result) {
  moduleServer(id, function(input, output, session) {

    # --- Track the chat client, rebuilt when dataset changes ---
    chat_client <- reactiveVal(NULL)

    observeEvent(data_info$name(), {
      req(data_info$data())

      prompt <- build_system_prompt(data_info$name(), data_info$data())

      client <- tryCatch(
        ellmer::chat_anthropic(
          system_prompt = prompt,
          model = "claude-sonnet-4-5-20250929"
        ),
        error = function(e) {
          showNotification(
            paste("Could not create chat client:", conditionMessage(e)),
            type = "error",
            duration = 10
          )
          NULL
        }
      )

      chat_client(client)
    })

    # --- Handle user messages ---
    observeEvent(input$chat_user_input, {
      req(chat_client())

      user_msg <- input$chat_user_input

      # Stream the LLM response into the chat UI; chat_append returns a
      # promise that resolves when the stream completes.
      stream <- chat_client()$stream_async(user_msg)
      response_promise <- shinychat::chat_append("chat", stream,
                                                  session = session)

      # Once the stream finishes, extract and execute any R code blocks
      promises::then(response_promise, onFulfilled = function(value) {
        turns <- chat_client()$get_turns()
        if (length(turns) == 0) return()

        last_turn <- turns[[length(turns)]]
        if (last_turn@role != "assistant") return()

        code_blocks <- extract_r_code(last_turn@text)
        if (length(code_blocks) == 0) return()

        result <- safe_execute(
          paste(code_blocks, collapse = "\n"),
          data_info$data()
        )

        if (!is.null(result$error)) {
          shinychat::chat_append(
            "chat",
            paste("**Execution error:**", result$error),
            role = "assistant",
            session = session
          )
        } else if (!is.null(result$result)) {
          on_result(result$result)
        }
      })
    })
  })
}

#' Extract R code blocks from markdown text
#'
#' @param text Character. Markdown text potentially containing fenced R code
#'   blocks.
#'
#' @return Character vector of code strings.
#' @noRd
extract_r_code <- function(text) {
  # Match ```r or ```R code blocks
  pattern <- "(?s)```[rR]\\s*\\n(.*?)\\n?```"
  matches <- regmatches(text, gregexpr(pattern, text, perl = TRUE))[[1]]

  if (length(matches) == 0) return(character(0))

  # Strip the fences
  vapply(matches, function(m) {
    trimws(sub("(?s)```[rR]\\s*\\n", "", sub("\\n?```$", "", m), perl = TRUE))
  }, "", USE.NAMES = FALSE)
}
