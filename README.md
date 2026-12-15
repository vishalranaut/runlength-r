# runlength-r

Detect changes in a scalar stream with a posterior over the age of the current segment.

Each observation either opens a fresh segment or extends a surviving segment, with a constant probability of reset before observing the new value.

![When did the signal change?](docs/example.png)

## Which observations mark a new segment?

A 1,000-point stream lost at most 0.41% of the posterior mass in any single step with 128 retained ages, compared with 2.45% at 16 ages. This metric describes one pruning step. It cannot bound later forecast error.

This result comes from the seeded synthetic benchmark on R 4.5.0. The chart uses a separate reproducible demonstration.

## Try it locally

Use R 4.2 or later with PNG graphics support. All computations use packages bundled with R. From the repository root, run the following commands.

```sh
R CMD INSTALL .
Rscript --vanilla examples/demo.R
Rscript --vanilla examples/figure.R
```

```r
library(runlength)
set.seed(7321)
signal <- c(rep(0, 12), rep(5, 8))
fit <- segment_stream(signal, cap = 8)
which.max(fit$reset[-1]) + 1
more <- segment_stream(c(5, 5), cap = 8, state = fit$checkpoint)
more$checkpoint$seen
```

A list with the reset trace, discarded mass, cumulative log evidence, final posterior state table and a resumable checkpoint. Ages include the current observation.

## API

- `segment_stream(x, hazard = 0.03, cap = 256, state = NULL)`

See [implementation notes](docs/design.md) for assumptions, costs and limitations. The [reference manual source](man/segment_stream.Rd) documents each argument.

## Verification evidence

A five-point reference integrates the marginal likelihood of all 16 segmentations. Chunked and uninterrupted runs must produce identical checkpoints at three different caps. See [property tests](tests/properties.R).

## Reproduce the checks

```sh
bash verify.sh
```

The script builds the source archive, checks it in a temporary directory, runs the example, and executes the [benchmark](benchmarks/measure.R). Numerical checks live in [tests/invariants.R](tests/invariants.R). Timings depend on the R build, hardware and system load.

Licensed under [Apache 2.0](LICENSE).
