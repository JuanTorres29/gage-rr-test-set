# What each file should give, from ss.rr() of the R package SixSigma, and again from the mean squares of base R.
#
#   Rscript reference.R data > expected.csv
#
# It stops if the two ways differ by more than 1e-12.

library(SixSigma)

LIMIT <- 0.05   # the interaction leaves the model when its p-value is not below this

folder <- commandArgs(TRUE)[1]
out <- NULL

for (file in sort(list.files(folder, pattern = "^[1-9].*csv$"))) {
  d <- read.csv(file.path(folder, file), stringsAsFactors = TRUE)

  # 1. SixSigma. ss.rr() also prints its tables, and here only the numbers are kept.
  sink(tempfile())
  s <- ss.rr(var = y, part = part, appr = operator, data = d, alphaLim = LIMIT, print_plot = FALSE)
  sink()
  v <- s$varComp[, 1]
  names(v) <- trimws(rownames(s$varComp))
  stays <- "part:operator" %in% names(v)
  names(v)[names(v) == "part:operator"] <- "Part by operator"
  names(v)[names(v) == "operator"] <- "Operator"

  # 2. Base R: each component is a difference between two mean squares.
  parts <- nlevels(d$part)
  operators <- nlevels(d$operator)
  repeats <- nrow(d) / (parts * operators)
  full <- summary(aov(y ~ part * operator, d))[[1]]
  used <- if (stays) full else summary(aov(y ~ part + operator, d))[[1]]
  ms <- unname(used[, 3])
  error <- ms[length(ms)]
  below <- if (stays) ms[3] else error
  b <- c("Repeatability" = error,
         "Operator" = (ms[2] - below) / (parts * repeats),
         "Part by operator" = if (stays) (ms[3] - error) / repeats else NA,
         "Part-To-Part" = (ms[1] - below) / (operators * repeats))
  b[!is.na(b) & b < 0] <- 0
  b <- b[!is.na(b)]
  b["Reproducibility"] <- sum(b[names(b) %in% c("Operator", "Part by operator")])
  b["Total Gage R&R"] <- b["Repeatability"] + b["Reproducibility"]
  b["Total Variation"] <- b["Total Gage R&R"] + b["Part-To-Part"]
  stopifnot(setequal(names(b), names(v)), max(abs(b[names(v)] - v)) < 1e-12, stays == (full[3, 5] < LIMIT))

  total <- v["Total Variation"]
  out <- rbind(out, data.frame(
    file, source = names(v), variance = v, contribution_pct = 100 * v / total, std_dev = sqrt(v),
    study_variation = 6 * sqrt(v), study_variation_pct = 100 * sqrt(v / total),
    interaction_p = full[3, 5], interaction = if (stays) "stays" else "leaves", distinct_categories = s$ncat))
}

for (k in 3:7) out[[k]] <- sprintf("%.12f", out[[k]])
out$interaction_p <- sprintf("%.6f", out$interaction_p)
write.csv(out, row.names = FALSE, quote = FALSE)
