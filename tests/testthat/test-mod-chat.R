# --- mod_chat tests ----------------------------------------------------------

test_that("mod_chat_ui returns a valid tag list", {
  ui <- mod_chat_ui("test")
  expect_s3_class(ui, "shiny.tag.list")
})

test_that("extract_r_code handles multiple code blocks", {
  text <- "First:\n```r\ndata %>% head()\n```\nSecond:\n```r\nnrow(data)\n```"
  blocks <- extract_r_code(text)
  expect_length(blocks, 2)
})

test_that("extract_r_code handles uppercase R fence", {
  text <- "```R\ndata %>% summary()\n```"
  blocks <- extract_r_code(text)
  expect_length(blocks, 1)
})
