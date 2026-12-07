library(shiny)
library(bslib)

# Lay out section labels.
sec_1_lbl = "About Me"
sec_2_lbl = "Example Workflow"
sec_3_lbl = "Portfolio I"
sec_4_lbl = "Portfolio II"

# --- Reusable Sci-Fi Card Wrapper ---
source("www/R/utils.R")

# Make content for tabs
source("www/R/make_content.R", local = T)

# --- Main UI ---
ui <- page_navbar(
  id = "main_nav",
  title = span(class = "brand-glitch", "C.MADSEN"),
  position = "fixed-top",
  theme = bs_theme(version = 5, bg = "#050a08", fg = "#00ff66", primary = "#00ff66"),
  
  header = tagList(
    tags$head(
      shiny::includeCSS("www/my_styles.css"),
      tags$script(src = "js/threejs_min_79_0_0.js")
    ),
    # Fixed 3D WebGL Background & Moon Labels
    div(id = "globe-container"),
    div(id = "labels-layer"),
    
    # HUD Scroll Telemetry Readout
    div(
      id = "hud-telemetry",
      span("ORBIT COMPLETED: "),
      textOutput("scroll_percent_output", inline = TRUE),
      span("%")
    ),
    
    # Centered Holographic Modal Cards Layer
    div(
      id = "hud-cards-layer",
      card_about,
      card_portfolio_1,
      card_portfolio_2,
      card_portfolio_3
    ),
    
    # Scroll Track (Provides 500vh vertical scroll runway to drive animations)
    div(
      id = "scroll-runway",
      div(class = "scroll-spacer", `data-zone` = "pt1"),
      div(class = "scroll-spacer", `data-zone` = "pt2"),
      div(class = "scroll-spacer", `data-zone` = "pt3"),
      div(class = "scroll-spacer", `data-zone` = "pt4")
    ),
    
    tags$script(src = "js/create_and_animate_jupiter_scene.js"),
    tags$script(src = "js/add_maxcard_expand_buttons.js")
  ),
  
  # Horizontal Navbar Tabs linked to the 4 Moons
  nav_panel(title = sec_1_lbl, value = "pt1"),
  nav_panel(title = sec_2_lbl, value = "pt2"),
  nav_panel(title = sec_3_lbl, value = "pt3"),
  nav_panel(title = sec_4_lbl, value = "pt4")
)

server <- function(input, output, session) {
  output$scroll_percent_output <- renderText({
    if (is.null(input$scroll_pct)) "0" else as.character(input$scroll_pct)
  })
  
  output$penguins_tbl_output = renderTable({
    first_three_cols = names(penguins)[c(1:3)]
    penguins |> dplyr::slice(1:5) |> dplyr::select(first_three_cols)
    })
  # # Make a complicated function that generates a 3D plotly boxplot from the penguins dataset;
  # # run said function and write to output$excel_to_plotly_fig.
  # source("www/R/create_3d_penguin_boxplot.R", local = T)
}
shinyApp(ui, server)