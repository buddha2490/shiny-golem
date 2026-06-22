# --- mod_data_viewer tests ---------------------------------------------------

test_that("mod_data_viewer_ui returns a valid tag list", {
  ui <- mod_data_viewer_ui("test")
  expect_s3_class(ui, "shiny.tag.list")
})

test_that("mod_data_viewer_server returns selected dataset", {
  testServer(mod_data_viewer_server, {
    session$setInputs(dataset = "adsl")
    result <- session$getReturned()
    expect_type(result, "list")
    expect_true("data" %in% names(result))
    expect_true("name" %in% names(result))

    df <- result$data()
    expect_s3_class(df, "data.frame")
    expect_true(nrow(df) > 0)
    expect_equal(result$name(), "adsl")
  })
})

test_that("mod_data_viewer_server switches datasets", {
  testServer(mod_data_viewer_server, {
    session$setInputs(dataset = "adae")
    result <- session$getReturned()
    df <- result$data()
    expect_s3_class(df, "data.frame")
    expect_true("AETERM" %in% names(df) || "AEDECOD" %in% names(df))
  })
})
