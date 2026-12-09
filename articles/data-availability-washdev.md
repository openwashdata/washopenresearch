# Missed Opportunity: where is WASH research data gone?

## Background

In the sector of Water, Sanitation and Hygiene (WASH), very little data
is shared publicly and follows the best practices for reuse. The first
missed opportunity are journal articles and data from researchers which
often involves huge efforts in time, labor, and intelligence. One
strategy to improve this is to implement a **Data Availability
Statement** together with the published journal article. A data
availability statement indicates how the data used in the study is
accessed and shared. For the journals of IWA Publishing, among them the
Journal of Water, Sanitation and Hygiene for Development, 3 options are
offered for the authors to decide which best describes their data:

- All relevant data are included in the paper or its Supplementary
  Information.
- Data cannot be made publicly available; readers should contact the
  corresponding author for details.
- All relevant data are available from an online repository

``` r

# Import useful libraries
## Package installation if you do not have them, uncomment and run the following two lines
## install.packages(c("tidyverse", "devtools", "ggthemes", "gt"))
## devtools::install_github("openwashdata/washopenresearch")
library(washopenresearch)
library(tidyverse)
library(ggthemes)
library(gt)

# The five datasets of the package in one table, one row per article. Only
# the variables this article uses are kept. paperid is a number in the IWA
# datasets and the DOI in ploswater, so it is read as text here.
journals <- list(
    "Journal of Water, Sanitation and Hygiene for Development" = washdev,
    "Water Supply" = ws,
    "Journal of Water and Health" = jwh,
    "AQUA" = aqua,
    "PLOS Water" = ploswater
) |>
    map(\(data) data |>
        select(paperid, published_year, has_das, das, das_type,
               is_supp, supp_file_type) |>
        mutate(paperid = as.character(paperid))) |>
    list_rbind(names_to = "journal") |>
    mutate(journal = fct_inorder(journal))
```

Using the five datasets of the `washopenresearch` data package, this
example investigates the “Data Availability Statement” from 10,375
articles published in five journals from 1998 to 2026: four journals of
IWA Publishing (Journal of Water, Sanitation and Hygiene for
Development, Water Supply, Journal of Water and Health, AQUA) and PLOS
Water.

## Where WASH data is meant to go

The WASH sector has built its own places to put data. Two of them are
the largest. The first is mWater, a free platform where people collect
water, sanitation, and health data with survey tools and can share it.
mWater has run since 2012, covers 198 countries, and holds records for
more than four million sites. The second is Project W, a catalogue built
by the Aquaya Institute that gathers WASH datasets from more than 900
organisations into one searchable place across 190 or more geographies.
mWater generates data. Project W compiles data that already exists.

Both platforms let researchers store or find data, but they document it
unevenly. mWater lets you download record-level data, offers an API, and
provides a data dictionary, so the data can be reused by machine. It
does not assign a license to the shared public data, and it gives
datasets no DOI or version, so a paper cannot cite an mWater dataset the
way it cites a journal article. Project W is harder to assess. It
started as a pilot in 2022 and is still in beta, and it requires a
sign-in, with access granted through a waitlist rather than open
registration. We could not confirm from its public pages whether it
offers downloads, an API, or persistent identifiers. Its terms of use
grant only personal, non-commercial use and set no open license on the
datasets it indexes.

The platforms exist, but WASH authors rarely point to them. We searched
the data availability statements of the 3,811 articles that have one in
version 1.0.0 of this package for mentions of thirteen WASH data
platforms. Neither mWater nor Project W appears once. The platforms that
do appear are mostly the large household-survey programmes and general
repositories that are not WASH-specific: the Demographic and Health
Surveys (17 articles), the Humanitarian Data Exchange (4 articles), and
the Multiple Indicator Cluster Surveys (3 articles). Of the
WASH-specific platforms, only the WHO/UNICEF Joint Monitoring Programme
(2 articles) and IBNET (1 article) are named. So when WASH authors do
share data through a platform, they reach for a general one rather than
a sector platform. The sector built mWater and Project W to hold WASH
data, and the published record so far routes around both. That gap is
the missed opportunity this article is about.

