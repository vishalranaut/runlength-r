\name{segment_stream}
\alias{segment_stream}
\title{Online Bayesian Segmentation of Sensor Streams}
\description{Detect changes in a scalar stream with a posterior over the age of the current segment.}
\usage{
segment_stream(x, hazard = 0.03, cap = 256, state = NULL)
}
\arguments{
  \item{x}{Numeric vector of observations in arrival order.}
  \item{hazard}{Probability of a new segment, strictly between zero and one.}
  \item{state}{Optional checkpoint from the previous call. It contains sufficient statistics and the number of observations so far.}
  \item{cap}{Positive integer number of states retained, or Inf for full recursion.}
}
\value{A list with the reset trace, discarded mass, cumulative log evidence, final posterior state table and a resumable checkpoint. Ages include the current observation.}
\details{Each observation either opens a fresh segment or extends a surviving segment, with a constant probability of reset before observing the new value.}
\examples{
set.seed(7321)
signal <- c(rep(0, 12), rep(5, 8))
fit <- segment_stream(signal, cap = 8)
which.max(fit$reset[-1]) + 1
more <- segment_stream(c(5, 5), cap = 8, state = fit$checkpoint)
more$checkpoint$seen
}
