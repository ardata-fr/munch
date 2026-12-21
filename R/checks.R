# Checks of the arguments of the exported functions. Each message names the
# argument, says what was expected and what was received, as officer does.
# `call` is the frame of the exported function, so that the error is
# reported as raised by it.

# A value as a message shows it: a single number, string or logical is
# shown as such, anything else by its type.
received <- function(x) {
  if ((is.numeric(x) || is.logical(x)) && length(x) == 1L) {
    return(format(x))
  }
  if (is.character(x) && length(x) == 1L) {
    return(encodeString(x, quote = "\""))
  }
  cli::format_inline("{.obj_type_friendly {x}}")
}

abort_input <- function(arg, expected, x, hint = NULL, call) {
  got <- received(x)
  expected <- cli::format_inline(expected)
  cli::cli_abort(
    c(
      "Incorrect input for {.arg {arg}}.",
      "x" = "Expected {expected}, but got {got}.",
      hint
    ),
    call = call
  )
}

is_number <- function(x) {
  is.numeric(x) && length(x) == 1L && !is.na(x)
}

# A single number in [min, max], or above 0 when `positive` is TRUE; NULL is
# accepted when `null` is TRUE.
check_number <- function(x, arg, min = -Inf, max = Inf, positive = FALSE,
                         null = FALSE,
                         expected = NULL, hint = NULL,
                         call = parent.frame()) {
  if (null && is.null(x)) {
    return(invisible(NULL))
  }
  if (!is_number(x) || x < min || x > max || (positive && x <= 0)) {
    if (is.null(expected)) {
      expected <- if (is.finite(min) && is.finite(max)) {
        sprintf("a number between %s and %s", format(min), format(max))
      } else if (positive) {
        "a positive number"
      } else {
        "a number"
      }
    }
    abort_input(arg, expected, x, hint = hint, call = call)
  }
  invisible(NULL)
}

# A maximum width in inches: a positive number, or NULL or NA for none.
check_wrap_width <- function(x, arg = "width", na = TRUE, auto = FALSE,
                             call = parent.frame()) {
  if (is.null(x) || (na && length(x) == 1L && is.atomic(x) && is.na(x))) {
    return(invisible(NULL))
  }
  if (auto && identical(x, "auto")) {
    return(invisible(NULL))
  }
  if (!is_number(x) || x <= 0) {
    expected <- if (auto) {
      "a positive number of inches, {.val auto} or {.code NA}"
    } else {
      "a positive number of inches, or {.code NULL} for no wrapping"
    }
    abort_input(arg, expected, x, call = call)
  }
  invisible(NULL)
}

# A colour that grid can draw.
check_colour <- function(x, arg, call = parent.frame()) {
  if (is.null(x)) {
    return(invisible(NULL))
  }
  ok <- is.character(x) && length(x) == 1L && !is.na(x) &&
    !inherits(try(grDevices::col2rgb(x), silent = TRUE), "try-error")
  if (!ok) {
    abort_input(
      arg,
      "a colour name or a hexadecimal colour",
      x,
      hint = c("i" = "For example {.val darkblue} or {.val #1F4E79}."),
      call = call
    )
  }
  invisible(NULL)
}

# A position: a number (npc) or a grid unit.
check_position <- function(x, arg, call = parent.frame()) {
  if (!(is_number(x) || (grid::is.unit(x) && length(x) == 1L))) {
    abort_input(arg, "a number (in npc units) or a {.fn grid::unit}", x, call = call)
  }
  invisible(NULL)
}

# A justification: a number, 0 for left or bottom and 1 for right or top.
check_just <- function(x, arg, call = parent.frame()) {
  check_number(
    x, arg,
    hint = c("i" = "0 for left or bottom, 0.5 for centre, 1 for right or top."),
    call = call
  )
}

# A single string, such as a font family; NULL is accepted.
check_string <- function(x, arg, call = parent.frame()) {
  if (is.null(x)) {
    return(invisible(NULL))
  }
  if (!is.character(x) || length(x) != 1L || is.na(x)) {
    abort_input(arg, "a single string", x, call = call)
  }
  invisible(NULL)
}
