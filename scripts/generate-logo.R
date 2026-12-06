# Run from the repository root. The SVG artwork is licensed CC BY 4.0.
library(ggplot2)

blue <- "#00468B"
red <- "#ED0000"
paper <- "#F3F5F7"

radius <- 100
angles <- pi / 180 * seq(30, 330, by = 60)
hex <- data.frame(x = radius * cos(angles), y = radius * sin(angles))
rim <- 0.92 * hex

# A sealed parcel above the wordmark. Face coordinates meet at the fold.
lid <- data.frame(x = c(0, 49, 0, -49), y = c(76, 51, 27, 51))
left <- data.frame(x = c(-49, 0, 0, -49), y = c(51, 27, -19, 6))
right <- data.frame(x = c(0, 49, 49, 0), y = c(27, 51, 6, -19))
tape <- data.frame(
  x = c(18, 31, -18, -18, -24, -31, -31),
  y = c(67, 60, 36, 18, 24, 24, 42)
)

logo <- ggplot() +
  geom_polygon(aes(x, y), data = hex, fill = blue) +
  geom_polygon(
    aes(x, y),
    data = rim,
    fill = NA,
    colour = "#A3BCD3",
    linewidth = 0.5
  ) +
  geom_polygon(aes(x, y), data = lid, fill = "#FFFFFF", colour = blue) +
  geom_polygon(aes(x, y), data = left, fill = "#B6D3E9", colour = blue) +
  geom_polygon(aes(x, y), data = right, fill = paper, colour = blue) +
  geom_polygon(aes(x, y), data = tape, fill = red) +
  annotate(
    "text",
    x = 0,
    y = -42,
    label = "r2bundlebox",
    family = "Inter",
    fontface = "bold",
    size = 6.9,
    colour = paper
  ) +
  coord_fixed(xlim = c(-89, 89), ylim = c(-102, 102), expand = FALSE) +
  theme_void() +
  theme(plot.margin = margin(0, 0, 0, 0))

output <- "docs/images/r2bundlebox.svg"
ggsave(
  output,
  logo,
  device = grDevices::svg,
  width = 2.67,
  height = 3.06,
  bg = "transparent"
)

# Keep attribution discoverable when the SVG is copied out of the repository.
svg <- readLines(output, encoding = "UTF-8")
writeLines(
  append(
    svg,
    c(
      "<!-- SPDX-License-Identifier: CC-BY-4.0",
      "     Copyright (c) 2026 Hikaru Koizumi",
      "     https://creativecommons.org/licenses/by/4.0/",
      "     https://hkrkizum.github.io/r2bundlebox/license.html -->",
      "<title>r2bundlebox</title>",
      "<desc>A sealed parcel above the r2bundlebox wordmark.</desc>"
    ),
    after = which(startsWith(svg, "<svg "))
  ),
  output,
  useBytes = TRUE
)
