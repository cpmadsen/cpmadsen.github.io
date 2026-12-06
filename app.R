library(shiny)
library(bslib)
library(plotly)
library(reactable)

excel_to_plotly_card = bslib::card(
  # Top row - Excel PNG and a reactable of 'penguins' dataset
  div(
    shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/6/60/Microsoft_Office_Excel_%282025%E2%80%93present%29.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style = 'max-width:150px'></img>"),
    reactable(
      penguins,
      searchable = TRUE,
      highlight = TRUE,
      striped = TRUE,
      defaultPageSize = 5,
      theme = reactableTheme(
        borderColor = "#dfe2e5",
        stripedColor = "#f8f9fa",
        highlightColor = "#e9ecef"
      )
    ),
    style = "display:inline-flex; gap:50px;"
  ),
  # Arrow pointing downward
  div(HTML('<svg width="100%" height="100%" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
    <path d="M9 3.8C9 3.51997 9 3.37996 9.0545 3.273C9.10243 3.17892 9.17892 3.10243 9.273 3.0545C9.37996 3 9.51997 3 9.8 3H14.2C14.48 3 14.62 3 14.727 3.0545C14.8211 3.10243 14.8976 3.17892 14.9455 3.273C15 3.37996 15 3.51997 15 3.8V14H19L12 21L5 14H9V3.8Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
    </svg>'), style = 'max-width:25px;'),
  plotlyOutput('excel_to_plotly_fig'),
  style = "overflow-x: scroll;"
)

# excel_to_plotly_card

section_two = bslib::card(
  h3("MSc in Biology, 10 years of data science experience"),
  h5("I specialize in:"),
  HTML(
    paste0("<ul>",
         "<li>U.S. Pharma price modeling and forecasting</li>",
         "<li>Web App development (R Shiny, Python Flask): <a>Example One</a>, <a>Example Two</a>, <a>Example Three</a></li>",
         "<li>Ecology: habitat suitability modeling and conservation prioritization strategies</li>",
         "<li>Teaching: founded governmental R learning group, <a href='https://www.youtube.com/playlist?list=PLaEC-UvZNWQw'>YouTube screencast sessions</a></li>",
         "</ul>")
  ),
  class = 'scroll-card'
)

section_three = bslib::card(
  excel_to_plotly_card
)

section_four = bslib::card(
  h3("Contact"),
  h5("Email: cpmadsenviking@gmail.com")
)

ui <- fluidPage(
  tags$head(
    shiny::includeCSS("www/my_styles.css"),
    tags$script(src = "js/threejs_min_79_0_0.js")
  ),
  
  # # 3D Canvas & Hover Callout Overlay
  # bslib::card(
  #   # class = "bookmark-item",
  #   shiny::textOutput('scroll_percent_output'),
  #   style = 'color:white;position:fixed;'
  # ),
  div(id = "globe-container"),
  div(id = "labels-layer"),
  
  # Left-Side Bookmark Drawer (4 Bookmarks + Attached Cards)
  div(
    id = "bookmarks-drawer",
    div(
      class = "bookmark-item", `data-id` = "pt1",
      div(class = "bookmark-card", 
          div(class = "bookmark-content",
              h4("1. About Me"), p("This is a bunch of text that describes me. Me, me, me!")
          )
      ),
      div(class = "bookmark-tab", "About Me")
    ),
    div(
      class = "bookmark-item", `data-id` = "pt2",
      div(class = "bookmark-card", 
          div(class = "bookmark-content",
              section_two
          )
      ),
      div(class = "bookmark-tab", "Portfolio")
    ),
    div(
      class = "bookmark-item", `data-id` = "pt3",
      div(class = "bookmark-card", 
          div(class = "bookmark-content",
              p("This is the third bookmark")
          )
      ),
      div(class = "bookmark-tab", "Contact")
    ),
    div(
      class = "bookmark-item", `data-id` = "pt4",
      div(class = "bookmark-card", 
          div(class = "bookmark-content",
              h4("4. Eastern Rim"), p("Crisium Highlands. Heavily cratered ancient lunar crust along the eastern limb.")
          )
      ),
      div(class = "bookmark-tab", "Site 04")
    )
  ),
  
  # Scrollable Page Sections + Server Output Verification
  div(class = "scroll-section", h3("Chris Madsen: Data Scientist and Visualization Specialist")),
  div(class = "scroll-section", section_two),
  div(class = "scroll-section", section_three),
  div(class = "scroll-section", h3("Reach out!")),
  
  tags$script(src = "js/create_and_animate_jupiter_scene.js")
)
server <- function(input, output, session) {
  output$shiny_status <- renderText({
    if (is.null(input$selected_landmark)) {
      "Scroll to orbit the moons, or hover & click a moon to open its card."
    } else {
      paste("Active Moon Sent to Shiny Server:", input$selected_landmark)
    }
  })
  
  output$scroll_percent_output = renderText({
    print(input$scroll_pct)
    input$scroll_pct |> as.numeric()
  })
  
  # 2. Helper function to build a 3D boxplot from a dataframe
  plot_3d_boxplot <- function(data, x_col, y_col, z_col, box_width = 0.35) {
    
    # Map categorical variables to numeric grid coordinates
    x_levels <- levels(factor(data[[x_col]]))
    y_levels <- levels(factor(data[[y_col]]))
    
    data <- data %>%
      mutate(
        x_num = as.numeric(factor(.data[[x_col]], levels = x_levels)),
        y_num = as.numeric(factor(.data[[y_col]], levels = y_levels)),
        z_val = .data[[z_col]]
      )
    
    # Compute boxplot summary statistics per (X, Y) cell
    stats <- data %>%
      dplyr::filter(!is.na(y_num)) |> 
      group_by(x_num, y_num, grp_x = .data[[x_col]], grp_y = .data[[y_col]]) %>%
      summarise(
        q1 = quantile(z_val, 0.25, na.rm=T),
        med = median(z_val, na.rm=T),
        q3 = quantile(z_val, 0.75, na.rm=T),
        iqr = q3 - q1,
        lower_whisker = min(z_val[z_val >= (q1 - 1.5 * iqr)], na.rm=T),
        upper_whisker = max(z_val[z_val <= (q3 + 1.5 * iqr)], na.rm=T),
        .groups = "drop"
      )
    
    # Identify outliers outside 1.5 * IQR
    outliers <- data %>%
      dplyr::inner_join(stats, by = c("x_num", "y_num")) %>%
      dplyr::filter(z_val < lower_whisker | z_val > upper_whisker)
    
    fig <- plot_ly()
    hw <- box_width / 2 # Half-width of each 3D box
    colors <- RColorBrewer::brewer.pal(max(3, length(x_levels)), "Set2")
    
    # 3. Add 3D boxes, whiskers, and median rings for each group
    for (i in seq_len(nrow(stats))) {
      r <- stats[i, ]
      box_col <- colors[r$x_num]
      
      # Define the 8 vertices of the 3D rectangular prism (Q1 to Q3)
      vx <- c(r$x_num - hw, r$x_num + hw, r$x_num + hw, r$x_num - hw,
              r$x_num - hw, r$x_num + hw, r$x_num + hw, r$x_num - hw)
      vy <- c(r$y_num - hw, r$y_num - hw, r$y_num + hw, r$y_num + hw,
              r$y_num - hw, r$y_num - hw, r$y_num + hw, r$y_num + hw)
      vz <- c(r$q1, r$q1, r$q1, r$q1,
              r$q3, r$q3, r$q3, r$q3)
      
      # Define the 12 triangles (0-indexed) forming the 6 faces of the box
      ti <- c(0, 0, 4, 4, 0, 0, 1, 1, 2, 2, 3, 3)
      tj <- c(1, 2, 5, 6, 1, 5, 2, 6, 3, 7, 0, 4)
      tk <- c(2, 3, 6, 7, 5, 4, 6, 5, 7, 6, 4, 7)
      
      hover_txt <- sprintf(
        "<b>%s | %s</b><br>Max: %.2f<br>Q3: %.2f<br>Median: %.2f<br>Q1: %.2f<br>Min: %.2f",
        r$grp_x, r$grp_y, r$upper_whisker, r$q3, r$med, r$q1, r$lower_whisker
      )
      
      # Add IQR Box (mesh3d)
      fig <- fig %>%
        add_trace(
          type = "mesh3d",
          x = vx, y = vy, z = vz,
          i = ti, j = tj, k = tk,
          facecolor = rep(box_col, 12),
          opacity = 0.75,
          hoverinfo = "text",
          text = hover_txt,
          showlegend = FALSE
        )
      
      # Add Median Ring around the outside of the box
      pad <- hw * 1.02
      fig <- fig %>%
        add_trace(
          type = "scatter3d",
          mode = "lines",
          x = c(r$x_num - pad, r$x_num + pad, r$x_num + pad, r$x_num - pad, r$x_num - pad),
          y = c(r$y_num - pad, r$y_num - pad, r$y_num + pad, r$y_num + pad, r$y_num - pad),
          z = rep(r$med, 5),
          line = list(color = "black", width = 5),
          hoverinfo = "none",
          showlegend = FALSE
        )
      
      # Add Upper and Lower Whiskers + Caps
      cap <- hw * 0.4
      whisker_x <- c(
        r$x_num, r$x_num, NA,                  # Lower vertical stem
        r$x_num - cap, r$x_num + cap, NA,      # Lower cap
        r$x_num, r$x_num, NA,                  # Upper vertical stem
        r$x_num - cap, r$x_num + cap           # Upper cap
      )
      whisker_y <- c(
        r$y_num, r$y_num, NA,
        r$y_num, r$y_num, NA,
        r$y_num, r$y_num, NA,
        r$y_num, r$y_num
      )
      whisker_z <- c(
        r$lower_whisker, r$q1, NA,
        r$lower_whisker, r$lower_whisker, NA,
        r$q3, r$upper_whisker, NA,
        r$upper_whisker, r$upper_whisker
      )
      
      fig <- fig %>%
        add_trace(
          type = "scatter3d",
          mode = "lines",
          x = whisker_x, y = whisker_y, z = whisker_z,
          line = list(color = "#333333", width = 3),
          hoverinfo = "none",
          showlegend = FALSE
        )
    }
    
    # 4. Add Outliers as 3D points
    if (nrow(outliers) > 0) {
      fig <- fig %>%
        add_trace(
          data = outliers,
          type = "scatter3d",
          mode = "markers",
          x = ~x_num, y = ~y_num, z = ~z_val,
          marker = list(color = "crimson", size = 4, symbol = "circle"),
          name = "Outliers",
          hovertemplate = "Outlier: %{z:.2f}<extra></extra>"
        )
    }
    
    # 5. Format axes to display original category labels
    fig %>%
      layout(
        title = "Custom 3D Boxplot",
        scene = list(
          xaxis = list(
            title = x_col,
            tickvals = seq_along(x_levels),
            ticktext = x_levels
          ),
          yaxis = list(
            title = y_col,
            tickvals = seq_along(y_levels),
            ticktext = y_levels
          ),
          zaxis = list(title = z_col)
        )
      )
  }
  
  output$excel_to_plotly_fig = plotly::renderPlotly({
    # Run the function
    plot_3d_boxplot(penguins, x_col = "island", y_col = "sex", z_col = "body_mass")
  })
}
shinyApp(ui, server)