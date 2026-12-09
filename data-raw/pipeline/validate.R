# The validation gate: every built dataset passes through validate_dataset()
# before anything is written. A dataset that breaks a rule stops the build,
# with every broken rule named in one message.

# The column that identifies an article in a dataset.
dataset_key <- function(name) {
  if (name == "ploswater") "doi" else "paperid"
}

# The dataset as shipped in the last release, or NULL when that release did
# not have it. Read from git, without touching the working tree.
released_dataset <- function(name) {
  tag <- suppressWarnings(
    system2("git", c("describe", "--tags", "--abbrev=0"), stdout = TRUE, stderr = FALSE)
  )
  if (!is.null(attr(tag, "status")) || length(tag) != 1) {
    stop(
      "No release tag found, so the gate cannot tell whether an article ",
      "was lost since the last release. Fetch the tags ",
      "(git fetch origin --tags --force).",
      call. = FALSE
    )
  }
  path <- tempfile(fileext = ".rda")
  on.exit(unlink(path))
  status <- system2(
    "git", c("show", sprintf("%s:data/%s.rda", tag, name)),
    stdout = path, stderr = FALSE
  )
  if (status != 0) {
    return(NULL)
  }
  released <- new.env()
  load(path, envir = released)
  released[[name]]
}

# The values of every text column and the levels of every factor column: all
# the free text of a dataset, as one named list.
dataset_text <- function(data) {
  text <- lapply(data, function(column) {
    if (is.character(column)) column else if (is.factor(column)) levels(column) else NULL
  })
  text[!vapply(text, is.null, logical(1))]
}

# Names of the columns in which any text value matches `pattern`.
columns_matching <- function(data, pattern) {
  text <- dataset_text(data)
  hits <- vapply(text, function(x) any(grepl(pattern, x, perl = TRUE)), logical(1))
  names(text)[hits]
}

