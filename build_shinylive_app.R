# Construct static elements for the website.

# library(ggplot2)
# library(sf)
# library(rnaturalearth)
# library(basemaps)

# 1. Map
island_locs = data.frame(
  island = c("Biscoe","Dream","Torgersen"),
  lat = c(-64.8000, -64.7333, -64.7667),
  lng = c(-63.7833,-64.2333,-64.0833)
) |> 
  sf::st_as_sf(coords = c("lng","lat"), crs = 4326) |> 
  dplyr::left_join(
    penguins |> 
      dplyr::group_by(island) |> 
      dplyr::reframe(mean_body_mass = mean(body_mass, na.rm=T) |> round(0))
)

# island_locs = sf::st_buffer(island_locs, dist = island_locs$mean_body_mass)

island_context = island_locs |> 
  sf::st_buffer(dist = 10000)

my_basemap = basemaps::basemap_terra(ext = island_context, map_service = 'esri', map_type = 'natgeo_world_map')

penguin_plot = ggplot() + 
  tidyterra::geom_spatraster_rgb(data = my_basemap) + 
  geom_sf(data = island_locs, aes(colour = island)) +
  ggrepel::geom_text_repel(data = island_locs, aes(label = paste0(island,": ",
                                                                  (mean_body_mass/1000) |> round(1), 
                                                                  " kg average"),
                                                   geometry = geometry),
                           stat = "sf_coordinates",
                            nudge_x = 8000, nudge_y = 10000) +
  coord_sf(expand = F) +
  theme(legend.position = 'none')

ggsave(filename = "www/penguin_map.png", plot = penguin_plot, width = 4, height = 3)

# 2. Plot (with line equation?)
penguin_lm = lm(data = penguins, flipper_len ~ body_mass)
penguin_lm |> summary()

bodymass_flipper_length_plot = ggplot(data = penguins, aes(x = body_mass, y = flipper_len)) + 
  geom_point() + 
  geom_smooth() +
  ggpubr::stat_regline_equation(label.y = 230) + 
  ggpubr::stat_cor(label.y = 225) + 
  labs(y = "Flipper Length (mm)", x = "Body Mass (g)",
       title = "Body mass (g) predicts flipper length") +
  theme_minimal()

ggsave(filename = "www/bodymass_flipperlen_plot.png", plot = bodymass_flipper_length_plot, width = 4)

# -----------

# When the app is ready to be published to Github, rerun below lines.
unlink("docs", recursive = TRUE)
shinylive::export(appdir = "app/", destdir = "docs")
