library(tidyverse) #uses tidyr, dyplr, purrr, readr
library(rvest)
library(httr)

# ICE landing page for detention facilities
url <- "https://www.ice.gov/detention-facilities"

# Add a user-agent header to mimic a browser rather than an api request
resp <- GET(
  url,
  user_agent("Mozilla/5.0")
)

page <- read_html(content(resp, "text"))

# landing page has a grid of images of facilities 
# w/HTML element ".grid_content"
cards <- page %>%
  html_elements(".grid__content")

locations <- tibble(
  name = cards %>%
    html_element(".views-field-title .field-content") %>%
    html_text2(),
  
  field_office = cards %>%
    html_element(".views-field-field-field-office-name .field-content") %>%
    html_text2(),
  
  address = cards %>%
    html_element(".address") %>%
    html_text2()
)

# Function to scrape page num, location names, field office, and addresses,
# then loop over 9 pages of facilities images and contents
base_url <- "https://www.ice.gov/detention-facilities"

scrape_page <- function(page_num) {
  
  url <- paste0(base_url, "?page=", page_num)
  
  resp <- GET(
    url,
    user_agent("Mozilla/5.0")
  )
  
  page <- read_html(content(resp, "text"))
  
  cards <- page %>%
    html_elements(".grid__content")
  
  tibble(
    page_num = page_num,
    
    name = cards %>%
      html_element(".views-field-title .field-content") %>%
      html_text2(),
    
    office = cards %>%
      html_element(".views-field-field-field-office-name .field-content") %>%
      html_text2(),
    
    address = cards %>%
      html_element(".address") %>%
      html_text2()
  )
}

# combine all pages to one df
all_locations <- map_dfr(0:8, scrape_page)

# Check that the contents of pages are reefreshed: 
# all_locations %>%
#   select(page_num, name) %>%
#   print(n = 50)

# Write locations tibble to a tab-delimited text file w/date 
output_locations <- paste0("all_locations", Sys.Date(), ".txt")
write_tsv(all_locations, output_locations)

