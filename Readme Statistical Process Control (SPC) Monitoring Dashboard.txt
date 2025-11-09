🏭 Statistical Process Control (SPC) Monitoring Dashboard

This project is a dynamic R Shiny application designed to simulate and monitor key quality metrics in a manufacturing process using X-bar and R control charts. It provides real-time alerts for shifts or instabilities, demonstrating fundamental concepts of Statistical Process Control.

Key Features

Real-time Monitoring: Calculates and plots X-bar (Mean) and R (Range) control charts dynamically.

Process Variables: Monitors two simulated variables: Temperature and Pressure.

Dynamic Alerts: Provides immediate visual feedback (green for "In Control", red for "Out of Control") when data points violate the 3-sigma control limits.

Subgroup Adjustment: Allows users to dynamically change the Subgroup Size (n), instantly recalculating the control limits for analysis.

🚀 Getting Started

Prerequisites

To run this application, you must have R installed, along with the following packages:

Package

Purpose

shiny

Core framework for building the interactive web application.

tidyverse

Provides dplyr for data manipulation (e.g., mutate, select).

qcc

Used for generating and analyzing the X-bar and R control charts.

ggplot2

(Included in tidyverse) Used for data visualization.

You can install these packages in your R console using:

install.packages(c("shiny", "tidyverse", "qcc"))


Running the Application

Clone the Repository:

git clone [YOUR-REPO-URL]
cd [YOUR-REPO-FOLDER]


Open R/RStudio/VS Code: Start a new R session.

Set Working Directory: Set the R working directory to the project folder containing app.R.

# Replace the path below with your actual project location
setwd("C:/path/to/SPC-R-Dashboard")


Launch: Run the application using the shiny::runApp() function:

shiny::runApp()


The application will launch in your default web browser or the RStudio Viewer pane.

⚙️ Project Structure

The entire application is contained within a single file:

app.R: Contains all the UI definition, server logic, and the simulated data for the control charts.

Simulation Details

The app.R script generates 150 observations of simulated manufacturing data.

The Pressure variable is simulated to be In Control (stable).

The Temperature variable is simulated to show a Process Shift (Out of Control) after observation #120 to demonstrate the alert functionality.