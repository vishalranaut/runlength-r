library(runlength)
set.seed(721)
# Independent marginal likelihood integrated over all possible partitions.
x <- c(0.1, -0.4, 1, 3, 3.1)
h <- 0.15
marginal <- function(y) {
  n <- length(y)
  b <- 1 + (sum(y^2) - sum(y)^2 / (1 + n)) / 2
  gamma(2 + n / 2) / ((2 * pi)^(n / 2) * sqrt(1 + n) * b^(2 + n / 2))
}
parts <- as.matrix(expand.grid(rep(list(0:1), length(x) - 1)))
weights <- apply(parts, 1, function(v) {
  groups <- split(x, cumsum(c(1, v)))
  prod(vapply(groups, marginal, 0)) * h^sum(v) * (1 - h)^sum(1 - v)
})
ans <- segment_stream(x, h, Inf)
stopifnot(abs(log(sum(weights)) - ans$log_evidence) < 1e-10,
          abs(sum(weights * parts[, 4]) / sum(weights) - ans$reset[5]) < 1e-10)
small <- segment_stream(x, h, 2)
part <- segment_stream(x[1:2], h, 2)
resumed <- segment_stream(x[3:5], h, 2, part$checkpoint)
stopifnot(identical(resumed$checkpoint, small$checkpoint),
          identical(c(part$reset, resumed$reset), small$reset),
          inherits(try(segment_stream(1, h, 4, part$checkpoint), silent = TRUE), "try-error"))
stopifnot(nrow(small$states) == 2, max(small$discarded) > 0,
          abs(sum(small$states$probability) - 1) < 1e-10,
          segment_stream(1)$reset == 1, inherits(try(segment_stream(NA_real_), silent = TRUE), "try-error"))

saved <- segment_stream(c(1, 3, 2), hazard = 0.2, cap = 2)$checkpoint
wrong_hazard <- try(segment_stream(4, 0.1, 2, saved), silent = TRUE)
wrong_cap <- try(segment_stream(4, 0.2, 3, saved), silent = TRUE)
stopifnot(inherits(wrong_hazard, "try-error"), inherits(wrong_cap, "try-error"),
          identical(segment_stream(4, 0.2, 2, saved)$checkpoint,
                    segment_stream(c(1, 3, 2, 4), 0.2, 2)$checkpoint))
