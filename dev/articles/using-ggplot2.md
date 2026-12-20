# Using munch with ggplot2

``` r

library(munch)
library(ggplot2)
library(flextable)
library(gdtools)
fset <- font_set_liberation()
set_theme(theme_minimal(base_family = "Liberation Sans", base_size = 11))
r_logo <- file.path(R.home("doc"), "html", "logo.jpg")
```

This vignette shows the three ways ‘munch’ formats the texts of a
‘ggplot2’ plot:

- [`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md)
  writes the texts of the theme (titles, axes, legends) in markdown;
- [`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md)
  builds a text of the theme with the functions of ‘flextable’, for what
  markdown cannot express;
- [`geom_text_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_text_md.md)
  and
  [`geom_label_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_label_md.md)
  place markdown labels on the plot.

`code_font_family = "Liberation Mono"` appears in several examples. It
gives a monospaced font to inline code: a font registered by
[`gdtools::font_set_liberation()`](https://davidgohel.github.io/gdtools/reference/font_set_liberation.html),
so that the examples do not depend on the fonts installed on the
machine.

## Simple markdown with element_md()

[`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md)
replaces
[`element_text()`](https://ggplot2.tidyverse.org/reference/element.html)
to render markdown in titles, subtitles, captions, axis titles, axis
tick labels and legends.

``` r

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  labs(
    title = "**Fuel Consumption** vs *Weight*",
    subtitle = "Data from the `mtcars` dataset",
    caption = "Source: *Motor Trend* (1974)"
  ) +
  theme(
    plot.title = element_md(size = 16),
    plot.subtitle = element_md(size = 12, code_font_family = "Liberation Mono"),
    plot.caption = element_md(size = 9)
  )
```

![](using-ggplot2_files/figure-html/md-titles-1.png)

``` r

ggplot(mtcars, aes(hp, mpg)) +
  geom_point() +
  labs(
    x = "Horsepower (*hp*)",
    y = "Miles per gallon (**mpg**)"
  ) +
  theme(
    axis.title.x = element_md(),
    axis.title.y = element_md()
  )
```

![](using-ggplot2_files/figure-html/md-axes-1.png)

### Markdown syntax

The same markdown is understood everywhere in ‘munch’: theme elements,
labels, grobs and ‘flextable’ cells.

| Syntax | Result |
|----|----|
| `**bold**`, `*italic*` | **bold**, *italic* |
| `` `code` `` | inline code, in `code_font_family` |
| `~~struck~~` | struck-through text |
| `[text](url)` | underlined and coloured text; the URL is not kept |
| `x^2^`, `H~2~O` | superscript, subscript |
| `![](path/to/image.png)` | an image, twice as high as the font size |
| `$\pi r^2$`, `$$...$$` | an equation in LaTeX, which needs the package ‘equatags’ |
| two spaces at the end of a line | a line break |
| a blank line | a new paragraph |

In an R string, a line break is written `"first line \nsecond line"`,
and a new paragraph `"first paragraph\n\nsecond paragraph"`.

Superscripts and subscripts, as in Pandoc, contain no space unless it is
escaped: `^a\ b^`.

``` r

ggplot(mtcars, aes(wt, mpg)) +
  geom_point() +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE) +
  labs(
    title = "Linear fit, $R^2 = 0.75$",
    subtitle = "$$\\widehat{mpg} = \\beta_0 + \\beta_1 \\times wt$$"
  ) +
  theme(
    plot.title = element_md(),
    plot.subtitle = element_md()
  )
```

![](using-ggplot2_files/figure-html/md-equation-1.png)

> For markdown with spans and styles defined in CSS, see also
> `marquee::element_marquee()`.

### Long titles

Titles, subtitles and captions wrap to the width they span in the plot
(the width of the panels, by default), and the plot keeps the height
they need:

``` r

long_title <- paste(
  "A **long title** that needs several lines, because it is wider",
  "than the *panel* of the plot"
)

p <- ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  labs(title = long_title) +
  theme(plot.title = element_md())
p
```

![](using-ggplot2_files/figure-html/long-title-1.png)

With ‘patchwork’, or with a fixed aspect ratio such as
[`coord_fixed()`](https://ggplot2.tidyverse.org/reference/coord_fixed.html),
this width is not known when the height of the title is computed. The
text may then need more lines than the space kept for it, and its first
lines are cut off. Set the maximum width of the text with `width`, in
inches:

``` r

library(patchwork)

p <- p + theme(plot.title = element_md(width = 2.5))
p | p
```

![](using-ggplot2_files/figure-html/long-title-patchwork-1.png)

For the title, subtitle and caption of the whole patchwork, use
[`munch_annotation()`](https://ardata-fr.github.io/munch/dev/reference/munch_annotation.md)
in place of
[`patchwork::plot_annotation()`](https://patchwork.data-imaginist.com/reference/plot_annotation.html).
They wrap to the width of the figure:

``` r

p1 <- ggplot(mtcars, aes(mpg, wt)) + geom_point()
p2 <- ggplot(mtcars, aes(hp, wt)) + geom_point()

p1 + p2 +
  munch_annotation(
    title = "**Weight** of the cars, by *consumption* and by *power*",
    theme = theme(plot.title = element_md())
  )
```

![](using-ggplot2_files/figure-html/patchwork-annotation-1.png)

[`munch_annotation()`](https://ardata-fr.github.io/munch/dev/reference/munch_annotation.md)
also accepts an
[`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md),
or a paragraph built with
[`as_paragraph()`](https://davidgohel.github.io/flextable/reference/as_paragraph.html),
for each of these texts.

### Axis tick labels

Axis tick labels can be markdown too: give them in the `labels` argument
of the scale. Each label is placed as
[`element_text()`](https://ggplot2.tidyverse.org/reference/element.html)
would place it, with its angle and justification.

``` r

species <- aggregate(Sepal.Length ~ Species, data = iris, FUN = mean)

ggplot(species, aes(Species, Sepal.Length)) +
  geom_col(fill = "grey70") +
  scale_x_discrete(
    labels = c("*Iris setosa*", "*Iris versicolor*", "*Iris virginica*")
  ) +
  theme(axis.text.x = element_md(angle = 30, hjust = 1))
```

![](using-ggplot2_files/figure-html/md-ticks-1.png)

This works for all the labels that ‘ggplot2’ draws as a set: axis ticks,
colour bar labels and polar axes.
[`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md)
cannot be used there: it draws a single fixed text.

### Legends

`legend.text` and `legend.title` accept
[`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md),
for keys as for colour bars:

``` r

ggplot(mtcars, aes(wt, mpg, colour = hp)) +
  geom_point() +
  labs(colour = "**Power**") +
  scale_colour_continuous(labels = function(x) paste0("**", x, "** hp")) +
  theme(
    legend.title = element_md(),
    legend.text = element_md()
  )
```

![](using-ggplot2_files/figure-html/md-legend-1.png)

As with
[`element_text()`](https://ggplot2.tidyverse.org/reference/element.html),
legend labels do not wrap: a long label stays on one line. To split it,
write a line break in the label, two spaces before `\n`:

``` r

cyl_labels <- c(
  "**4** cylinders",
  "**6** cylinders",
  "**8** cylinders  \n*the most powerful*"
)

p <- ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) +
  geom_point() +
  scale_colour_discrete(labels = cyl_labels) +
  theme(legend.text = element_md())
p
```

![](using-ggplot2_files/figure-html/md-legend-lines-1.png)

The keys are then unevenly spaced. This comes from ‘ggplot2’ and happens
with
[`element_text()`](https://ggplot2.tidyverse.org/reference/element.html)
too: each row of the legend is as tall as its key (`legend.key.size`) or
its label, whichever is taller. A one-line label is shorter than the key
and is centred in its row; a two-line label is taller and fills its row.
For even spacing, make the keys shorter than any label, so that each row
is as tall as its label, and set the space between rows:

``` r

p + theme(
  legend.key.height = unit(0.5, "lines"),
  legend.key.spacing.y = unit(4, "pt")
)
```

![](using-ggplot2_files/figure-html/md-legend-spacing-1.png)

### All texts of a plot

Set
[`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md)
on the root element `text` to render all the texts of the plot as
markdown: titles, axes, legends and strips.

``` r

ggplot(mtcars, aes(wt, mpg, colour = factor(am))) +
  geom_point() +
  facet_wrap(~ paste0("**", cyl, "** cylinders")) +
  labs(
    title = "*Weight* and **consumption**",
    x = "Weight (*1000 lbs*)",
    y = "Miles per gallon",
    colour = "*Transmission*"
  ) +
  scale_colour_discrete(labels = c("**automatic**", "**manual**")) +
  theme(text = element_md())
```

![](using-ggplot2_files/figure-html/md-all-1.png)

## Advanced formatting with element_chunks()

[`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md)
builds the text with the formatting functions of ‘flextable’
([`as_paragraph()`](https://davidgohel.github.io/flextable/reference/as_paragraph.html),
[`as_chunk()`](https://davidgohel.github.io/flextable/reference/as_chunk.html),
…) instead of markdown. Use it for what markdown cannot express:
coloured or highlighted text, and images of a given size. It is also
convenient when the text is built by code from computed values, or when
the same paragraph is used in a ‘flextable’ table.

### The as_paragraph() vocabulary

Build text by combining chunks inside
[`as_paragraph()`](https://davidgohel.github.io/flextable/reference/as_paragraph.html):

| Function | Description | Example |
|----|----|----|
| [`as_chunk()`](https://davidgohel.github.io/flextable/reference/as_chunk.html) | Plain text | `as_chunk("text")` |
| [`as_b()`](https://davidgohel.github.io/flextable/reference/as_b.html) | Bold | `as_b("bold")` |
| [`as_i()`](https://davidgohel.github.io/flextable/reference/as_i.html) | Italic | `as_i("italic")` |
| [`as_sup()`](https://davidgohel.github.io/flextable/reference/as_sup.html) | Superscript | `as_sup("2")` |
| [`as_sub()`](https://davidgohel.github.io/flextable/reference/as_sub.html) | Subscript | `as_sub("2")` |
| [`colorize()`](https://davidgohel.github.io/flextable/reference/colorize.html) | Colored text | `colorize(as_chunk("red"), color = "red")` |
| [`as_highlight()`](https://davidgohel.github.io/flextable/reference/as_highlight.html) | Highlighted | `as_highlight(as_chunk("text"), color = "yellow")` |

``` r

chunks <- as_paragraph(
  as_b("Bold"), as_chunk(", "),
  as_i("italic"), as_chunk(", "),
  as_chunk("x"), as_sup("2"), as_chunk(", "),
  as_chunk("H"), as_sub("2"), as_chunk("O")
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  theme(plot.title = element_chunks(chunks))
```

![](using-ggplot2_files/figure-html/chunks-overview-1.png)

Built by code from computed values:

``` r

fit <- summary(lm(wt ~ mpg, data = mtcars))

title_chunks <- as_paragraph(
  as_i("R"), as_sup("2"),
  as_chunk(sprintf(" = %.2f, ", fit$r.squared)),
  as_i("n"), as_chunk(sprintf(" = %d", nrow(mtcars)))
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE) +
  theme(plot.title = element_chunks(title_chunks))
```

![](using-ggplot2_files/figure-html/stats-chunks-1.png)

### Colours and highlighting

[`colorize()`](https://davidgohel.github.io/flextable/reference/colorize.html)
colours the text and
[`as_highlight()`](https://davidgohel.github.io/flextable/reference/as_highlight.html)
colours its background:

``` r

title_chunks <- as_paragraph(
  as_chunk("Results: "),
  colorize(as_chunk("significant"), color = "#E63946"),
  as_chunk(" difference")
)

subtitle_chunks <- as_paragraph(
  as_chunk("Compare "),
  as_highlight(as_chunk(" Group A "), color = "yellow"),
  as_chunk(" vs "),
  as_highlight(as_chunk(" Group B "), color = "cyan")
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  theme(
    plot.title = element_chunks(title_chunks),
    plot.subtitle = element_chunks(subtitle_chunks)
  )
```

![](using-ggplot2_files/figure-html/color-chunks-1.png)

### Images in theme elements

[`as_image()`](https://davidgohel.github.io/flextable/reference/as_image.html)
places an image of a given size, in inches, in the text. This is useful
for logos or icons in titles:

``` r

title_chunks <- as_paragraph(
  as_image(src = r_logo, width = 0.25, height = 0.2),
  as_chunk(" "),
  as_b("R Project"),
  as_chunk(" - fuel consumption data")
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  theme(plot.title = element_chunks(title_chunks))
```

![](using-ggplot2_files/figure-html/chunks-image-1.png)

### Layout parameters

[`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md)
accepts the layout parameters of
[`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md):

| Parameter    | Description                          |
|--------------|--------------------------------------|
| `hjust`      | Horizontal justification (0-1)       |
| `vjust`      | Vertical justification (0-1)         |
| `angle`      | Text rotation angle                  |
| `lineheight` | Line height multiplier               |
| `size`       | Font size, in points                 |
| `margin`     | Margins around the text              |
| `width`      | Maximum width of the text, in inches |

``` r

chunks <- as_paragraph(
  as_chunk("Centered: R"), as_sup("2"),
  as_chunk(" = 0.75")
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  theme(plot.title = element_chunks(chunks, hjust = 0.5))
```

![](using-ggplot2_files/figure-html/layout-chunks-1.png)

## Text annotations with geom_text_md() and geom_label_md()

[`geom_text_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_text_md.md)
and
[`geom_label_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_label_md.md)
draw markdown labels on the plot, as
[`geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html)
and
[`geom_label()`](https://ggplot2.tidyverse.org/reference/geom_text.html)
draw plain ones.

``` r

annotations <- data.frame(
  x = c(15, 25, 30),
  y = c(4, 3, 2),
  label = c("**Group A**", "*Group B*", "`Group C`")
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point(alpha = 0.5) +
  geom_text_md(
    data = annotations,
    aes(x = x, y = y, label = label),
    size = 4,
    code_font_family = "Liberation Mono"
  )
```

![](using-ggplot2_files/figure-html/geom-text-basic-1.png)

[`geom_label_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_label_md.md)
draws a rectangle behind the text, which makes it easier to read over
the data:

``` r

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE) +
  geom_label_md(
    label = "**R\u00B2 = 0.75**\n\n*p < 0.001*",
    x = 28, y = 5,
    hjust = 0, vjust = 1,
    fill = "white",
    label.padding = unit(0.5, "lines")
  )
```

![](using-ggplot2_files/figure-html/geom-label-example-1.png)

### Text wrapping

With `width`, in inches, the labels wrap to this width:

``` r

df <- data.frame(
  x = c(15, 30),
  y = c(4, 2.5),
  label = c(
    "A **long annotation**, *wrapped* to the `width` given in the call.",
    "A shorter **note**."
  )
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point(alpha = 0.3) +
  geom_text_md(
    data = df,
    aes(x = x, y = y, label = label),
    width = 2, hjust = 0, size = 3.5,
    code_font_family = "Liberation Mono"
  )
```

![](using-ggplot2_files/figure-html/geom-text-wrap-1.png)

### Images in labels

The markdown syntax `![](path)` places an image in a label:

``` r

df <- data.frame(
  x = 20, y = 4,
  label = sprintf("Built with ![](%s) and **ggplot2**", r_logo)
)

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  geom_label_md(
    data = df,
    aes(x = x, y = y, label = label),
    fill = "white",
    label.padding = unit(0.5, "lines")
  )
```

![](using-ggplot2_files/figure-html/geom-label-image-1.png)

## Alignment accuracy

‘munch’ places each word itself, from widths it measures in the font
file. Draw the plot with a device of ‘ragg’, ‘svglite’ or ‘ggiraph’,
which draw the text with these widths: other devices can shift the
labels.
[`vignette("font-recipes")`](https://ardata-fr.github.io/munch/dev/articles/font-recipes.md)
explains why, and how to choose the fonts.

## Choosing the right approach

| Feature | [`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md), `geom_*_md()` | [`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md) |
|----|----|----|
| Bold, italic | `**text**`, `*text*` | [`as_b()`](https://davidgohel.github.io/flextable/reference/as_b.html), [`as_i()`](https://davidgohel.github.io/flextable/reference/as_i.html) |
| Inline code | `` `text` `` | [`as_chunk()`](https://davidgohel.github.io/flextable/reference/as_chunk.html) with a monospaced `font.family` in `props` |
| Strikethrough | `~~text~~` | [`as_chunk()`](https://davidgohel.github.io/flextable/reference/as_chunk.html) with `props = fp_text_lite(strike = TRUE)` |
| Superscript, subscript | `x^2^`, `H~2~O` | [`as_sup()`](https://davidgohel.github.io/flextable/reference/as_sup.html), [`as_sub()`](https://davidgohel.github.io/flextable/reference/as_sub.html) |
| Equations | `$...$`, `$$...$$` | [`as_equation()`](https://davidgohel.github.io/flextable/reference/as_equation.html) |
| Images | `![](path)`, twice as high as the font size | [`as_image()`](https://davidgohel.github.io/flextable/reference/as_image.html), with a given size |
| Colours | No | [`colorize()`](https://davidgohel.github.io/flextable/reference/colorize.html) |
| Highlighting | No | [`as_highlight()`](https://davidgohel.github.io/flextable/reference/as_highlight.html) |
| Axis tick and legend labels | Yes | No |

- **[`element_md()`](https://ardata-fr.github.io/munch/dev/reference/element_md.md)**:
  markdown in the texts of the theme (titles, captions, axes, legends,
  strips).
- **[`element_chunks()`](https://ardata-fr.github.io/munch/dev/reference/element_chunks.md)**:
  a text of the theme built with ‘flextable’ chunks, for colours,
  highlighting and images of a given size; the same paragraphs can be
  used in ‘flextable’ tables.
- **[`geom_text_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_text_md.md),
  [`geom_label_md()`](https://ardata-fr.github.io/munch/dev/reference/geom_label_md.md)**:
  markdown labels placed at given coordinates of the plot.
