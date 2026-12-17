# install.R
# Install all required packages for Data Challenge 4
install.packages("readr") # for binder

packages <- c(
  "tidyverse",
  "readxl",
  "caret",
  "knitr"
)

# Install any packages that are not already installed
installed <- packages %in% rownames(installed.packages())
if (any(!installed)) {
  install.packages(packages[!installed])
}