# The rules. Each takes the dataset and the gate's context and returns one
# message per violation, or character(0).
gate_rules <- function() {
  list(
    dictionary_columns = function(data, context) {
      documented <- context$dictionary$variable_name[
        context$dictionary$file_name == paste0(context$name, ".rda")
      ]
      c(
        if (length(setdiff(names(data), documented)) > 0) {
          paste("columns missing from the data dictionary:",
                paste(setdiff(names(data), documented), collapse = ", "))
        },
        if (length(setdiff(documented, names(data))) > 0) {
          paste("data dictionary columns missing from the dataset:",
                paste(setdiff(documented, names(data)), collapse = ", "))
        }
      )
    },
    unique_key = function(data, context) {
      key <- data[[context$key]]
      repeated <- unique(key[duplicated(key)])
      if (anyNA(key)) {
        paste0("missing values in the key column ", context$key)
      } else if (length(repeated) > 0) {
        paste0(length(repeated), " repeated ", context$key, " values: ",
               paste(utils::head(repeated, 5), collapse = ", "))
      }
    },
    # One article, one row: a DOI and an article address each name one
    # article, also in a dataset whose key is another column. An article
    # without a DOI is not counted.
    unique_doi = function(data, context) {
      if (!"doi" %in% names(data) || context$key == "doi") {
        return(NULL)
      }
      doi <- tolower(data$doi[!is.na(data$doi)])
      repeated <- unique(doi[duplicated(doi)])
      if (length(repeated) > 0) {
        paste0(length(repeated), " repeated doi values: ",
               paste(utils::head(repeated, 5), collapse = ", "))
      }
    },
    unique_paper_url = function(data, context) {
      if (!"paper_url" %in% names(data)) {
        return(NULL)
      }
      url <- data$paper_url[!is.na(data$paper_url)]
      repeated <- unique(url[duplicated(url)])
      if (length(repeated) > 0) {
        paste0(length(repeated), " repeated paper_url values: ",
               paste(utils::head(repeated, 5), collapse = ", "))
      }
    },
    # The article addresses of iwaponline.com end in
    # /<volume>/<issue>/<page>/<paperid>/<title>. A paperid that differs
    # from the one in the address is a row that mixes two articles.
    paperid_in_paper_url = function(data, context) {
      if (!all(c("paperid", "paper_url") %in% names(data))) {
        return(NULL)
      }
      in_url <- stringr::str_match(
        data$paper_url, "iwaponline\\.com/[^/]+/article/[^/]+/[^/]+/[^/]+/(\\d+)(/|$)"
      )[, 2]
      differs <- !is.na(in_url) & in_url != as.character(data$paperid)
      if (any(differs)) {
        paste0(sum(differs), " rows whose paperid differs from the one in ",
               "paper_url: ", paste(utils::head(data$paperid[differs], 5), collapse = ", "))
      }
    },
    no_list_columns = function(data, context) {
      lists <- names(data)[vapply(data, is.list, logical(1))]
      if (length(lists) > 0) paste("list columns:", paste(lists, collapse = ", "))
    },
    no_email_columns = function(data, context) {
      emails <- grep("email", names(data), ignore.case = TRUE, value = TRUE)
      if (length(emails) > 0) paste("email columns:", paste(emails, collapse = ", "))
    },
    no_inline_addresses = function(data, context) {
      columns <- columns_matching(data, "[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}")
      if (length(columns) > 0) {
        paste("email addresses inside the text of:", paste(columns, collapse = ", "))
      }
    },
    no_contact_numbers = function(data, context) {
      # Text that remove_contact_details() would still change: a phone or
      # fax number after an affiliation or inside a statement.
      columns <- intersect(
        c("first_author_affiliation", "correspondence_author_affiliation", "das"),
        names(data)
      )
      left <- columns[vapply(columns, function(column) {
        !identical(remove_contact_details(data[column])[[column]], data[[column]])
      }, logical(1))]
      if (length(left) > 0) {
        paste("phone or fax numbers inside the text of:", paste(left, collapse = ", "))
      }
    },
    no_access_tokens = function(data, context) {
      # A token, access_token or signature parameter that strip_url_tokens()
      # did not drop.
      columns <- columns_matching(data, "[?&](token|access_token|signature)[=]")
      if (length(columns) > 0) {
        paste("access tokens in URLs of:", paste(columns, collapse = ", "))
      }
    },
    no_stated_passwords = function(data, context) {
      columns <- columns_matching(data, "(?i)(password|passcode)\\s*[:=]")
      if (length(columns) > 0) {
        paste("passwords stated in the text of:", paste(columns, collapse = ", "))
      }
    },
    statement_text = function(data, context) {
      if (!all(c("has_das", "das") %in% names(data))) {
        return(NULL)
      }
      without_text <- sum(data$has_das %in% TRUE & is.na(data$das))
      if (without_text > 0) {
        paste(without_text, "articles flagged as having a data availability",
              "statement have no statement text")
      }
    },
    statement_type_levels = function(data, context) {
      # A factor with exactly these levels cannot hold another value, so
      # this rule also keeps free text out of das_type.
      if (!"das_type" %in% names(data)) {
        return(NULL)
      }
      if (!is.factor(data$das_type) ||
            !identical(levels(data$das_type), das_type_levels())) {
        paste0("das_type is not a factor with exactly the six levels, in ",
               "this order: ", paste(das_type_levels(), collapse = ", "))
      }
    },
    statement_type_description = function(data, context) {
      if (!"das_type" %in% names(data)) {
        return(NULL)
      }
      described <- context$dictionary$description[
        context$dictionary$file_name == paste0(context$name, ".rda") &
          context$dictionary$variable_name == "das_type"
      ]
      if (!identical(described, das_type_description())) {
        paste("the data dictionary does not describe das_type in the words",
              "of das_type_description()")
      }
    },
    un_country_names = function(data, context) {
      columns <- grep("affiliation_country$", names(data), value = TRUE)
      values <- unique(unlist(data[columns], use.names = FALSE))
      unknown <- setdiff(values[!is.na(values)], context$un_names)
      if (length(unknown) > 0) {
        paste("country values that are not UN names:",
              paste(utils::head(unknown, 10), collapse = ", "))
      }
    },
    no_lost_keys = function(data, context) {
      if (is.null(context$released)) {
        return(NULL)
      }
      allowed <- context$removed_keys$key[context$removed_keys$dataset == context$name]
      lost <- setdiff(
        as.character(context$released[[context$key]]),
        c(as.character(data[[context$key]]), allowed)
      )
      if (length(lost) > 0) {
        paste0(length(lost), " articles of the last release are gone and not ",
               "listed in the removed-keys sheet: ",
               paste(utils::head(lost, 5), collapse = ", "))
      }
    }
  )
}

# Validate a built dataset. Returns it unchanged when every rule holds and
# stops otherwise. `released` is the dataset as last released (NULL for a
# new dataset); it is an argument so the rule can be tested without git.
validate_dataset <- function(data, name, dictionary_file, removed_keys_file,
                             released = released_dataset(name)) {
  context <- list(
    name = name,
    key = dataset_key(name),
    dictionary = read_strict_csv(
      dictionary_file, readr::cols(.default = readr::col_character())
    ),
    removed_keys = read_strict_csv(
      removed_keys_file, readr::cols(.default = readr::col_character())
    ),
    un_names = unique(countries::country_reference_list$UN_en),
    released = released
  )
  violations <- unlist(lapply(gate_rules(), function(rule) rule(data, context)))
  if (length(violations) > 0) {
    stop(
      "Dataset '", name, "' failed validation:\n",
      paste0("- ", names(violations), ": ", violations, collapse = "\n"),
      call. = FALSE
    )
  }
  data
}
