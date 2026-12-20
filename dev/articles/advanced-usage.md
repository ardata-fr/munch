# Advanced usage

``` r

library(munch)
library(grid)
library(flextable)
library(gdtools)

fset <- font_set_liberation()
set_flextable_defaults(font.family = "Liberation Sans")
# text properties with a monospace font for inline code
lib_props <- default_text_props(code_font_family = "Liberation Mono")
img_path <- file.path(R.home("doc"), "html", "logo.jpg")
```

This vignette covers the use of ‘munch’ outside the theme of a plot:
drawing grobs with ‘grid’, setting the text properties, placing images,
and writing markdown in ‘flextable’ tables.

## Creating grobs with md_grob()

[`md_grob()`](https://ardata-fr.github.io/munch/dev/reference/md_grob.md)
converts markdown text to a grid graphical object (grob). The markdown
syntax is the one described in
[`vignette("using-ggplot2")`](https://ardata-fr.github.io/munch/dev/articles/using-ggplot2.md).

### Basic usage

``` r

gr <- md_grob("This is **bold** and *italic* text.")

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/basic-mdgrob-1.png)

### Positioning and justification

Control the position with `x`, `y`, `hjust` and `vjust`:

``` r

grid.newpage()

gr1 <- md_grob("**Top left**", x = 0, y = 1, hjust = 0, vjust = 1)
gr2 <- md_grob("*Center*", x = 0.5, y = 0.5, hjust = 0.5, vjust = 0.5)
gr3 <- md_grob("`Bottom right`", x = 1, y = 0, hjust = 1, vjust = 0,
  text_props = lib_props)

grid.draw(gr1)
grid.draw(gr2)
grid.draw(gr3)
```

![](advanced-usage_files/figure-html/positioning-1.png)

### Automatic text wrapping

With `width`, in inches, the text wraps to this width:

``` r

long_text <- "This is a **long text** that will be automatically
wrapped across multiple lines using the `width` parameter."

gr <- md_grob(long_text, x = 0.1, hjust = 0, width = 3,
  text_props = lib_props)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/wrapping-1.png)

## Creating grobs with chunks_grob()

[`chunks_grob()`](https://ardata-fr.github.io/munch/dev/reference/chunks_grob.md)
converts a paragraph of ‘flextable’, built with
[`as_paragraph()`](https://davidgohel.github.io/flextable/reference/as_paragraph.html),
to a grob. Use it for what markdown cannot express, such as coloured or
highlighted text, or for a paragraph built by code.

``` r

chunks <- as_paragraph(
  as_chunk("E = mc"),
  as_sup("2")
)

gr <- chunks_grob(chunks)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/chunks-basic-1.png)

### Complex formatting

``` r

chunks <- as_paragraph(
  as_chunk("The speed of light is "),
  as_b("c"),
  as_chunk(" = 3\u00D710"),
  as_sup("8"),
  as_chunk(" m/s")
)

gr <- chunks_grob(chunks)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/chunks-complex-1.png)

### Colored and highlighted text

``` r

chunks <- as_paragraph(
  as_chunk("Normal "),
  colorize(as_chunk("Red "), color = "red"),
  as_highlight(as_chunk("Yellow bg"), color = "yellow")
)

gr <- chunks_grob(chunks)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/chunks-colors-1.png)

## Configuring text properties

[`default_text_props()`](https://ardata-fr.github.io/munch/dev/reference/default_text_props.md)
sets the font size, family and colour of the text:

``` r

props <- default_text_props(
  font_size = 14,
  font_family = fset$serif,
  font_color = "darkblue",
  code_font_family = "Liberation Mono"
)

gr <- md_grob("Custom **styled** text with `code`", text_props = props)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/text-props-1.png)

### Available parameters

| Parameter | Description | Default |
|----|----|----|
| `font_size` | Font size in points | from [`get_flextable_defaults()`](https://davidgohel.github.io/flextable/reference/get_flextable_defaults.html) |
| `font_family` | Font family | from [`get_flextable_defaults()`](https://davidgohel.github.io/flextable/reference/get_flextable_defaults.html) |
| `font_color` | Text colour | from [`get_flextable_defaults()`](https://davidgohel.github.io/flextable/reference/get_flextable_defaults.html) |
| `code_font_family` | Font for inline code | “mono” |
| `line_spacing` | Line spacing, a multiple of the single line spacing of the font | from [`get_flextable_defaults()`](https://davidgohel.github.io/flextable/reference/get_flextable_defaults.html) |
| `img_baseline_ratio` | Vertical alignment of images (see below) | 0.15 |
| `bold`, `italic` | Default face of the text | `FALSE` |

### Integration with flextable theming

The properties that are not given are taken from the defaults of
‘flextable’, so they can be set once for the whole session:

``` r

old <- set_flextable_defaults(
  font.size = 14,
  font.color = "darkblue"
)

gr <- md_grob("Text using **flextable** defaults")

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/flextable-defaults-1.png)

``` r


# Restore the previous defaults
do.call(set_flextable_defaults, old)
```

## Embedding images

### In markdown

The markdown syntax `![](path)` places an image whose height is twice
the font size:

``` r

text_with_img <- sprintf("The R logo: ![](%s) in text.", img_path)

gr <- md_grob(text_with_img)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/images-md-1.png)

### With flextable chunks

[`as_image()`](https://davidgohel.github.io/flextable/reference/as_image.html)
places an image of a given size, in inches:

``` r

chunks <- as_paragraph(
  as_chunk("The R logo "),
  as_image(src = img_path, width = 0.3, height = 0.3),
  as_chunk(" is iconic.")
)

gr <- chunks_grob(chunks)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/images-chunks-1.png)

### Image baseline alignment

`img_baseline_ratio` is the part of the height of an image placed below
the baseline of the text:

- `0`: the image sits on the baseline;
- `0.15` (default): the image goes below the baseline about as far as
  letters such as “p” or “g”;
- `0.35`: the image is roughly centred on the text;
- `0.5`: the image is centred on the baseline.

``` r

props <- default_text_props(img_baseline_ratio = 0.35)

gr <- md_grob(
  sprintf("Text ![](%s) centered", img_path),
  text_props = props
)

grid.newpage()
grid.draw(gr)
```

![](advanced-usage_files/figure-html/image-baseline-1.png)

## Using grobs in ggplot2

[`annotation_custom()`](https://ggplot2.tidyverse.org/reference/annotation_custom.html)
places a grob in a ‘ggplot2’ plot, between given coordinates. For labels
placed at data coordinates,
[`geom_text_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_text_md.md)
and
[`geom_label_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_label_md.md)
are simpler.

``` r

library(ggplot2)

stats_grob <- md_grob(
  "**R\u00B2 = 0.87**\n\n*p < 0.001*",
  hjust = 0,
  vjust = 1
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE) +
  annotation_custom(
    grob = stats_grob,
    xmin = 25, xmax = 35,
    ymin = 4.5, ymax = 5.5
  )
```

![](advanced-usage_files/figure-html/annotation-custom-1.png)

## Markdown in flextable tables

[`as_paragraph_md()`](https://ardata-fr.github.io/munch/dev/reference/as_paragraph_md.md)
converts markdown to a paragraph of ‘flextable’. Use it with
[`mk_par()`](https://davidgohel.github.io/flextable/reference/compose.html),
[`compose()`](https://davidgohel.github.io/flextable/reference/compose.html)
or
[`add_header_lines()`](https://davidgohel.github.io/flextable/reference/add_header_lines.html):

``` r

ft <- flextable(head(iris, 3))
ft <- mk_par(ft, j = 1, part = "header",
  value = as_paragraph_md("*Sepal* **Length**"))
autofit(ft)
```

| Sepal Length | Sepal.Width | Petal.Length | Petal.Width | Species |
|--------------|-------------|--------------|-------------|---------|
| 5.1          | 3.5         | 1.4          | 0.2         | setosa  |
| 4.9          | 3.0         | 1.4          | 0.2         | setosa  |
| 4.7          | 3.2         | 1.3          | 0.2         | setosa  |

Like
[`as_paragraph()`](https://davidgohel.github.io/flextable/reference/as_paragraph.html),
it is vectorised: each element gives the paragraph of one row, so a
column of markdown can fill a column of the table.

``` r

dat <- data.frame(
  species = c("setosa", "versicolor", "virginica"),
  note = c(
    "*Iris setosa*, the **smallest** petals",
    "*Iris versicolor*, petals of 4 to 5 cm",
    "*Iris virginica*, the **largest** petals, up to 17 cm^2^"
  )
)

ft <- flextable(dat)
ft <- mk_par(ft, j = "note", value = as_paragraph_md(note))
autofit(ft)
```

| species    | note                                             |
|------------|--------------------------------------------------|
| setosa     | Iris setosa, the smallest petals                 |
| versicolor | Iris versicolor, petals of 4 to 5 cm             |
| virginica  | Iris virginica, the largest petals, up to 17 cm2 |

The table is then written in HTML, Word, PowerPoint, PDF or RTF by
‘flextable’. Images keep their alternative text (`![alt text](path)`) in
HTML, and equations need the package ‘equatags’.

Inline code takes the font given by `font_family_mono`. Give it the name
of a real font, such as `"Liberation Mono"` or `"Courier New"`: its
default, `"mono"`, is a generic name of R that not every output
understands: the PDF output of ‘flextable’, compiled with XeLaTeX, fails
with it.
