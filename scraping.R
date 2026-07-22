#  Load packages -----

library(dplyr)
library(here)
library(janitor)
library(purrr)
library(readr)
library(rvest)
library(stringr)

# Get the main URL of the webpage ------

url <- "https://www.ewg.org/tapwater/state.php?stab=AR"

# Create function to scrape -----

# css <- "#large-utilities-table"
# css <- "#all-utilities-table"
# css <- "#large-utilities-violations-table"

t_scrape <- function(css) {
  out <- page |>
    html_element(css = css) |>
    html_table()

  out$`People Served` <- parse_number(out$`People Served`)

  out |>
    clean_names()
}

t_scrape2 <- function(css) {
  page |>
    html_elements(css = css) |>
    html_table() %>%
    .[[1]] |>
    clean_names() |>
    slice(-1) |>
    select(-2, -5) |>
    setNames(c(
      "contaminant",
      "n_utilities__ahg",
      "people_served__ahg",
      "n_utilities",
      "people_served"
    )) |>
    mutate(
      across(.cols = c(people_served__ahg, people_served), .fns = parse_number)
    )
}

t_scrape3 <- function(css) {
  page |>
    html_element(css = css) |>
    html_table() |>
    clean_names() |>
    select(-number_of_utilities) |>
    setNames(c("contaminant", "n_utilities", "people_served")) |>
    mutate(people_served = parse_number(people_served))
}

# Scrape the data ----

#> Main webpage HMTL ----
page <- read_html(url)

#> get table  larges utilities table ------
large_u_raw <- t_scrape("#large-utilities-table")

# get table utilities with violation table----
violation_u_raw <- t_scrape("#all-utilities-table")

# get table large utilities violations table ----
large_violation_u_raw <- t_scrape("#large-utilities-violations-table")

# get table contaminants found in arkansas above health guidelines -----
contaminant_above_health <- t_scrape2(
  "#contaminants+ .utility-violation-figure"
)

# get table contaminants found in Arkansas above legal limits ------
contaminant_above_legal <- t_scrape3(
  ".utility-violation-figure+ .utility-violation-figure"
)

# Write data to disk ----

readr::write_csv(
  x = large_u_raw,
  file = here("./processed/large-utilities.csv")
)
readr::write_csv(
  x = violation_u_raw,
  file = here("./processed/all-utilities-with-violations.csv")
)
readr::write_csv(
  x = large_violation_u_raw,
  file = here("./processed/large-utilities-with-violations.csv")
)
readr::write_csv(
  x = contaminant_above_health,
  file = here("./processed/contaminants-above-health-guidelines.csv")
)
readr::write_csv(
  x = contaminant_above_legal,
  file = here("./processed/contaminants-above-legal-limits.csv")
)
