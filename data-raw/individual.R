## code to prepare `individual` dataset goes here
##Setup ----
library(dplyr)
source(here::here("R", "geolocate.R"))

## Combine individual tables ----
## Create paths to inputs
raw_data_path <- here::here("data-raw", "wood-survey-data-master")
individual_paths <- fs::dir_ls(fs::path(raw_data_path, "individual"))


## Read all tables from list and merge into one ----
individual <- purrr::map(
individual_paths,
~ readr::read_csv(file = .x, 
                  col_types = readr::cols(.default = "c"),
                  show_col_types = FALSE)
) |>
  purrr::list_rbind() |>
  readr::type_convert()


## Merging and joining NEON data tables ----
maptag <- readr::read_csv(
  fs::path(raw_data_path, "vst_mappingandtagging.csv")
) |>
  select(-eventID)

perplot <- readr::read_csv(
  fs::path(raw_data_path, "vst_perplotperyear.csv")
) |>
  select(-eventID)

## Left joing tables in Individual data frame
individual <- individual |> 
  left_join(maptag, 
            by = "individualID",
            suffix = c("", "_map")) |>
  left_join(perplot, 
            by = "plotID",
            suffix = c("", "_ppl")
  ) |>
  assertr::assert(
    assertr::not_na,
    stemDistance, 
    stemAzimuth, 
    pointID, 
    decimalLatitude, 
    decimalLongitude,
    pointID
  )


individual <- individual |>
  mutate(get_stem_location(
    decimalLongitude,
    decimalLatitude,
    stemAzimuth,
    stemDistance
  )
  ) |> 
  rename(stemLat=lat, stemLon=lon)


individual |>
  janitor::clean_names() |>
  readr::write_csv(here::here("data", "individual.csv"))
