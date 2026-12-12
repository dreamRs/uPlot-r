# Fake Shiny session recording custom messages sent by proxy functions
fake_session <- function(ns = shiny::NS(NULL)) {
  env <- new.env()
  env$messages <- list()
  env$ns <- ns
  env$sendCustomMessage <- function(type, message) {
    env$messages[[length(env$messages) + 1]] <- list(type = type, message = message)
  }
  env
}

last_message <- function(session) {
  session$messages[[length(session$messages)]]
}
