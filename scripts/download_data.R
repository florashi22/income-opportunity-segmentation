dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

files <- c(
  "adult.data" = "https://archive.ics.uci.edu/ml/machine-learning-databases/adult/adult.data",
  "adult.test" = "https://archive.ics.uci.edu/ml/machine-learning-databases/adult/adult.test",
  "adult.names" = "https://archive.ics.uci.edu/ml/machine-learning-databases/adult/adult.names"
)

for (file_name in names(files)) {
  destination <- file.path("data/raw", file_name)
  if (file.exists(destination)) {
    message("Already downloaded: ", destination)
    next
  }

  download.file(files[[file_name]], destination, mode = "wb", quiet = FALSE)
}
