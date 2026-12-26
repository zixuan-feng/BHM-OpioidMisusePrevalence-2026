# ------------------------------------------------------------------------------
# Purpose:   Draw the two maps of Figure 3: the estimated prevalence of opioid
#            misuse by county and its standard deviation
# Input:     output_2_county_estimates.csv (saved by code_2_fit_model.R)
# Output:    output_3_map_prevalence.png
#            output_4_map_sd.png
# Packages:  ggplot2 (3.5.0 or later), ggpattern and scales from CRAN, and
#            urbnmapr from GitHub:
#            remotes::install_github("UrbanInstitute/urbnmapr")
# Run time:  about 1 minute
# ------------------------------------------------------------------------------

library(ggplot2)
library(ggpattern)
library(scales)
library(urbnmapr)

# 1. County estimates ----------------------------------------------------------

# To draw the maps of the paper, read "result_2_county_estimates.csv" instead
estimates <- read.csv("output_2_county_estimates.csv")

# Add the estimates to the county polygons
polygons <- urbnmapr::counties
index    <- match(as.integer(polygons$county_fips), estimates$fips_code)
polygons$prevalence <- estimates$prevalence_mean[index]
polygons$sd         <- estimates$prevalence_sd[index]

# Hatched instead of colored: the counties with the highest 1% standard
# deviation, and the 10 areas of the map without an estimate
hatched <- is.na(polygons$sd) |
  polygons$sd >= quantile(estimates$prevalence_sd, 0.99)
hatched_polygons <- polygons[hatched, ]
colored_polygons <- polygons[!hatched, ]

# 2. Elements of both maps -----------------------------------------------------

hatched_counties <- geom_polygon_pattern(
  data = hatched_polygons,
  aes(long, lat, group = group, pattern = "High uncertainty \n(top 1% SD)"),
  fill = "white", color = NA, linewidth = 0,
  pattern_fill = "black", pattern_angle = 45, pattern_spacing = 0.005
)

state_borders <- geom_polygon(
  data = urbnmapr::states, aes(long, lat, group = group),
  fill = NA, color = "black", linewidth = 0.2
)

map_colors <- c("#2b83ba", "#abdda4", "#ffffbf", "#fdae61", "#d7191c")

color_bar <- guide_colorbar(
  order = 1, barwidth = unit(1.5, "cm"), barheight = unit(4, "cm"),
  frame.colour = "black", frame.linewidth = 0.5, ticks.colour = "black"
)

pattern_key <- scale_pattern_manual(
  name = NULL, values = "stripe",
  guide = guide_legend(order = 2, override.aes = list(
    fill = "white", color = "black", linewidth = 0.4,
    pattern_fill = "black", pattern_spacing = 0.01, pattern_linewidth = 0.2
  ))
)

map_theme <- theme_void() + theme(
  legend.position = "inside",
  legend.position.inside = c(0.95, 0.05),
  legend.justification = c("right", "bottom"),
  legend.box = "vertical",
  legend.box.just = "left",
  legend.spacing.y = unit(0.3, "cm"),
  legend.key.width = unit(1.5, "cm"),
  legend.key.height = unit(0.5, "cm"),
  legend.text = element_text(size = 12, color = "black", margin = margin(l = 5)),
  legend.title = element_text(size = 12, face = "bold", margin = margin(b = 15)),
  plot.margin = margin(20, 20, 20, 20, unit = "pt")
)

# 3. Estimated prevalence, Figure 3a -------------------------------------------

# The color scale covers the central 95% of the counties
limits <- quantile(estimates$prevalence_mean, c(0.025, 0.975))
breaks <- pretty(limits, n = 4)
breaks <- c(limits[1], breaks[breaks > limits[1] & breaks < limits[2]], limits[2])
labels <- percent(breaks, accuracy = 0.1)
labels[1] <- paste("\u2264", labels[1])
labels[length(labels)] <- paste("\u2265", labels[length(labels)])

map_prevalence <- ggplot() +
  hatched_counties +
  geom_polygon(
    data = colored_polygons, aes(long, lat, group = group, fill = prevalence),
    color = NA, linewidth = 0
  ) +
  state_borders +
  scale_fill_gradientn(
    name = "Prevalence of opioid misuse", colours = map_colors,
    limits = limits, breaks = breaks, labels = labels, oob = squish,
    guide = color_bar
  ) +
  pattern_key + coord_fixed() + map_theme

ggsave("output_3_map_prevalence.png", map_prevalence,
       width = 15, height = 8, dpi = 400, bg = "white")

# 4. Standard deviation, Figure 3b ---------------------------------------------

map_sd <- ggplot() +
  hatched_counties +
  geom_polygon(
    data = colored_polygons, aes(long, lat, group = group, fill = sd),
    color = NA, linewidth = 0
  ) +
  state_borders +
  scale_fill_gradientn(
    name = "Standard deviation (SD)", colours = map_colors,
    breaks = c(min(colored_polygons$sd), 0.005, 0.01, max(colored_polygons$sd)),
    labels = label_percent(accuracy = 0.1),
    guide = color_bar
  ) +
  pattern_key + coord_fixed() + map_theme

ggsave("output_4_map_sd.png", map_sd,
       width = 15, height = 8, dpi = 400, bg = "white")
