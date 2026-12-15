library(runlength)
set.seed(101)

# Chunk boundaries must not change a posterior, even with pruning.
x <- rnorm(70, c(rep(0, 40), rep(2, 30)))
for (cap in c(1, 4, Inf)) {
  full <- segment_stream(x, cap = cap)
  state <- NULL
  trace <- numeric()
  for (chunk in split(x, ceiling(seq_along(x) / 7))) {
    part <- segment_stream(chunk, cap = cap, state = state)
    state <- part$checkpoint
    trace <- c(trace, part$reset)
  }
  stopifnot(identical(state, full$checkpoint), identical(trace, full$reset),
            all(trace >= 0), all(trace <= 1 + 1e-14))
}
