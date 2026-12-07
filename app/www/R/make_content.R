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
h5(class = "sci-fi-line", "TRANSMISSION UPLINK // CONTACT:", tags$a(href = "mailto:cpmadsenviking@gmail.com", "cpmadsenviking@gmail.com"))
)

# --- Card 2: Example Workflow ---
card_portfolio_1 <- make_hud_card(
  id = "pt2",
  title = sec_2_lbl,
  header_colour = "#8ecae6",
  # p(class = "sci-fi-line", "Automated pipeline converting raw tabular spreadsheets into interactive 3D interquartile range (IQR) volumetric boxplots."),
  div(
    class = "sci-fi-line sci-fi-flex-row",
    h2("Your Data", style = "margin-left:40%;margin-bottom:-1rem;"),
    span(
      div(h5("E.g.:", style = 'margin-bottom:3rem;'),
          shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/6/60/Microsoft_Office_Excel_%282025%E2%80%93present%29.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width:60px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>")),
      shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/d/d7/Sql_data_base_with_logo.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width:90px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>"),
      tableOutput('penguins_tbl_output'),
      style = 'position:relative; margin-inline:20%; display: flex; font-size: 14px; gap:40px;'
    ),
  ),
  # Arrow pointing down - let's add diagonal to left and diagonal to right
  span(
    style='display:flex; justify-content:center; gap: 75px;',
    class = "sci-fi-line",
    make_arrow_svg('down-left'),
    make_arrow_svg('down'),
    make_arrow_svg('down-right')
  ),
  # Three outputs of data processes: tiny map, (static) plot, and Shiny app (just logo)
  span(
    style='display:flex; justify-content:center; gap: 75px;',
    class = "sci-fi-line",
    maxcard(150, shiny::HTML("<img src='penguin_map.png' style='max-width:120px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>")),
    maxcard(150, shiny::HTML("<img src='bodymass_flipperlen_plot.png' style='max-width:120px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>")),
    shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/b/bf/Shiny_hex_logo.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width: 110px; max-height:90px'></img>"),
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
  h4(class = "sci-fi-line", "Predictive Pricing & Market Access Simulation"),
  p(class = "sci-fi-line", "Multi-state econometric simulation engine built in R Shiny to model therapeutic pricing tiers and payer rebate dynamics."),
  tags$ul(
    class = "sci-fi-list",
    tags$li(class = "sci-fi-line", "Ingests historical WAC, ASP, and formulary coverage matrices across 50+ jurisdictions."),
    tags$li(class = "sci-fi-line", "Monte Carlo sensitivity engine evaluates 10,000+ pricing scenarios in under 1.5 seconds."),
    tags$li(class = "sci-fi-line", "Automated executive deck export with dynamic confidence intervals.")
  )
)

# --- Card 4: Portfolio 3 ---
card_portfolio_3 <- make_hud_card(
  id = "pt4",
  title = sec_4_lbl,
  header_colour = "#90be6d",
  h4(class = "sci-fi-line", "Spatial Conservation Prioritization System"),
  p(class = "sci-fi-line", "High-resolution species distribution modeling and corridor optimization platform for regional biodiversity management."),
  tags$ul(
    class = "sci-fi-list",
    tags$li(class = "sci-fi-line", "Combines satellite remote sensing layers with field telemetry observations."),
    tags$li(class = "sci-fi-line", "Identifies high-value habitat corridors under climate shift projections."),
    tags$li(class = "sci-fi-line", "Interactive spatial decision-support dashboard deployed for conservation planners.")
  )
)
