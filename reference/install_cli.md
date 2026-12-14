# Put the `cardiocurver` command on your path

Copies a small launcher script into a folder of your choice so that
`cardiocurver` can be typed in any terminal. On Windows it writes
`cardiocurver.cmd`. The folder must be on your `PATH`.

## Usage

``` r
install_cli(dir, overwrite = FALSE)
```

## Arguments

- dir:

  Folder for the launcher, for example `"~/.local/bin"` on Linux and
  macOS.

- overwrite:

  Replace an existing launcher.

## Value

The path of the launcher, invisibly.

## See also

[`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md).

## Examples

``` r
if (FALSE) { # \dontrun{
install_cli("~/.local/bin")
# then, in a terminal:  cardiocurver help
} # }
```
