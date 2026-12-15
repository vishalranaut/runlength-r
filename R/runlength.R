segment_stream <- function(x, hazard = 0.03, cap = 256, state = NULL) {
  stopifnot(is.numeric(x), length(x) > 0, is.null(dim(x)), all(is.finite(x)),
            length(hazard) == 1, hazard > 0, hazard < 1,
            length(cap) == 1, cap >= 1, cap == floor(cap))
  reset <- discarded <- numeric(length(x))
  log_evidence <- 0
  age <- mu <- k <- a <- b <- lp <- numeric()
  seen <- 0
  if (!is.null(state)) {
    stopifnot(inherits(state, "segment_checkpoint"), state$hazard == hazard,
              state$cap == cap, state$seen > 0)
    age <- state$age
    k <- state$k
    a <- state$a
    b <- state$b
    mu <- state$mu
    lp <- state$lp
    seen <- state$seen
    log_evidence <- state$log_evidence
  }
  for (i in seq_along(x)) {
    # The reset path integrates out all parents before scoring the new point.
    prior <- if (i == 1 && seen == 0) 0 else c(log(hazard), lp + log1p(-hazard))
    mu <- c(0, mu)
    k <- c(1, k)
    a <- c(2, a)
    b <- c(1, b)
    age <- c(1, age + 1)
    scale <- sqrt(b * (k + 1) / (a * k))
    d <- x[i] - mu
    w <- prior + dt(d / scale, 2 * a, log = TRUE) - log(scale)
    z <- max(w) + log(sum(exp(w - max(w))))
    reset[i] <- exp(w[1] - z)
    log_evidence <- log_evidence + z
    keep <- if (length(w) > cap) order(w, decreasing = TRUE)[seq_len(cap)] else seq_along(w)
    mass <- sum(exp(w[keep] - z))
    discarded[i] <- max(0, 1 - mass)
    lp <- w[keep] - z - log(mass)
    b <- (b + k * d^2 / (2 * (k + 1)))[keep]
    mu <- (mu + d / (k + 1))[keep]
    a <- a[keep] + 0.5
    k <- k[keep] + 1
    age <- age[keep]
  }
  checkpoint <- structure(list(age = age, k = k, mu = mu, a = a, b = b, lp = lp,
                               hazard = hazard, cap = cap, seen = seen + length(x),
                               log_evidence = log_evidence), class = "segment_checkpoint")
  list(checkpoint = checkpoint, reset = reset, discarded = discarded, log_evidence = log_evidence,
       states = data.frame(age, probability = exp(lp), mu, k, a, b))
}
