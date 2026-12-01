library(tidyverse)

## Clean and split columns from ice facilities txt file

# todo: import file as df
# todo: break up combined address components

# Split address hidden line breaks in address 
# to street_address, city & state & zip, country
# all_locations <- all_locations %>%
#   separate_wider_delim(
#     cols = address,
#     delim = "\n",
#     names = c("street_address", "city_state", "country"),
#     too_few = "align_start"
#   )

# Split city_state (w/zip) into city, state zip (together)
# all_locations <- all_locations %>% 
#   separate_wider_delim(
#     cols = city_state,
#     delim = ",",
#     names = c("city", "state"),
#     too_few = "align_start"
#   )

#Remove space before state, then split state & zip
# all_locations <- all_locations %>% 
#   mutate(state, str_remove(state, "^ "))

#View(all_locations$state)
# 
# all_locations <- all_locations %>%
#   separate_wider_delim(
#     cols = state,
#     delim = " ",
#     names = c("state", "zip"),
#     too_few = "align_start"
#   )

# 
#  make col names more descriptive: facility_name, address to full_address
# all_locations <- all_locations %>% 
#   rename(
#     facility_name = name,
#     full_address = address
#   )

# todo: export/write to new txt file w new name.
