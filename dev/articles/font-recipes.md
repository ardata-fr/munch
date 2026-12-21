# Font recipes

## The rule

Draw the plot with a device of ‘ragg’, ‘svglite’ or ‘ggiraph’, or with
`portable_pdf()` for a PDF file (see below), and choose its fonts with a
`font_set_*()` function of ‘gdtools’. Labels are then drawn exactly
where ‘munch’ placed them.

The simplest choice is
[`font_set_liberation()`](https://davidgohel.github.io/gdtools/reference/font_set_liberation.html).
It registers Liberation Sans, Serif and Mono in a single call, without
internet access; these fonts are under the SIL Open Font License:

``` r

library(gdtools)
font_set_liberation()
```

To use the fonts of the system (Arial, Helvetica, …), with Liberation as
a fallback, use
[`font_set_auto()`](https://davidgohel.github.io/gdtools/reference/font_set_auto.html).
For given fonts, such as a Google Font, use
[`font_set()`](https://davidgohel.github.io/gdtools/reference/font_set.html):

``` r

library(munch)
library(ggplot2)

fonts <- font_set(sans = font_google("Open Sans"))

ggplot(mtcars, aes(mpg, wt)) +
  geom_point() +
  labs(title = "**Open Sans** via *font_set()*") +
  theme_minimal(base_family = fonts$sans) +
  theme(plot.title = element_md())
```

Give the font to the theme, as with `base_family` above. The themes of
‘ggplot2’ have no font by default: ‘munch’ would then use the font of
the ‘flextable’ defaults, and ‘ggplot2’ the default font of the device,
so the texts of the plot would not all use the same font.

With ‘svglite’ and ‘ggiraph’, the SVG file only names the fonts: the
browser that displays it needs them too. ‘ggiraph’ adds them to the page
from the `font_set` argument of
[`girafe()`](https://davidgohel.github.io/ggiraph/reference/girafe.html),
‘svglite’ from its argument `web_fonts`.

## Why the device matters

‘munch’ places each word itself, so it needs the width of every piece of
text before the plot is drawn. It measures them with ‘gdtools’, from the
font file that ‘systemfonts’ finds, kerning included. The device then
draws the text.

These devices find the same font file, through ‘systemfonts’, and draw
the text with the widths measured. Other devices may find another font,
or draw the same font with other widths; the labels are then shifted,
overlap or are clipped.

Ligatures, which some fonts use for pairs of letters such as “fi”, are
not measured: a word that uses them can be drawn slightly narrower than
measured.

## Other devices

Other devices, such as [`pdf()`](https://rdrr.io/r/grDevices/pdf.html),
[`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html),
[`png()`](https://rdrr.io/r/grDevices/png.html) and
[`jpeg()`](https://rdrr.io/r/grDevices/png.html), may find another font,
or draw it with other widths than measured: labels can then be shifted.
‘munch’ warns once when it draws on one of them.

For images,
[`ragg::agg_png()`](https://ragg.r-lib.org/reference/agg_png.html) and
[`ragg::agg_jpeg()`](https://ragg.r-lib.org/reference/agg_jpeg.html)
replace [`png()`](https://rdrr.io/r/grDevices/png.html) and
[`jpeg()`](https://rdrr.io/r/grDevices/png.html). For an SVG file, use
[`svglite::svglite()`](https://svglite.r-lib.org/reference/svglite.html).

### PDF files

The package [portable](https://github.com/r-lib/portable) provides
`portable_pdf()`, a PDF device built on ‘systemfonts’, as ‘ragg’ and
‘svglite’ are. It finds the fonts registered by ‘gdtools’, draws the
text with the widths measured, and embeds the fonts in the file. It is
still in development, and is installed from GitHub:

``` r

pak::pak("r-lib/portable")

library(portable)
portable_pdf("plot.pdf", width = 7, height = 5)
print(p)
dev.off()
```

### Without ‘portable’: `pdf()` and ‘extrafont’

[`pdf()`](https://rdrr.io/r/grDevices/pdf.html) ignores ‘systemfonts’
entirely. The ‘extrafont’ package imports TrueType fonts into
[`pdf()`](https://rdrr.io/r/grDevices/pdf.html), so that it draws the
fonts that ‘munch’ measured.
[`pdf()`](https://rdrr.io/r/grDevices/pdf.html) does not kern, though:
pairs of letters such as “AV” are drawn a little wider than measured.

``` r

library(gdtools)
library(munch)
library(ggplot2)

df <- data.frame(
  x = 1:3,
  y = 1:3,
  label = c("**Bold**", "*Italic*", "`Code`")
)

p <- ggplot(df, aes(x, y, label = label)) +
  # the theme font does not apply to geoms: set it in the geom too
  geom_label_md(family = "Arial", code_font_family = "Courier New") +
  theme_minimal(base_family = "Arial")

# Make Arial and Courier New available to pdf()
library(extrafont)
# font_import()
# Run font_import() once to scan system fonts,
# then loadfonts() in each session.
loadfonts()

# Suppress the device warning since we ensured font concordance
options(munch.skip_device_check = TRUE)

pdf(file = "munch-example.pdf", width = 7, height = 7)
print(p)
dev.off()
```

The steps are:

1.  **Install the fonts on the system**: “Arial” and “Courier New” must
    both be installed as system fonts.
2.  **Import the fonts once** with `extrafont::font_import()`: it scans
    the system fonts and writes metric files for
    [`pdf()`](https://rdrr.io/r/grDevices/pdf.html).
3.  **Load the fonts in each session** with `extrafont::loadfonts()`: it
    registers the imported fonts with
    [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) for the current
    session.
4.  **Disable the device check** with
    `options(munch.skip_device_check = TRUE)`: you have made sure that
    both steps use the same fonts, so the warning is no longer needed.

## Diagnosing font problems

When the text looks wrong (wrong font, misaligned labels), the cause is
almost always a disagreement between measurement and rendering. Check,
in this order:

1.  **Is the font found by measurement?**

    ``` r

    gdtools::font_family_exists("My Font")
    ```

    If `FALSE`, the font is not registered with ‘systemfonts’. Register
    it with
    [`register_gfont()`](https://davidgohel.github.io/gdtools/reference/register_gfont.html),
    [`font_set()`](https://davidgohel.github.io/gdtools/reference/font_set.html),
    or
    [`systemfonts::register_font()`](https://systemfonts.r-lib.org/reference/register_font.html).

2.  **Is the device one of ‘ragg’, ‘svglite’ or ‘ggiraph’?** If not,
    switch to one of them (see “Other devices” above). With
    [`pdf()`](https://rdrr.io/r/grDevices/pdf.html), check that
    `extrafont::fonts()` includes the family. With ‘svglite’ and
    ‘ggiraph’, check that the browser that displays the SVG has the
    font.

3.  **Do both sides find the *same* font?** Even when both find a font,
    it may not be the same file (another weight, or a substitute).
    Compare:

    ``` r

    # What systemfonts resolves
    systemfonts::match_fonts("My Font")

    # What's installed at the system level
    subset(systemfonts::system_fonts(), family == "My Font")
    ```
