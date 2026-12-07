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

make_arrow_svg = function(angle){
  if(!angle %in% c("down","down-left","down-right")) break("Not in options")
  if(angle == 'down'){
    the_arrow = shiny::HTML('<svg width="100%" height="100%" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
             <path d="M8 12L12 16M12 16L16 12M12 16V8M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
             </svg>')
  }
  if(angle == 'down-left'){
    the_arrow = shiny::HTML('<svg width="100%" height="100%" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
 <path d="M9.00019 9.00005V15.0001M9.00019 15.0001H15.0002M9.00019 15.0001L15.0002 8.99994M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
 </svg>')
  }
  if(angle == 'down-right'){
    the_arrow = shiny::HTML('<svg width="100%" height="100%" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
 <path d="M15.0002 9.00005V15.0001M15.0002 15.0001H9.00019M15.0002 15.0001L9.00019 8.99994M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
 </svg>')
  }
  
  div(
    style = paste0("text-align: center; margin: 10px 0; max-width: 50px; color: #00ff66 !important;"),
    the_arrow
    )
}

maxcard = function(width = 100, ...) {
  bslib::card(...,
              full_screen = F,
              class = 'maxcard',
              style = paste0("border:solid; width: ",width,"px;"))
}
