#' Available ADaM datasets from pharmaverseadam
#'
#' Returns a named character vector of dataset names suitable for selectInput.
#'
#' @noRd
get_adam_datasets <- function() {
  c(
    "Subject Level (ADSL)"          = "adsl",
    "Adverse Events (ADAE)"         = "adae",
    "Laboratory (ADLB)"             = "adlb",
    "Vital Signs (ADVS)"            = "advs",
    "Concomitant Meds (ADCM)"       = "adcm",
    "Exposure (ADEX)"               = "adex",
    "Medical History (ADMH)"        = "admh",
    "ECG (ADEG)"                    = "adeg"
  )
}

#' Load an ADaM dataset by name
#'
#' @param name Character. The dataset name (e.g. "adsl", "adae").
#'
#' @return A data.frame.
#' @noRd
load_adam_dataset <- function(name) {
  # pharmaverseadam exports datasets as lazy data
  data(list = name, package = "pharmaverseadam", envir = environment())
  get(name, envir = environment())
}

#' Execute R code safely against a dataset
#'
#' Evaluates user-generated R code in a controlled environment with the dataset
#' available as `data`. Returns a list with `result` (the value) and `error`
#' (NULL or an error message).
#'
#' @param code Character. R code to evaluate.
#' @param dataset A data.frame to make available as `data`.
#'
#' @return A list with `result` and `error`.
#' @noRd
safe_execute <- function(code, dataset) {
  # --- Build a sandboxed environment with common analysis packages -----------
  eval_env <- new.env(parent = baseenv())
  eval_env$data <- dataset

  # Attach commonly needed functions from loaded packages
  eval_env$library <- function(...) invisible(NULL)  # no-op to prevent side effects
  eval_env$filter <- dplyr::filter
  eval_env$select <- dplyr::select
  eval_env$mutate <- dplyr::mutate
  eval_env$group_by <- dplyr::group_by
  eval_env$ungroup <- dplyr::ungroup
  eval_env$summarise <- dplyr::summarise
  eval_env$summarize <- dplyr::summarize
  eval_env$arrange <- dplyr::arrange
  eval_env$count <- dplyr::count
  eval_env$n <- dplyr::n
  eval_env$n_distinct <- dplyr::n_distinct
  eval_env$distinct <- dplyr::distinct
  eval_env$pull <- dplyr::pull
  eval_env$rename <- dplyr::rename
  eval_env$slice <- dplyr::slice
  eval_env$slice_head <- dplyr::slice_head
  eval_env$slice_max <- dplyr::slice_max
  eval_env$slice_min <- dplyr::slice_min
  eval_env$left_join <- dplyr::left_join
  eval_env$inner_join <- dplyr::inner_join
  eval_env$bind_rows <- dplyr::bind_rows
  eval_env$case_when <- dplyr::case_when
  eval_env$if_else <- dplyr::if_else
  eval_env$across <- dplyr::across
  eval_env$where <- tidyselect::where
  eval_env$starts_with <- tidyselect::starts_with
  eval_env$ends_with <- tidyselect::ends_with
  eval_env$contains <- tidyselect::contains
  eval_env$everything <- tidyselect::everything


  # Pipe operator
  eval_env$`%>%` <- magrittr::`%>%`

  # Base stats helpers
  eval_env$mean <- base::mean
  eval_env$median <- stats::median
  eval_env$sd <- stats::sd
  eval_env$sum <- base::sum
  eval_env$min <- base::min
  eval_env$max <- base::max
  eval_env$table <- base::table
  eval_env$nrow <- base::nrow
  eval_env$ncol <- base::ncol
  eval_env$names <- base::names
  eval_env$head <- utils::head
  eval_env$tail <- utils::tail
  eval_env$str <- utils::str
  eval_env$summary <- base::summary
  eval_env$round <- base::round
  eval_env$paste <- base::paste
  eval_env$paste0 <- base::paste0
  eval_env$sprintf <- base::sprintf
  eval_env$grepl <- base::grepl
  eval_env$grep <- base::grep
  eval_env$sub <- base::sub
  eval_env$gsub <- base::gsub
  eval_env$as.data.frame <- base::as.data.frame
  eval_env$as.character <- base::as.character
  eval_env$as.numeric <- base::as.numeric
  eval_env$is.na <- base::is.na
  eval_env$c <- base::c
  eval_env$unique <- base::unique
  eval_env$length <- base::length
  eval_env$which <- base::which
  eval_env$ifelse <- base::ifelse
  eval_env$do.call <- base::do.call
  eval_env$lapply <- base::lapply
  eval_env$sapply <- base::sapply
  eval_env$tibble <- tibble::tibble
  eval_env$tribble <- tibble::tribble
  eval_env$as_tibble <- tibble::as_tibble

  tryCatch(
    {
      parsed <- parse(text = code)
      result <- eval(parsed, envir = eval_env)

      # If the result is a data.frame or tibble, return directly
      # If it's a table or other object, try to coerce
      if (is.data.frame(result)) {
        list(result = result, error = NULL)
      } else if (inherits(result, "table")) {
        list(result = as.data.frame(result), error = NULL)
      } else if (is.atomic(result) && length(result) == 1) {
        list(
          result = data.frame(Result = as.character(result)),
          error = NULL
        )
      } else if (is.atomic(result)) {
        list(result = data.frame(Value = result), error = NULL)
      } else {
        # Try to coerce to data.frame as last resort
        list(
          result = tryCatch(as.data.frame(result), error = function(e) {
            data.frame(Result = capture.output(print(result)))
          }),
          error = NULL
        )
      }
    },
    error = function(e) {
      list(result = NULL, error = conditionMessage(e))
    }
  )
}

#' Build the system prompt for the chat
#'
#' @param dataset_name Character. The name of the selected dataset.
#' @param dataset A data.frame. The actual dataset.
#'
#' @return Character. The system prompt.
#' @noRd
build_system_prompt <- function(dataset_name, dataset) {
  col_info <- paste(
    sprintf("  - %s (%s)", names(dataset), vapply(dataset, class_label, "")),
    collapse = "\n"
  )

  sample_info <- paste(
    capture.output(print(head(dataset, 3))),
    collapse = "\n"
  )

  sprintf(
    "You are a clinical data analyst assistant. The user has loaded the
pharmaverseadam::%s dataset (ADaM format, %d rows x %d columns).

The dataset is available as `data` in R.

Columns:
%s

First 3 rows:
%s

RULES:
1. When the user asks an analysis question, respond with R code that operates
   on `data` using dplyr verbs. The last expression in your code should evaluate
   to the result (a data.frame, tibble, or single value).
2. Wrap your R code in a ```r fenced code block.
3. Keep code simple and readable. Use dplyr pipes (%%>%%).
4. Do NOT use library() calls — packages are pre-loaded.
5. Do NOT modify or reassign `data` — treat it as read-only.
6. If the user asks a conversational question (not analysis), respond normally
   without code.
7. Explain your analysis approach briefly before or after the code block.",
    dataset_name,
    nrow(dataset),
    ncol(dataset),
    col_info,
    sample_info
  )
}

#' Get a short class label for a column
#'
#' @param x A vector.
#'
#' @return Character.
#' @noRd
class_label <- function(x) {
  cls <- class(x)
  if ("factor" %in% cls) return("factor")
  if ("Date" %in% cls) return("Date")
  if ("POSIXct" %in% cls) return("datetime")
  if ("numeric" %in% cls) return("numeric")
  if ("integer" %in% cls) return("integer")
  if ("character" %in% cls) return("character")
  if ("logical" %in% cls) return("logical")
  paste(cls, collapse = "/")
}
