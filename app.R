##############################  aplikacja Shiny

library(shiny)
## library(dplyr)
library(ggplot2)

ui <- fluidPage(
  titlePanel("Wydatki na kulturę w Europie"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("country", "Wybierz kraj:",
                  choices = sort(unique(gov_wide$geo)),
                  selected = "PL"),
      
      selectInput("country2", "Porównaj z krajem:",
                  choices = sort(unique(gov_wide$geo)),
                  selected = "DE"),
      
      selectInput("indicator", "Wybierz wskaźnik:",
                  choices = c(
                    "Udział w budżecie (%)" = "share_budget",
                    "Per capita (EUR)" = "culture_per_capita",
                    "Udział w PKB (%)" = "culture_gdp_share",
                    "Zmiana rok do roku (%)" = "culture_yoy"
                  ),
                  selected = "culture_per_capita")
    ),
    
    mainPanel(
      plotOutput("trendPlot"),
      plotOutput("yoyPlot"),
      tableOutput("summaryTable")
    )
  )
)

server <- function(input, output, session) {
  
  # Dane dla dwóch krajów
  filtered_two <- reactive({
    gov_wide %>%
      filter(geo %in% c(input$country, input$country2))
  })
  
  # Dane dla jednego kraju (YoY)
  filtered_one <- reactive({
    gov_wide %>%
      filter(geo == input$country)
  })
  
  # Wykres trendu dwóch krajów
  output$trendPlot <- renderPlot({
    filtered_two() %>%
      ggplot(aes(x = TIME_PERIOD, y = .data[[input$indicator]], color = geo)) +
      geom_line(linewidth = 1.2) +
      geom_point(size = 2) +
      labs(
        title = paste("Porównanie:", input$country, "vs", input$country2),
        x = "Rok",
        y = input$indicator,
        color = "Kraj"
      ) +
      theme_minimal(base_size = 14)
  })
  
  # Wykres YoY dla jednego kraju
  output$yoyPlot <- renderPlot({
    filtered_one() %>%
      ggplot(aes(x = TIME_PERIOD, y = culture_yoy)) +
      geom_col(fill = "tomato", alpha = 0.7) +
      geom_hline(yintercept = 0, color = "black") +
      labs(
        title = paste("Zmiana wydatków na kulturę YoY:", input$country),
        x = "Rok",
        y = "Zmiana (%)"
      ) +
      theme_minimal(base_size = 14)
  })
  
  # Tabela danych
  output$summaryTable <- renderTable({
    filtered_two() %>%
      select(geo, TIME_PERIOD, all_of(input$indicator))
  })
}

shinyApp(ui, server)
