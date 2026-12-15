library(runlength)
set.seed(4201)
x <- c(rnorm(500), rnorm(500, 3))
for (k in c(16, 128, Inf)) {
  tm <- system.time(y <- segment_stream(x, cap = k))
  print(c(cap = k, seconds = unname(tm[3]), max_lost = max(y$discarded), reset = y$reset[501]))
}
