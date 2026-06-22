# --- mod_results tests -------------------------------------------------------

test_that("mod_results_ui returns a valid tag list", {
  ui <- mod_results_ui("test")
  expect_s3_class(ui, "shiny.tag.list")
})

test_that("mod_results_server returns control functions", {
  testServer(mod_results_server, {
    result <- session$getReturned()
    expect_type(result, "list")
    expect_true("set_result" %in% names(result))
    expect_true("clear" %in% names(result))
    expect_type(result$set_result, "closure")
    expect_type(result$clear, "closure")
  })
})
