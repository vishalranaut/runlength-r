library(runlength)
set.seed(2607)
destination <- commandArgs(trailingOnly = TRUE)
file <- if (length(destination)) destination[1] else "docs/example.png"
png(file, width = 1440, height = 720, res = 144, bg = "#FAFBF9")
ink <- "#152E43"
teal <- "#087D77"
rust <- "#C84B27"
gold <- "#E2B040"
muted <- "#536878"
fog <- "#DDE7E8"
par(family = "sans", fg = ink, col = ink, col.lab = muted, col.axis = muted,
    mar = c(4.1, 4.8, 4.8, 1.6), las = 1, mgp = c(2.7, .65, 0), tcl = 0)
heading <- function(title, subtitle) {
  mtext(title, side = 3, line = 2.58, adj = 0, cex = 1.32, font = 2, col = ink)
  mtext(subtitle, side = 3, line = 1.06, adj = 0, cex = .91, col = muted)
}
canvas <- function(x, y, xlab, ylab, ticks = TRUE) {
  plot(x, y, type = "n", axes = FALSE, xlab = "", ylab = "")
  abline(h = axTicks(2), col = fog)
  if (ticks) axis(1)
  axis(2)
  mtext(xlab, 1, line = 2.4, cex = .94, col = muted)
  mtext(ylab, 2, line = 3.3, cex = .94, col = muted, las = 0)
}

x <- rnorm(200, rep(c(0, 3, -2), c(60, 80, 60)), .6)
fit <- segment_stream(x, hazard = .02, cap = 128)
i <- 2:length(x)
canvas(range(i), c(0, 1), "Observation", "Reset probability")
heading("When did the signal change?", "Posterior probability after initialization. Dashed lines mark the two planted shifts.")
abline(v = c(61, 141), col = rust, lty = 2, lwd = 2)
lines(i, fit$reset[i], col = teal, lwd = 2.3)
idx <- i[fit$reset[i] > .5]
points(idx, fit$reset[idx], pch = 21, col = ink, bg = gold, cex = 1.2)
invisible(dev.off())
