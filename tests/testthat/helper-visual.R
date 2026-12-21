base_theme <- function() {
  ggplot2::theme_minimal(base_size = 12, base_family = "Liberation Sans") +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.caption = ggplot2::element_text(size = 9)
    )
}
system_theme <- function() {
  ggplot2::theme_minimal(base_size = 12, base_family = "Arial") +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.caption = ggplot2::element_text(size = 9)
    )
}

visual_renderers <- list(
  ragg = list(
    render = function(p, width, height, res) {
      gdtools::font_set_liberation()
      path <- tempfile(fileext = ".png")
      ragg::agg_png(
        path,
        width = width,
        height = height,
        units = "in",
        res = res
      )
      on.exit(dev.off())
      print(p)
      path
    },
    skip = function() {
      testthat::skip_if_not_installed("ragg")
    },
    tolerance = 0.001
  )
)

# pixel box (columns, then rows) of the pure red ink of a plot, drawn by ragg
red_ink_box <- function(p, width = 500, height = 400) {
  cap <- ragg::agg_capture(width = width, height = height, units = "px")
  print(p)
  img <- cap(native = FALSE)
  grDevices::dev.off()
  rgb <- grDevices::col2rgb(img)
  red <- matrix(
    rgb["red", ] > 150 & rgb["green", ] < 110 & rgb["blue", ] < 110,
    nrow = nrow(img)
  )
  c(range(which(colSums(red) > 0)), range(which(rowSums(red) > 0)))
}
