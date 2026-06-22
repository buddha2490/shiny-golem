#' Access files in the installed inst directory
#'
#' @param ... Character vectors giving the path components to a file within
#'   inst/.
#'
#' @noRd
app_sys <- function(...) {
  system.file(..., package = "shinygolem")
}

#' Read app config
#'
#' @param value Value to retrieve from the config file.
#' @param config R_CONFIG_ACTIVE value. Defaults to the environment variable.
#' @param use_parent Passed to [config::get()].
#'
#' @noRd
get_golem_config <- function(
    value,
    config = Sys.getenv("R_CONFIG_ACTIVE", "default"),
    use_parent = TRUE) {
  config::get(
    value = value,
    config = config,
    file = app_sys("golem-config.yml"),
    use_parent = use_parent
  )
}
