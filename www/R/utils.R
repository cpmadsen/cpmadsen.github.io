# Helper to convert "#ffb703" or "0xffb703" into CSS rgba()
hex_to_rgba <- function(hex, alpha = 0.25) {
  clean_hex <- gsub("^(0x|#)", "", hex)
  rgb_vals <- col2rgb(paste0("#", clean_hex))
  sprintf("rgba(%d, %d, %d, %.2f)", rgb_vals[1], rgb_vals[2], rgb_vals[3], alpha)
}

# --- Reusable Sci-Fi Card Wrapper ---
make_hud_card <- function(id, title, header_colour = "#00ff66", ...) {
  
  clean_hex <- paste0("#", gsub("^(0x|#)", "", header_colour))
  bg_rgba <- hex_to_rgba(clean_hex, alpha = 0.25)
  border_rgba <- hex_to_rgba(clean_hex, alpha = 0.65)
  
  div(
    id = paste0("hud-card-", id),
    class = "sci-fi-card",
    `data-id` = id,
    # Pass the hex code into a CSS custom property
    style = sprintf("--header-accent: %s;", clean_hex),
    div(
      class = "sci-fi-card-header",
      span(class = "sci-fi-card-title", paste0("// ", title)),
      style = sprintf("background: %s; border-bottom: 1px solid %s;", bg_rgba, border_rgba),
      div(
        class = "sci-fi-card-controls",
        tags$button(
          type = "button",
          class = "hud-btn hud-fullscreen-btn",
          title = "Toggle Fullscreen",
          "Full-screen"
        ), #|> bslib::tooltip('Full-screen'),
        tags$button(
          type = "button",
          class = "hud-btn hud-close-btn",
          title = "Close Panel",
          "Close"
        ) #|> bslib::tooltip("Close Window")
      )
    ),
    div(
      class = "sci-fi-card-body",
      ...
    )
  )
}