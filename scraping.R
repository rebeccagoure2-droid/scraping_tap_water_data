#  load packages -----
library(purrr)
library(rvest)
library(stringr)

# get the website url ------
url <- "https://www.ewg.org/tapwater/state.php?stab=AR"
page <- read_html(url)


# create function to scrape -----

t_scrape <- function(css) {
  page |>
    html_element(css = css) |>
    html_table()
}


# get table  larges utilities table ------
large_u_raw <- t_scrape("#large-utilities-table")

# get table utilities with violation table----
violation_u_raw <- t_scrape("#all-utilities-table")

# get table large utilities violations table ----
large_violation_u_raw <- t_scrape("#large-utilities-violations-table")

# get table contaminants found in arkansas above health gideline -----
contaminant_above_health <- t_scrape("#contaminants+ .utility-violation-figure")

# get table contaminants found in Arkansas above legal limits ------
contaminant_above_legal <- t_scrape(
  ".utility-violation-figure+ .utility-violation-figure"
)

# Write data to disk ----
