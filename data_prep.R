## Wydatki na kulture w krajach Unii Europejskiej – interaktywna analiza trendów i różnic 
## z wykorzystaniem danych Eurostatu (pakiet ) i aplikacji Shiny.


# instalacja i załadowanie pakietów
install.packages(c("eurostat", "dplyr", "ggplot2", "readr"))
library(eurostat)
library(dplyr)
#library(ggplot2)
#library(readr)

#library(jsonlite)

## pobranie danych i rozpoznanie zawartosci 
gov <- get_eurostat("gov_10a_exp", time_format = "num")
dim(gov)
colnames(gov)

unique(gov$cofog99)
# • 	GF01 – General public services
# • 	GF02 – Defence
# • 	GF03 – Public order and safety
# • 	GF04 – Economic affairs
# • 	GF05 – Environmental protection
# • 	GF06 – Housing and community amenities
# • 	GF07 – Health
# • 	GF08 – Recreation, culture and religion
# • 	GF09 – Education
# • 	GF10 – Social protection
# • 	TOTAL – Total general government expenditure
# W COFOG99:
# • 	GF08 = Recreation, culture and religion
# • 	GF0801 = Recreational and sporting services
# • 	GF0802 = Cultural services
# • 	GF0803 = Broadcasting and publishing services
# • 	GF0804 = Religious and other community services
# • 	GF0805 = R&D Recreation, culture and religion
# • 	GF0806 = Recreation, culture and religion n.e.c.


## Filtrowanie tylko kultury i wydatki total i tylko dla S13 – general government 
gov_clean <- gov %>%
  filter(sector == "S13") %>%              # tylko general government
  filter(cofog99 %in% c("GF0802", "TOTAL")) %>%
  filter(unit == "MIO_EUR") %>%            # miliony euro
  filter(na_item == "TE") %>%              # total expenditure
  select(geo, TIME_PERIOD, cofog99, values)

str(gov_clean)
dim(gov_clean)


# Pivot do formy szerokiej i przenazwanie kolumn
gov_wide <- gov_clean %>%
  tidyr::pivot_wider(
    names_from = cofog99,
    values_from = values,
    names_prefix = "cofog_"
  ) %>%
  rename(
    culture = cofog_GF0802,
    total = cofog_TOTAL
  )

str(gov_wide)
dim(gov_wide)

## liczymy udział kultury w budżecie (%)
gov_wide <- gov_wide %>%
  mutate(
    share_budget = culture / total * 100
  )

## liczymy dynamike rok do roku (%)
gov_wide <- gov_wide %>%
  group_by(geo) %>%
  arrange(TIME_PERIOD) %>%
  mutate(
    culture_yoy = (culture - lag(culture)) / lag(culture) * 100
  ) %>%
  ungroup()

str(gov_wide) 

## kultura per capita -> potrzebujemy danych o populacji
pop <- get_eurostat("tps00001", time_format = "num") %>%
  select(geo, TIME_PERIOD, values) %>%
  rename(population = values)

colnames(pop)
range(gov_wide$TIME_PERIOD)
range(pop$TIME_PERIOD)

##  inny zakres lat w obydwu zbiorach ... ograniczamy do krótkszego
gov_wide <- gov_wide %>%
  filter(TIME_PERIOD >= min(pop$TIME_PERIOD))

gov_wide <- left_join(
  gov_wide,
  pop,
  by = c("geo", "TIME_PERIOD")
)

gov_wide <- gov_wide %>%
  mutate(culture_per_capita = culture * 1e6 / population)

str(gov_wide)

## kultura jako % PKB
## pobieramy dane PKB

gdp <- get_eurostat("nama_10_gdp", time_format = "num") %>%
  filter(unit == "CP_MEUR", na_item == "B1GQ") %>%
  select(geo, TIME_PERIOD, values) %>%
  rename(gdp = values)

str(gdp)

gdp <- gdp %>%
  filter(TIME_PERIOD >= min(gov_wide$TIME_PERIOD))

# dopasowujemy kraje i usuwamy agregaty
gdp <- gdp %>% filter(nchar(geo) == 2)

## łączymu z głównym zbiorem o kulturze
gov_wide <- gov_wide %>%
  left_join(gdp, by = c("geo", "TIME_PERIOD")) %>%
  mutate(
    culture_gdp_share = culture / gdp * 100
  )

str(gov_wide)
