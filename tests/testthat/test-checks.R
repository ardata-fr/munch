# The arguments of the exported functions are checked, and the message names
# the argument, what was expected and what was received.

test_that("md_grob() checks its arguments", {
  expect_error(md_grob(c("a", "b")), "Expected a single string of markdown")
  expect_error(md_grob("a", width = "x"), "Expected a positive number of inches")
  expect_error(md_grob("a", width = -1), "but got -1")
  expect_error(md_grob("a", hjust = "left"), "Incorrect input for `hjust`")
  expect_error(md_grob("a", vjust = NA), "Incorrect input for `vjust`")
  expect_error(md_grob("a", x = "a"), "Incorrect input for `x`")
  expect_error(md_grob("a", line_spacing = -1), "Incorrect input for `line_spacing`")
  expect_error(md_grob("a", text_props = list()), "made by `default_text_props\\(\\)`")
  expect_s3_class(md_grob("a", x = grid::unit(1, "cm")), "mdGrob")
  expect_s3_class(md_grob(NA), "mdGrob")
})

test_that("chunks_grob() checks its arguments", {
  expect_error(chunks_grob("x"), "use `md_grob\\(\\)`")
  expect_error(
    chunks_grob(flextable::as_paragraph("a"), img_baseline_ratio = 3),
    "Expected a number between 0 and 1, but got 3"
  )
  expect_s3_class(chunks_grob(flextable::as_chunk("a")), "mdGrob")
})

test_that("default_text_props() checks its arguments", {
  expect_error(default_text_props(font_size = "x"), "positive number of points")
  expect_error(default_text_props(font_size = 0), "Incorrect input for `font_size`")
  expect_error(default_text_props(font_color = "zz"), "colour name or a hexadecimal colour")
  expect_error(default_text_props(font_family = 3), "Expected a single string")
  expect_error(default_text_props(code_font_family = c("a", "b")), "Expected a single string")
  expect_error(default_text_props(img_baseline_ratio = 2), "between 0 and 1")
  expect_s3_class(default_text_props(font_color = "#1F4E79"), "text_props")
})

test_that("geom_text_md() and geom_label_md() check width", {
  expect_error(geom_text_md(width = -1), "Incorrect input for `width`")
  expect_s3_class(geom_text_md(width = "auto"), "LayerInstance")
  expect_error(geom_label_md(width = "auto"), "not available in `geom_label_md\\(\\)`")
  expect_error(geom_label_md(width = "x"), "Incorrect input for `width`")
  expect_s3_class(geom_label_md(width = 2), "LayerInstance")
})

test_that("a long string received is shown as such", {
  expect_error(md_grob("a", hjust = "{left}"), "got \"\\{left\\}\"")
})
