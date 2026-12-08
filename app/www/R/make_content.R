# --- Card 1: About Me ---
card_about <- make_hud_card(
  id = "pt1",
  title = sec_1_lbl,
  header_colour = "#ffb703",
  h3(class = "sci-fi-line", "Chris Madsen: Data Scientist & Visualization Specialist"),
  p(class = "sci-fi-line", "MSc in Biology with 10+ years of quantitative modeling, ecological forecasting, and interactive web engineering experience."),
  h5(class = "sci-fi-line", "CORE SPECIALIZATIONS:"),
  tags$ul(
    class = "sci-fi-list",
    tags$li(class = "sci-fi-line", "U.S. Pharma price modeling and commercial forecasting"),
    tags$li(class = "sci-fi-line", "Full-stack Data Apps (R Shiny, Python Flask, PostgreSQL, Three.js, Leaflet.js, Plotly.js)"),
    tags$li(class = "sci-fi-line", "Ecology: habitat suitability modeling and conservation prioritization")
  ),
  h5(class = "sci-fi-line", "TECHNICAL EDUCATION:"),
  tags$ul(
    tags$li(
      class = "sci-fi-line","Founded governmental R learning group (WizaRds, ",
      tags$a(href = "https://github.com/chrispmad/R_Tutorials", target = "_blank", "Github page"),
      ")"),
    tags$li(
      class = "sci-fi-line","Educational YouTube screen recordings (",
      tags$a(href = "https://www.youtube.com/playlist?list=PLaEC-UvZNWQw", target = "_blank", "Playlist link"),
      ")")
    ),
h5(class = "sci-fi-line", "CONTACT:", tags$a(href = "mailto:cpmadsenviking@gmail.com", "cpmadsenviking@gmail.com"))
)

# --- Card 2: Example Workflow ---
card_portfolio_1 <- make_hud_card(
  id = "pt2",
  title = sec_2_lbl,
  header_colour = "#8ecae6",
  # p(class = "sci-fi-line", "Automated pipeline converting raw tabular spreadsheets into interactive 3D interquartile range (IQR) volumetric boxplots."),
  div(
    class = "sci-fi-line sci-fi-flex-row",
    h3("Your Data", style = "width: 100%; max-width: 100%; text-align: center; margin-bottom:0rem;"),
    span(
      div(
        h5("E.g.:", style = 'margin-bottom:1rem;'),
        shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/6/60/Microsoft_Office_Excel_%282025%E2%80%93present%29.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width:60px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>")),
      shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/d/d7/Sql_data_base_with_logo.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width:90px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>"),
      tableOutput('penguins_tbl_output'),
      class = 'compressor-triptych',
      style = 'position:relative; margin-inline:20%; display: flex; font-size: 14px; gap:40px;'
    ),
  ),
  # Arrow pointing down - let's add diagonal to left and diagonal to right
  span(
    style='display:flex; justify-content:center; gap: 125px;',
    class = "sci-fi-line sci-fi-flex-row compressor-triptych",
    make_arrow_svg('down-left'),
    make_arrow_svg('down'),
    make_arrow_svg('down-right')
  ),
  # Three outputs of data processes: tiny map, (static) plot, and Shiny app (just logo)
  span(
    style='display:flex; justify-content:center; gap: 75px;',
    class = "sci-fi-line",
    maxcard(150, shiny::HTML("<img src='penguin_map.png' style='filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>")),
    maxcard(150, shiny::HTML("<img src='bodymass_flipperlen_plot.png' style='filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>")),
    bslib::card(
      shiny::p("Web Apps", style = "margin-bottom: -1rem; margin-top: -1rem;"),
      shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/b/bf/Shiny_hex_logo.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-height:70px;'></img>"),
                style = paste0("border:solid; width: 150px;")
      ),
    style = 'position:relative; margin-inline:10%; display: flex; font-size: 14px; gap:20px;'
  )
  # Middle plot
  # div(
  #   class = "sci-fi-line",
  #   plotlyOutput("excel_to_plotly_fig", height = "340px")
  # )
)

# --- Card 3: Portfolio 2 ---
card_portfolio_2 <- make_hud_card(
  id = "pt3",
  title = sec_3_lbl,
  header_colour = "#cdb4db",
  h4(class = "sci-fi-line", "Predictive Pricing & Market Access Simulation (Verdant Research)"),
  p(class = "sci-fi-line", "Multi-state econometric simulation engine built in R to model therapeutic pricing tiers and payer rebate dynamics."),
  tags$ul(
    class = "sci-fi-list",
    tags$li(class = "sci-fi-line", "Ingests historical WAC, ASP, and formulary coverage matrices across 50+ jurisdictions."),
    tags$li(class = "sci-fi-line", "Predicts drug picks by IPAY year based on either IRA or OBBBA frameworks."),
    tags$li(class = "sci-fi-line", "Estimates federal savings under thousands of scenarios.")
  )
)

# --- Card 4: Portfolio 3 ---
card_portfolio_3 <- make_hud_card(
  id = "pt4",
  title = sec_4_lbl,
  header_colour = "#90be6d",
  h4(class = "sci-fi-line", "Spatial Conservation Prioritization Systems (BC Government)"),
  p(class = "sci-fi-line", "Various R workflows and R Shiny applications to highlight high-reward conservation areas."),
  tags$ul(
    class = "sci-fi-list",
    tags$li(class = "sci-fi-line", HTML("<a href='https://chrispmadsen.shinyapps.io/Flow_Trendmaster_3000/'>R Shiny app</a> that maps river and stream connectivity and water provision - highlights chronic drought at the stream level.")),
    tags$li(class = "sci-fi-line", HTML("<a href = 'https://chrispmadsen.shinyapps.io/ShinyCastle/'>Customized password protection</a> for R Shiny apps")),
    tags$li(class = "sci-fi-line", HTML("BC's Invasive Mussel Defence Program Data <a href= 'https://chrispmad.github.io/'>Dashboard</a>"))
  )
)

# https://chrispmadsen.shinyapps.io/bc_invasives_dashboard/
# https://chrispmadsen.shinyapps.io/Flow_Trendmaster_3000/
# https://chrispmadsen.shinyapps.io/ShinyCastle/
# https://chrispaulmadsen.shinyapps.io/RoadMortalityWebapp/

