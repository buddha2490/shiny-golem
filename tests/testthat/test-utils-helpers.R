# --- Test factory -----------------------------------------------------------
make_test_data <- function() {
  data.frame(
    USUBJID = c("STUDY-001", "STUDY-002", "STUDY-003"),
    AGE     = c(55, 63, 48),
    SEX     = c("M", "F", "M"),
    ARM     = c("Placebo", "Treatment", "Treatment"),
    stringsAsFactors = FALSE
  )
}

# --- get_adam_datasets -------------------------------------------------------

test_that("get_adam_datasets returns a named character vector", {
  ds <- get_adam_datasets()
  expect_type(ds, "character")
  expect_true(length(ds) > 0)
  expect_true(all(nzchar(names(ds))))
  expect_true("adsl" %in% ds)
})

# --- load_adam_dataset -------------------------------------------------------

test_that("load_adam_dataset returns a data.frame for adsl", {
  df <- load_adam_dataset("adsl")
  expect_s3_class(df, "data.frame")
  expect_true(nrow(df) > 0)
  expect_true("USUBJID" %in% names(df))
})

# --- safe_execute ------------------------------------------------------------

test_that("safe_execute returns result for valid dplyr code", {
  df <- make_test_data()
  result <- safe_execute("data %>% filter(SEX == 'M')", df)
  expect_null(result$error)
  expect_s3_class(result$result, "data.frame")
  expect_equal(nrow(result$result), 2)
})

test_that("safe_execute returns error for bad code", {
  df <- make_test_data()
  result <- safe_execute("nonexistent_function(data)", df)
  expect_true(!is.null(result$error))
  expect_null(result$result)
})

test_that("safe_execute coerces scalar result to data.frame", {
  df <- make_test_data()
  result <- safe_execute("nrow(data)", df)
  expect_null(result$error)
  expect_s3_class(result$result, "data.frame")
})

test_that("safe_execute handles summarise correctly", {
  df <- make_test_data()
  result <- safe_execute(
    "data %>% group_by(ARM) %>% summarise(n = n())",
    df
  )
  expect_null(result$error)
  expect_s3_class(result$result, "data.frame")
  expect_equal(nrow(result$result), 2)
})

# --- extract_r_code ----------------------------------------------------------

test_that("extract_r_code extracts fenced R code blocks", {
  text <- "Here is some analysis:\n```r\ndata %>% filter(AGE > 50)\n```\nDone."
  blocks <- extract_r_code(text)
  expect_length(blocks, 1)
  expect_match(blocks[1], "filter")
})

test_that("extract_r_code returns empty for no code blocks", {
  blocks <- extract_r_code("No code here, just text.")
  expect_length(blocks, 0)
})

# --- build_system_prompt -----------------------------------------------------

test_that("build_system_prompt includes dataset name and dimensions", {
  df <- make_test_data()
  prompt <- build_system_prompt("adsl", df)
  expect_match(prompt, "adsl")
  expect_match(prompt, "3 rows")
  expect_match(prompt, "4 columns")
})

# --- class_label -------------------------------------------------------------

test_that("class_label returns expected types", {
  expect_equal(class_label(1.5), "numeric")
  expect_equal(class_label(1L), "integer")
  expect_equal(class_label("a"), "character")
  expect_equal(class_label(TRUE), "logical")
  expect_equal(class_label(factor("a")), "factor")
  expect_equal(class_label(Sys.Date()), "Date")
})