## How is WASH research data available in the journals?

In 2020, the journals of IWA Publishing implemented a policy change to
ask for including a data availability statement (DAS) for publications.
PLOS Water has asked for one since its first volume in 2022. In this
section, the goal is to understand the impact of the DAS policy change
and the distribution of different types of DAS.

### 1. Data Preparation

Let’s start by having an overview of the data where we can find relevant
variables like `published_year`, `has_das`, `das_type` to be used for
analysis.

``` r

glimpse(journals)
#> Rows: 10,375
#> Columns: 8
#> $ journal        <fct> "Journal of Water, Sanitation and Hygiene for Developme…
#> $ paperid        <chr> "28742", "28745", "28743", "28744", "28746", "28747", "…
#> $ published_year <int> 2011, 2011, 2011, 2011, 2011, 2011, 2011, 2011, 2011, 2…
#> $ has_das        <lgl> FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE,…
#> $ das            <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA,…
#> $ das_type       <fct> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA,…
#> $ is_supp        <lgl> FALSE, FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, …
#> $ supp_file_type <chr> NA, NA, NA, "pdf", NA, NA, NA, NA, NA, NA, NA, NA, NA, …
```

We prepare the data by first creating a new variable `das_policy` based
on `published_year` to distinguish whether the publication is before or
after the DAS policy change. Then, we modify the `das_type` to be more
human-readable and add two new types: `"missing"` for all the
publications that do not have a DAS, and `"statement fits no type"` for
a DAS that fits none of the six types.

``` r

journals_das_type <- journals |> 
    mutate(das_type = as.character(das_type)) |> 
    mutate(das_policy = case_when(
        published_year < 2020 ~ "pre-2020",
        TRUE ~ "2020 or later"
    )) |> 
    mutate(das_type = case_when(
        das_type == "in paper" ~ "available in paper",
        das_type == "on request" ~ "available on request",
        TRUE ~ das_type
    ))  |>     
    mutate(das_type = case_when(
        !has_das ~ "missing",
        is.na(das_type) ~ "statement fits no type",
        TRUE ~ das_type
    )) 
```

Now, we can summarize for data availability statement (DAS) type and
policy year.

``` r

journals_das_type_n <- journals_das_type |> 
    count(journal, das_policy, das_type) 

journals_das_type_n |> 
    pivot_wider(names_from = das_policy, values_from = n, values_fill = 0) |> 
    print(n = Inf)
#> # A tibble: 38 × 4
#>    journal                                   das_type `2020 or later` `pre-2020`
#>    <fct>                                     <chr>              <int>      <int>
#>  1 Journal of Water, Sanitation and Hygiene… availab…              19          0
#>  2 Journal of Water, Sanitation and Hygiene… availab…             372          0
#>  3 Journal of Water, Sanitation and Hygiene… availab…               6          0
#>  4 Journal of Water, Sanitation and Hygiene… availab…              24          0
#>  5 Journal of Water, Sanitation and Hygiene… missing               65        563
#>  6 Journal of Water, Sanitation and Hygiene… not sha…             122          0
#>  7 Journal of Water, Sanitation and Hygiene… stateme…               2          0
#>  8 Water Supply                              availab…              26          0
#>  9 Water Supply                              availab…            1238          0
#> 10 Water Supply                              availab…              21          0
#> 11 Water Supply                              availab…              45          0
#> 12 Water Supply                              missing              426       2835
#> 13 Water Supply                              no data…               2          0
#> 14 Water Supply                              not sha…             288          0
#> 15 Water Supply                              stateme…               3          0
#> 16 Journal of Water and Health               availab…              27          0
#> 17 Journal of Water and Health               availab…             580          0
#> 18 Journal of Water and Health               availab…               2          0
#> 19 Journal of Water and Health               availab…              21          0
#> 20 Journal of Water and Health               missing               75       1205
#> 21 Journal of Water and Health               no data…               1          0
#> 22 Journal of Water and Health               not sha…             100          0
#> 23 Journal of Water and Health               stateme…               2          0
#> 24 AQUA                                      availab…               8          0
#> 25 AQUA                                      availab…             421          0
#> 26 AQUA                                      availab…               7          0
#> 27 AQUA                                      availab…              11          0
#> 28 AQUA                                      missing              109       1171
#> 29 AQUA                                      not sha…              91          0
#> 30 AQUA                                      stateme…               1          0
#> 31 PLOS Water                                availab…             140          0
#> 32 PLOS Water                                availab…             148          0
#> 33 PLOS Water                                availab…               9          0
#> 34 PLOS Water                                availab…              48          0
#> 35 PLOS Water                                missing              115          0
#> 36 PLOS Water                                no data…               5          0
#> 37 PLOS Water                                not sha…              15          0
#> 38 PLOS Water                                stateme…               6          0
```

