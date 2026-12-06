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
  p(class = "sci-fi-line", "Automated pipeline converting raw tabular spreadsheets into interactive 3D interquartile range (IQR) volumetric boxplots."),
  div(
    class = "sci-fi-line sci-fi-flex-row",
    span(
      shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/6/60/Microsoft_Office_Excel_%282025%E2%80%93present%29.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width:90px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>"),
      shiny::HTML("<img src='https://upload.wikimedia.org/wikipedia/commons/d/d7/Sql_data_base_with_logo.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original' style='max-width:90px; filter: drop-shadow(0 0 8px rgba(0,255,102,0.4));'>"),
      tableOutput('penguins_tbl_output'),
      style = 'position:relative; left:35%; font-size: 8px;'
    ),
    # div(
      # style = "min-width: 280px; display: block;",
      # reactable(
      #   penguins,
      #   searchable = TRUE,
      #   highlight = TRUE,
      #   defaultPageSize = 4,
      #   theme = reactableTheme(
      #     color = "#00ff66",
      #     backgroundColor = "rgba(4, 16, 10, 0.7)",
      #     borderColor = "rgba(0, 255, 102, 0.25)",
      #     stripedColor = "rgba(0, 255, 102, 0.05)",
      #     highlightColor = "rgba(0, 255, 102, 0.18)",
      #     inputStyle = list(backgroundColor = "#04120a", color = "#00ff66", borderColor = "#00ff66")
      #   )
      # )
    # )
  ),
  # Arrow pointing down - let's add diagonal to left and diagonal to right
  span(
    style='display:flex; justify-content:center; gap: 75px;',
    class = "sci-fi-line",
    div(
      style = "text-align: center; margin: 10px 0; transform: rotate(45deg)",
      HTML('<svg width="48" height="48" viewBox="0 0 48 48" fill="none"><path d="M12 3V21M12 21L5 14M12 21L19 14" stroke="#00ff66" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>')
    ),
    div(
      style = "text-align: center; margin: 10px 0;",
      HTML('<svg width="48" height="48" viewBox="0 0 48 48" fill="none"><path d="M12 3V21M12 21L5 14M12 21L19 14" stroke="#00ff66" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>')
    ),
    div(
      style = "text-align: center; margin: 10px 0; transform: rotate(-45deg)",
      HTML('<svg width="48" height="48" viewBox="0 0 48 48" fill="none"><path d="M12 3V21M12 21L5 14M12 21L19 14" stroke="#00ff66" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>')
    )
  ),
  # Middle plot
  div(
    class = "sci-fi-line",
    plotlyOutput("excel_to_plotly_fig", height = "340px")
  )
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
