# Online Bayesian Segmentation of Sensor Streams

Each observation either opens a fresh segment or extends a surviving segment, with a constant probability of reset before observing the new value.

## Updating a segment

The initial normal inverse gamma parameters are mean zero, precision weight one, shape two and scale one. The one-step predictive density is Student t. Mix the reset density from this prior with each posterior predictive density in log space. Record the reset probability before discarding low-mass paths. The first observation always begins a segment.

Resume a stream by passing its checkpoint and the same hazard and cap. The checkpoint stores log weights so a continuation avoids rounding through probabilities. The state table retains the most probable ages. Discarded mass is measured at each step and is not a bound on future error. Without pruning, time is quadratic. A fixed cap bounds working memory apart from the output trace. Extreme magnitudes can overflow the scale update.