Not a single article published before 2020 has a data availability
statement. The figure below therefore shows the articles published in
2020 or later.

### 2. Visualization on Data Availability Statement Types

We use a barplot to visualize the information with the following code.
Because the journals differ in size, the bars show the share of each
type among the articles of a journal.

``` r

das_type_shares <- journals_das_type_n |> 
    filter(das_policy == "2020 or later") |> 
    mutate(share = n / sum(n), .by = journal)

fig_das_type <- das_type_shares |> 
    ggplot(aes(x = share, y = reorder(das_type, share, FUN = sum))) +
    geom_col(width = 0.6, fill = colorblind_pal()(2)[2]) +
    geom_text(aes(label = scales::percent(share, accuracy = 1)), 
              hjust = -0.2,  
              size = 3) +
    facet_wrap(vars(journal), ncol = 1, 
               labeller = label_wrap_gen(width = 60)) +
    # Style of the figure
    labs(
        title = "Data Availability Statement",
        subtitle = paste("Analysis of", 
                         format(sum(das_type_shares$n), big.mark = ","), 
                         "articles published in five journals in 2020 or later"),
        x = "share of the publications of the journal",
        y = "data availability statement") +
    scale_x_continuous(labels = scales::percent, limits = c(0, 0.85)) +
    theme(panel.grid.major.y = element_blank(),
          plot.subtitle = element_text(size = 10),
          strip.text = element_text(hjust = 0, face = "bold"))

# https://www.iwapublishing.com/news/iwa-publishing-2020-annual-review
```

``` r

# Display the figure
fig_das_type
```

![](data-availability-washdev_files/figure-html/display_figure-1.png)

- You can see the data availability statements on the vertical axis and
  the share of the publications of a journal on the horizontal axis

- All bars show papers published in 2020 or later, when the IWA journals
  introduced a policy that requires authors to select one of the three
  data availability statements

- After that policy was introduced, we still found 9% to 21% of papers
  in the four IWA journals without a data availability statement, while
  60% to 72% of articles stated that data was available in the paper,
  which could also be as supplementary material

- In PLOS Water, 24% of papers have no data availability statement and
  30% state that data is available in the paper. It is the only one of
  the five journals where a deposit in an online repository is a common
  answer

## What file types are researchers choosing for supplementary materials?

From the above analysis, we can see that many people opt for data
available within the paper or supplementary materials. What file types
are researchers choosing for supplementary materials? Are they PDF
reports, word documents, or spreadsheets?

Answers to these questions are important to understand the data
accessibility. Data stored and uploaded in pdf reports are less ideal
for reuse and reproducibility. Therefore, in this section, we look at
the supplementary mateirials with the variable `supp_file_type` that
lists out the file types of supplementary materials.

### 1. Data Preparation

We look at the Supplementary Material of all articles published in 2020
or later. In particular, the variable `supp_file_type` stores the file
types of an article as a single string when an article has several
files, separated by `"; "` or, in three of the IWA datasets, by `" & "`.
We use `separate_rows` to expand information as follows.

