# Contributing to CardioCurveR

This outlines how to propose a change to CardioCurveR. Read the [style
guide for
contributors](https://matcasti.github.io/CardioCurveR/articles/style-guide.html)
first: it says how the package is written and which checks hold every
function to it.

## Fixing typos

You can fix typos, spelling mistakes, or grammatical errors in the
documentation directly using the GitHub web interface, as long as the
changes are made in the *source* file. This generally means you’ll need
to edit [roxygen2
comments](https://roxygen2.r-lib.org/articles/roxygen2.html) in an `.R`,
not a `.Rd` file. You can find the `.R` file that generates the `.Rd` by
reading the comment in the first line.

## Bigger changes

If you want to make a bigger change, it’s a good idea to first file an
issue and make sure someone from the team agrees that it’s needed. If
you’ve found a bug, please file an issue that illustrates the bug with a
minimal [reprex](https://www.tidyverse.org/help/#reprex) (this will also
help you write a unit test, if needed). See our guide on [how to create
a great issue](https://code-review.tidyverse.org/issues/) for more
advice.

### Pull request process

- Fork the package and clone onto your computer. If you haven’t done
  this before, we recommend using
  `usethis::create_from_github("matcasti/CardioCurveR", fork = TRUE)`.

- Install all development dependencies with
  `devtools::install_dev_deps()`, and then make sure the package passes
  R CMD check by running `devtools::check()`. If R CMD check doesn’t
  pass cleanly, it’s a good idea to ask for help before continuing.

- Create a Git branch for your pull request (PR). We recommend using
  `usethis::pr_init("brief-description-of-change")`.

- Make your changes, commit to git, and then create a PR by running
  `usethis::pr_push()`, and following the prompts in your browser. The
  title of your PR should briefly describe the change. The body of your
  PR should contain `Fixes #issue-number`.

- For user-facing changes, add a bullet to the top of `NEWS.md`
  (i.e. just below the first header). Follow the style described in
  <https://style.tidyverse.org/news.html>.

### Code style

CardioCurveR has its own [style guide for
contributors](https://matcasti.github.io/CardioCurveR/articles/style-guide.html).
In short:

- Every exported function has a help page with `@returns`, `@seealso`,
  references with DOIs and examples that run in under five seconds.
- Every result can be printed, plotted, turned into a table
  ([`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  or a data frame) and described by
  [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md).
- Every exported function is called in the tests, and analyses people
  use on real data are reachable from
  [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md),
  the command line or the app, with an integration test for each path.
- Names are `snake_case`; code is ASCII only, with `\u` escapes for
  other characters.

`tests/testthat/test-conventions.R` checks these rules, so
`devtools::test()` tells you when something is missing.

New code otherwise follows the tidyverse [style
guide](https://style.tidyverse.org). We use
[roxygen2](https://cran.r-project.org/package=roxygen2), with [Markdown
syntax](https://cran.r-project.org/web/packages/roxygen2/vignettes/rd-formatting.html),
for documentation, and
[testthat](https://cran.r-project.org/package=testthat) for tests.

## Code of Conduct

Please note that the CardioCurveR project is released with a
[Contributor Code of
Conduct](https://matcasti.github.io/CardioCurveR/CODE_OF_CONDUCT.md). By
contributing to this project you agree to abide by its terms.
