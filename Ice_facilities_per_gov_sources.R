library(tidyverse)
library(rvest)
library(httr)
library(purrr)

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

# Function to scrape location names, field office, and addresses,
# then loop over 9 pages of facilities images and contents
base_url <- "https://www.ice.gov/detain/detention-facilities"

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
# MISC TESTING BECAUSE SAME PAGE RETURNED
# # Retrieve data for each page
# all_locations <- map_dfr(0:8, scrape_page)
# 
# #view tibble
# all_locations
# 
# map_chr(
#   0:8,
#   ~ paste0(base_url, "?page=", .x) |>
#     read_html() |>
#     html_element("title") |>
#     html_text2()
# )
# 
# map(
#   0:8,
#   ~ scrape_page(.x) |> slice_head(n = 3)
# )
# 
# page <- read_html("https://www.ice.gov/detention-facilities")
# 
# page %>%
#   html_elements("a") %>%
#   html_attr("href") %>%
#   unique()
# 
# for(i in 0:2) {
#   
#   resp <- GET(
#     url,
#     user_agent("Mozilla/5.0")
#   )
#   
#   url <- paste0(base_url, "?page=", i)
#   
#   pg <- read_html(content(resp, "text"))
#   
#   cat(
#     "\nPAGE", i, "\n",
#     html_text2(html_element(pg, "title")),
#     "\n"
#   )
# }
# 
# for(i in 0:2) {
#   
#   url <- paste0(base_url, "?page=", i)
#   
#   resp <- GET(
#     url,
#     user_agent("Mozilla/5.0")
#   )
#   
#   pg <- read_html(content(resp, "text"))
#   
#   cards <- html_elements(pg, ".grid__content")
#   
#   first_facility <- cards %>%
#     html_element(".views-field-title .field-content") %>%
#     html_text2() %>%
#     first()
#   
#   cat(
#     "\nPAGE:", i,
#     "\nSTATUS:", status_code(resp),
#     "\nURL:", resp$url,
#     "\nCARDS:", length(cards),
#     "\nFIRST FACILITY:", first_facility,
#     "\n"
#   )
# }
# url <- paste0(base_url, "?page=999")
# 
# resp <- GET(
#   url,
#   user_agent("Mozilla/5.0")
# )
# 
# pg <- read_html(content(resp, "text"))


# Split address hidden line breaks in address 
# to street_address, city & state & zip, country
all_locations <- all_locations %>%
  separate_wider_delim(
    cols = address,
    delim = "\n",
    names = c("street_address", "city_state", "country"),
    too_few = "align_start"
  )

# Split city_state (w/zip) into city, state zip (together)
all_locations <- all_locations %>% 
  separate_wider_delim(
    cols = city_state,
    delim = ",",
    names = c("city", "state"),
    too_few = "align_start"
  )

#Remove space before state, then split state & zip
# all_locations <- all_locations %>% 
#   mutate(state, str_remove(state, "^ "))

#View(all_locations$state)

all_locations <- all_locations %>%
  separate_wider_delim(
    cols = state,
    delim = " ",
    names = c("state", "zip"),
    too_few = "align_start"
  )

# 
#  make col names more descriptive: facility_name, address to full_address
# all_locations <- all_locations %>% 
#   rename(
#     facility_name = name,
#     full_address = address
#   )

# Write locations tibble to a tab-delimited text file w/date 
output_locations <- paste0("all_locations", Sys.Date(), ".txt")
write_tsv(all_locations, output_locations)
