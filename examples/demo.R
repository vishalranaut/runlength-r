library(runlength)
set.seed(7321)
signal <- c(rep(0, 12), rep(5, 8))
fit <- segment_stream(signal, cap = 8)
which.max(fit$reset[-1]) + 1
more <- segment_stream(c(5, 5), cap = 8, state = fit$checkpoint)
more$checkpoint$seen
