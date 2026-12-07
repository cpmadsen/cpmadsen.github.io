# plot_3d_boxplot <- function(data, x_col, y_col, z_col, box_width = 0.35) {
#   x_levels <- levels(factor(data[[x_col]]))
#   y_levels <- levels(factor(data[[y_col]]))
#   
#   data <- data %>%
#     mutate(
#       x_num = as.numeric(factor(.data[[x_col]], levels = x_levels)),
#       y_num = as.numeric(factor(.data[[y_col]], levels = y_levels)),
#       z_val = .data[[z_col]]
#     )
#   
#   stats <- data %>%
#     dplyr::filter(!is.na(y_num)) %>%
#     group_by(x_num, y_num, grp_x = .data[[x_col]], grp_y = .data[[y_col]]) %>%
#     summarise(
#       q1 = quantile(z_val, 0.25, na.rm = TRUE),
#       med = median(z_val, na.rm = TRUE),
#       q3 = quantile(z_val, 0.75, na.rm = TRUE),
#       iqr = q3 - q1,
#       lower_whisker = min(z_val[z_val >= (q1 - 1.5 * iqr)], na.rm = TRUE),
#       upper_whisker = max(z_val[z_val <= (q3 + 1.5 * iqr)], na.rm = TRUE),
#       .groups = "drop"
#     )
#   
#   outliers <- data %>%
#     dplyr::inner_join(stats, by = c("x_num", "y_num")) %>%
#     dplyr::filter(z_val < lower_whisker | z_val > upper_whisker)
#   
#   fig <- plot_ly()
#   hw <- box_width / 2
#   colors <- c("#00ff66", "#00d4ff", "#ffb703")
#   
#   for (i in seq_len(nrow(stats))) {
#     r <- stats[i, ]
#     box_col <- colors[(r$x_num - 1) %% length(colors) + 1]
#     
#     vx <- c(r$x_num - hw, r$x_num + hw, r$x_num + hw, r$x_num - hw,
#             r$x_num - hw, r$x_num + hw, r$x_num + hw, r$x_num - hw)
#     vy <- c(r$y_num - hw, r$y_num - hw, r$y_num + hw, r$y_num + hw,
#             r$y_num - hw, r$y_num - hw, r$y_num + hw, r$y_num + hw)
#     vz <- c(r$q1, r$q1, r$q1, r$q1,
#             r$q3, r$q3, r$q3, r$q3)
#     
#     ti <- c(0, 0, 4, 4, 0, 0, 1, 1, 2, 2, 3, 3)
#     tj <- c(1, 2, 5, 6, 1, 5, 2, 6, 3, 7, 0, 4)
#     tk <- c(2, 3, 6, 7, 5, 4, 6, 5, 7, 6, 4, 7)
#     
#     hover_txt <- sprintf(
#       "<b>%s | %s</b><br>Max: %.2f<br>Q3: %.2f<br>Median: %.2f<br>Q1: %.2f<br>Min: %.2f",
#       r$grp_x, r$grp_y, r$upper_whisker, r$q3, r$med, r$q1, r$lower_whisker
#     )
#     
#     fig <- fig %>%
#       add_trace(
#         type = "mesh3d",
#         x = vx, y = vy, z = vz,
#         i = ti, j = tj, k = tk,
#         facecolor = rep(box_col, 12),
#         opacity = 0.75,
#         hoverinfo = "text",
#         text = hover_txt,
#         showlegend = FALSE
#       )
#     
#     pad <- hw * 1.02
#     fig <- fig %>%
#       add_trace(
#         type = "scatter3d",
#         mode = "lines",
#         x = c(r$x_num - pad, r$x_num + pad, r$x_num + pad, r$x_num - pad, r$x_num - pad),
#         y = c(r$y_num - pad, r$y_num - pad, r$y_num + pad, r$y_num + pad, r$y_num - pad),
#         z = rep(r$med, 5),
#         line = list(color = "#ffffff", width = 4),
#         hoverinfo = "none",
#         showlegend = FALSE
#       )
#     
#     cap <- hw * 0.4
#     fig <- fig %>%
#       add_trace(
#         type = "scatter3d",
#         mode = "lines",
#         x = c(r$x_num, r$x_num, NA, r$x_num - cap, r$x_num + cap, NA, r$x_num, r$x_num, NA, r$x_num - cap, r$x_num + cap),
#         y = c(r$y_num, r$y_num, NA, r$y_num, r$y_num, NA, r$y_num, r$y_num, NA, r$y_num, r$y_num),
#         z = c(r$lower_whisker, r$q1, NA, r$lower_whisker, r$lower_whisker, NA, r$q3, r$upper_whisker, NA, r$upper_whisker, r$upper_whisker),
#         line = list(color = "#00ff66", width = 3),
#         hoverinfo = "none",
#         showlegend = FALSE
#       )
#   }
#   if (nrow(outliers) > 0) {
#     fig <- fig %>%
#       add_trace(
#         data = outliers,
#         type = "scatter3d",
#         mode = "markers",
#         x = ~x_num, y = ~y_num, z = ~z_val,
#         marker = list(color = "#ff2a2a", size = 4),
#         name = "Outliers",
#         hovertemplate = "Outlier: %{z:.2f}"
#       )
#   }
#   fig %>%
#     layout(
#       paper_bgcolor = "rgba(0,0,0,0)",
#       plot_bgcolor = "rgba(0,0,0,0)",
#       font = list(color = "#00ff66", family = "monospace"),
#       margin = list(l = 0, r = 0, b = 0, t = 30),
#       title = list(text = "3D Morphometric Distribution", font = list(size = 14)),
#       scene = list(
#         xaxis = list(title = x_col, tickvals = seq_along(x_levels), ticktext = x_levels, gridcolor = "rgba(0,255,102,0.2)"),
#         yaxis = list(title = y_col, tickvals = seq_along(y_levels), ticktext = y_levels, gridcolor = "rgba(0,255,102,0.2)"),
#         zaxis = list(title = z_col, gridcolor = "rgba(0,255,102,0.2)")
#       )
#     )
# }
# output$excel_to_plotly_fig <- plotly::renderPlotly({
#   plot_3d_boxplot(penguins, x_col = "island", y_col = "sex", z_col = "body_mass")
# })