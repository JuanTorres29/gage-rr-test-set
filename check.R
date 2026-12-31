# Checks the numbers of this folder: against a new run of reference.R, and against what Minitab prints.
#
#   Rscript reference.R data > new.csv
#   Rscript check.R new.csv

new <- read.csv(commandArgs(TRUE)[1])
expected <- read.csv("expected.csv")
minitab <- read.csv("minitab-printed.csv", colClasses = "character")

# 1. The new run gives the numbers in expected.csv.
numbers <- c("variance", "contribution_pct", "std_dev", "study_variation", "study_variation_pct")
words <- setdiff(names(expected), c(numbers, "interaction_p"))
stopifnot(identical(names(new), names(expected)), identical(new[words], expected[words]),
          max(abs(as.matrix(new[numbers]) - as.matrix(expected[numbers]))) < 1e-10,
          max(abs(new$interaction_p - expected$interaction_p)) < 1e-6)
cat(nrow(expected) * length(numbers), "numbers of expected.csv agree with the new run\n")

# 2. For file 1, they are the ones that Minitab prints, to its last digit.
d <- read.csv("data/1-aiag.csv", stringsAsFactors = TRUE)
a <- summary(aov(y ~ part + operator, d))[[1]]
anova <- rbind(as.matrix(a[, 1:4]), c(sum(a[, 1]), sum(a[, 2]), NA, NA))
dimnames(anova) <- list(c("Part", "Operator", "Repeatability", "Total"), c("DF", "SS", "MS", "F"))
one <- expected[expected$file == "1-aiag.csv", ]
column <- c("Variance" = "variance", "% Contribution" = "contribution_pct", "StdDev" = "std_dev",
            "Study Variation" = "study_variation", "% Study Variation" = "study_variation_pct")

for (i in seq_len(nrow(minitab))) {
  m <- minitab[i, ]
  mine <- switch(m$table,
    "Two-way ANOVA without interaction" = anova[m$row, m$column],
    "Variance components" = one[one$source == m$row, column[[m$column]]],
    "Summary" = one$distinct_categories[1])
  decimals <- if (grepl(".", m$printed, fixed = TRUE)) nchar(sub(".*[.]", "", m$printed)) else 0
  if (sprintf("%.*f", decimals, mine) != m$printed) stop(paste(c(m, mine), collapse = " | "))
}
cat(nrow(minitab), "numbers that Minitab prints agree\n")