``` r

journals_supp_file_type_n <- journals_das_type |>
    filter(das_policy == "2020 or later") |>
    select(journal, paperid, das_type, supp_file_type) |>
    separate_rows(supp_file_type, sep = "; | & |, ") |>
    mutate(supp_file_type = str_to_lower(supp_file_type)) |>
    mutate(supp_file_type = case_when(
        is.na(supp_file_type) ~ "missing",
        TRUE ~ supp_file_type
    )) |>
    count(journal, das_type, supp_file_type) 
journals_supp_file_type_n
#> # A tibble: 179 × 4
#>    journal                                         das_type supp_file_type     n
#>    <fct>                                           <chr>    <chr>          <int>
#>  1 Journal of Water, Sanitation and Hygiene for D… availab… docx              16
#>  2 Journal of Water, Sanitation and Hygiene for D… availab… missing            5
#>  3 Journal of Water, Sanitation and Hygiene for D… availab… pdf                2
#>  4 Journal of Water, Sanitation and Hygiene for D… availab… xlsx               1
#>  5 Journal of Water, Sanitation and Hygiene for D… availab… docx             144
#>  6 Journal of Water, Sanitation and Hygiene for D… availab… missing          214
#>  7 Journal of Water, Sanitation and Hygiene for D… availab… pdf               14
#>  8 Journal of Water, Sanitation and Hygiene for D… availab… png                1
#>  9 Journal of Water, Sanitation and Hygiene for D… availab… pptx               4
#> 10 Journal of Water, Sanitation and Hygiene for D… availab… txt                1
#> # ℹ 169 more rows
```

### 2. Summary on Supplementary Material File Types

We aggregate each file type to show the distribution of files types used
in the supplementary materials.

``` r

tbl_supp_type <- journals_supp_file_type_n |> 
    group_by(supp_file_type) |> 
    summarise(n = sum(n)) |> 
    arrange(desc(n)) |> 
    mutate(perc = n / sum(n) * 100) 
```

``` r

# Display the table
tbl_supp_type |> 
    gt() |> 
    tab_header(title = "Supplementary Material",
               subtitle = "Articles published 2020 or later") |>
    tab_style(locations = cells_column_labels(), 
              style = cell_text(weight = "bold")) |>
    fmt_number(columns = c(perc), decimals = 1) |> 
    cols_label(supp_file_type = "file type", n = "n", perc = "%") |> 
    tab_footnote(
        footnote = md("One article can have multiple files."),
        locations = cells_column_labels(columns = n)
        )
```

| Supplementary Material                 |      |      |
|----------------------------------------|------|------|
| Articles published 2020 or later       |      |      |
| file type                              | n¹   | %    |
| missing                                | 3172 | 52.5 |
| docx                                   | 1656 | 27.4 |
| xlsx                                   | 386  | 6.4  |
| pdf                                    | 261  | 4.3  |
| tif                                    | 259  | 4.3  |
| tiff                                   | 99   | 1.6  |
| doc                                    | 54   | 0.9  |
| png                                    | 38   | 0.6  |
| zip                                    | 22   | 0.4  |
| csv                                    | 20   | 0.3  |
| xls                                    | 18   | 0.3  |
| jpeg                                   | 12   | 0.2  |
| asc                                    | 8    | 0.1  |
| txt                                    | 7    | 0.1  |
| pptx                                   | 6    | 0.1  |
| do                                     | 5    | 0.1  |
| dat                                    | 2    | 0.0  |
| dta                                    | 2    | 0.0  |
| mp4                                    | 2    | 0.0  |
| 7z                                     | 1    | 0.0  |
| if                                     | 1    | 0.0  |
| kml                                    | 1    | 0.0  |
| log                                    | 1    | 0.0  |
| md                                     | 1    | 0.0  |
| py                                     | 1    | 0.0  |
| r                                      | 1    | 0.0  |
| rar                                    | 1    | 0.0  |
| rmd                                    | 1    | 0.0  |
| ¹ One article can have multiple files. |      |      |

- 69% of the published articles still had no file published alongside
  the article

- But, the most insightful take-away is how few files were shared in a
  file type format that would qualify for following FAIR principles for
  data sharing: 20 of 2,866 files are CSV files, all of them in PLOS
  Water. Another 404 are Excel spreadsheets

- That is something we are hoping to change, where sharing data as CSV
  files would already go a long way.
