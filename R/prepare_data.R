prepare_adult_income_data <- function(raw_dir = "data/raw") {
  train_path <- file.path(raw_dir, "adult.data")
  test_path <- file.path(raw_dir, "adult.test")

  if (!file.exists(train_path) || !file.exists(test_path)) {
    stop(
      "Missing raw Adult dataset files. Run `Rscript scripts/download_data.R` first.",
      call. = FALSE
    )
  }

  columns <- c(
    "age", "workclass", "census_weight", "education", "education_num",
    "marital_status", "occupation", "relationship", "race", "sex",
    "capital_gain", "capital_loss", "hours_per_week", "native_country",
    "income"
  )

  train_raw <- read.csv(
    train_path,
    header = FALSE,
    na.strings = c(" ?", "?"),
    stringsAsFactors = FALSE
  )

  test_raw <- read.csv(
    test_path,
    header = FALSE,
    skip = 1,
    na.strings = c(" ?", "?"),
    stringsAsFactors = FALSE
  )

  names(train_raw) <- columns
  names(test_raw) <- columns
  test_raw$income <- sub("\\.$", "", test_raw$income)

  adult <- rbind(train_raw, test_raw)

  adult[] <- lapply(adult, function(x) {
    if (is.character(x)) trimws(x) else x
  })

  adult$workclass[is.na(adult$workclass)] <- "Unknown"
  adult$occupation[is.na(adult$occupation)] <- "Unknown"
  adult$native_country[is.na(adult$native_country)] <- "Unknown"

  adult$income_flag <- as.integer(adult$income == ">50K")
  adult$sex <- factor(adult$sex)
  adult$capital_gain_log <- log1p(adult$capital_gain)
  adult$capital_loss_log <- log1p(adult$capital_loss)

  adult$country_group <- "Other"
  adult$country_group[adult$native_country == "United-States"] <- "US"
  adult$country_group[adult$native_country %in% c(
    "England", "Germany", "Italy", "Poland", "Portugal", "France",
    "Yugoslavia", "Scotland", "Greece", "Ireland", "Hungary",
    "Holand-Netherlands"
  )] <- "Europe"
  adult$country_group[adult$native_country %in% c(
    "India", "Iran", "Philippines", "Cambodia", "Thailand", "Laos",
    "Taiwan", "China", "Japan", "Vietnam", "Hong", "Hong-Kong",
    "South", "South-Korea"
  )] <- "Asia"
  adult$country_group[adult$native_country %in% c(
    "Mexico", "Puerto-Rico", "Honduras", "Jamaica", "Cuba",
    "Dominican-Republic", "El-Salvador", "Guatemala", "Haiti",
    "Nicaragua", "Trinadad&Tobago", "Ecuador", "Peru", "Columbia"
  )] <- "LatinAmerica"
  adult$country_group[adult$native_country %in% c(
    "Canada", "Outlying-US(Guam-USVI-etc)"
  )] <- "NorthAmerica"
  adult$country_group[adult$native_country == "Unknown"] <- "Unknown"

  adult$income <- NULL
  adult$census_weight <- NULL
  adult$education <- NULL
  adult$native_country <- NULL
  adult$capital_gain <- NULL
  adult$capital_loss <- NULL

  factor_cols <- c(
    "workclass", "marital_status", "occupation", "relationship",
    "race", "sex", "country_group"
  )
  adult[factor_cols] <- lapply(adult[factor_cols], factor)

  adult
}

make_model_matrix <- function(train_data, test_data) {
  x_train <- model.matrix(income_flag ~ . - 1, data = train_data)
  x_test <- model.matrix(income_flag ~ . - 1, data = test_data)
  y_train <- train_data$income_flag
  y_test <- test_data$income_flag

  all_cols <- union(colnames(x_train), colnames(x_test))

  add_missing_cols <- function(mat, all_cols) {
    missing_cols <- setdiff(all_cols, colnames(mat))
    if (length(missing_cols) > 0) {
      zero_block <- matrix(0, nrow = nrow(mat), ncol = length(missing_cols))
      colnames(zero_block) <- missing_cols
      mat <- cbind(mat, zero_block)
    }
    mat[, all_cols, drop = FALSE]
  }

  x_train <- add_missing_cols(x_train, all_cols)
  x_test <- add_missing_cols(x_test, all_cols)

  train_means <- apply(x_train, 2, mean)
  train_sds <- apply(x_train, 2, sd)
  train_sds[train_sds == 0] <- 1

  list(
    x_train = as.matrix(scale(x_train, center = train_means, scale = train_sds)),
    x_test = as.matrix(scale(x_test, center = train_means, scale = train_sds)),
    y_train = y_train,
    y_test = y_test
  )
}
