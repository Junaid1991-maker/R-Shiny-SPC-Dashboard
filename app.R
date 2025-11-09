# Automated Statistical Process Control (SPC) Monitoring Dashboard
# Author: Gemini
# Project: SPC for Manufacturing Data

# --- 1. Load Required Libraries ---
library(shiny)
library(tidyverse)
library(dplyr)
library(qcc)
library(ggplot2)

# --- 2. Simulated Manufacturing Data Setup ---
set.seed(42)
num_observations <- 150
data_sim <- tibble(
    Time = 1:num_observations,
    Batch_ID = rep(1:(num_observations / 10), each = 10),
    Machine = sample(c("M-01", "M-02"), num_observations, replace = TRUE),
    # Process variable 1: Temperature (nominal target 75)
    Temperature = round(rnorm(num_observations, mean = 75, sd = 1.5), 2),
    # Process variable 2: Pressure (nominal target 200)
    Pressure = round(rnorm(num_observations, mean = 200, sd = 5.0), 2)
)

# Introduce an 'Out-of-Control' signal in the Temperature variable after observation 120
data_sim <- data_sim %>%
    mutate(Temperature = ifelse(Time > 120, Temperature + 3, Temperature))


# --- 3. User Interface (UI) Definition ---
ui <- fluidPage(
    titlePanel("Automated SPC Monitoring Dashboard"),
    
    # Layout: Sidebar for inputs, Main panel for charts
    sidebarLayout(
        sidebarPanel(
            h4("Process Selection"),
            
            # Input 1: Select the Process Variable to monitor
            selectInput("process_var", 
                        label = "Select Process Variable:",
                        choices = c("Temperature", "Pressure"),
                        selected = "Temperature"),
            
            # Input 2: Define the Subgroup Size (Batch Size) for X-bar and R charts
            numericInput("subgroup_size", 
                         label = "Subgroup Size (n):",
                         value = 10, min = 2, max = 20),
            
            hr(),
            h4("Statistical Alert"),
            # Output 3: Display the SPC violation alert
            htmlOutput("spc_alert")
        ),
        
        # Main Panel for Charts
        mainPanel(
            h3(textOutput("chart_title")),
            
            tabsetPanel(
                tabPanel("X-bar Chart", plotOutput("xbar_chart")),
                tabPanel("R Chart", plotOutput("r_chart"))
            )
        )
    )
)

# --- 4. Server Logic Definition ---
server <- function(input, output, session) {
    
    # Reactive function to prepare data for qcc package
    data_for_qcc <- reactive({
        # 1. Select the current variable
        data_selected <- data_sim %>% select(Time, value = !!sym(input$process_var))
        
        # 2. Reshape the data into subgroups (required for X-bar and R charts)
        n <- input$subgroup_size
        
        # Calculate the number of rows (subgroups) possible
        num_subgroups <- floor(nrow(data_selected) / n)
        
        # Select only the data points that form complete subgroups
        data_to_matrix <- data_selected$value[1:(num_subgroups * n)] 
        
        # Create the matrix: rows = subgroups, columns = observations within subgroup
        matrix(data_to_matrix, ncol = n, byrow = TRUE)
    })
    
    # Reactive function to calculate the control limits and results
    spc_results <- reactive({
        # Guard clause: Check if data_for_qcc returned a matrix with content
        data_matrix <- data_for_qcc()
        if (is.null(data_matrix) || NROW(data_matrix) < 2) {
            # Return empty results if there aren't enough subgroups to run SPC
            return(list(xbar = NULL, r = NULL, xbar_violations = c(), r_violations = c()))
        }
        
        # Calculate X-bar chart (Mean Chart)
        xbar_chart <- qcc(data_matrix, type = "xbar", plot = FALSE)
        
        # Calculate R chart (Range Chart)
        r_chart <- qcc(data_matrix, type = "R", plot = FALSE)
        
        # Detect violations (points outside 3-sigma limits)
        xbar_violations <- which(xbar_chart$violations$beyond.limits)
        r_violations <- which(r_chart$violations$beyond.limits)
        
        list(
            xbar = xbar_chart,
            r = r_chart,
            xbar_violations = xbar_violations,
            r_violations = r_violations
        )
    })
    
    # --- Output: Chart Title ---
    output$chart_title <- renderText({
        paste("Control Charts for:", input$process_var)
    })
    
    # --- Output: X-bar Chart Plot ---
    output$xbar_chart <- renderPlot({
        results <- spc_results()
        if (is.null(results$xbar)) return(NULL) # Guard if data is insufficient
        
        # Plotting the X-bar chart (qcc uses ggplot2 internally)
        plot(results$xbar, 
             title = paste("X-bar Chart for", input$process_var),
             ylab = paste("Subgroup Mean of", input$process_var))
    })
    
    # --- Output: R Chart Plot ---
    output$r_chart <- renderPlot({
        results <- spc_results()
        if (is.null(results$r)) return(NULL) # Guard if data is insufficient
        
        # Plotting the R chart
        plot(results$r, 
             title = paste("R Chart for", input$process_var),
             ylab = paste("Subgroup Range of", input$process_var))
    })
    
    # --- Output: Statistical Alert ---
    output$spc_alert <- renderUI({
        results <- spc_results()
        
        # Check if the process results were successfully calculated
        if (is.null(results$xbar)) {
            return(HTML(paste0(
                "<div style='border: 2px solid orange; padding: 10px; border-radius: 5px; background-color: #fff8e1;'>",
                "⚠️ **DATA WARNING**",
                "<br>Please ensure the subgroup size is appropriate for the data and that at least 2 complete subgroups can be formed.",
                "</div>"
            )))
        }

        xbar_violations <- results$xbar_violations
        r_violations <- results$r_violations
        
        if (length(xbar_violations) > 0 || length(r_violations) > 0) {
            # Process is Out of Control (OOC)
            
            # 1. X-bar OOC points
            xbar_msg <- if (length(xbar_violations) > 0) {
                paste0("• X-bar Chart: Subgroups ", paste(xbar_violations, collapse = ", "), " are out of control.")
            } else { "" }
            
            # 2. R-Chart OOC points
            r_msg <- if (length(r_violations) > 0) {
                paste0("• R Chart: Subgroups ", paste(r_violations, collapse = ", "), " are out of control.")
            } else { "" }
            
            # Compose the final HTML message
            HTML(paste0(
                "<div style='border: 2px solid red; padding: 10px; border-radius: 5px; background-color: #ffe5e5;'>",
                "🛑 **PROCESS IS OUT OF CONTROL!**",
                "<br><br>",
                xbar_msg, "<br>", r_msg,
                "<br>Immediate investigation required. Shift or instability detected.",
                "</div>"
            ))
            
        } else {
            # Process is In Control (I/C)
            HTML(paste0(
                "<div style='border: 2px solid green; padding: 10px; border-radius: 5px; background-color: #e5ffe5;'>",
                "✅ **PROCESS IS IN CONTROL**",
                "<br>Process variation is stable and predictable.",
                "</div>"
            ))
        }
    })
    
}

# --- 5. Run the Application ---
shinyApp(ui = ui, server = server)