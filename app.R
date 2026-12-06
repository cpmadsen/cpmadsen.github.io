library(shiny)

ui <- fluidPage(
  tags$head(
    shiny::includeCSS("www/my_styles.css"),
    tags$script(src = "js/threejs_min_79_0_0.js")
  ),
  
  # 3D Canvas & Hover Callout Overlay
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
              h4("Portfolio"), p("Item 1, Item 2, Item 3.")
          )
      ),
      div(class = "bookmark-tab", "Portfolio")
    ),
    div(
      class = "bookmark-item", `data-id` = "pt3",
      div(class = "bookmark-card", 
          div(class = "bookmark-content",
              h4("Contact"), p("Send me an email: cpmadsenviking@gmail.com")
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
  div(class = "scroll-section", h3("Trained as Biologist, Obsessed with R and web design!")),
  div(class = "scroll-section", h3("Based in Victoria, B.C., Canada")),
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
}
shinyApp(ui, server)