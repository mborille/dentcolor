# dentcolor

Color science for restorative and esthetic dentistry, in R.

dentcolor tells you how far apart two tooth, ceramic or composite colors are,
and whether anyone would notice. Colors go in as CIELAB coordinates, from a
spectrophotometer or from any source you trust.

## Installation

```r
# install.packages("remotes")
remotes::install_github("mborille/dentcolor", subdir = "r")
```

## Use

The numbers below are made up.

```r
library(dentcolor)

tooth <- c(74.0, 2.0, 18.0)   # L*, a*, b*
tab <- c(75.2, 1.9, 16.8)

d <- ciede2000(tooth, tab)
d
#> [1] 1.109134
classify_difference(d)
#> [1] acceptable
#> Levels: imperceptible < acceptable < unacceptable
```

Rank your own shade table by distance to the tooth:

```r
shades <- data.frame(
  name = c("tab 1", "tab 2", "tab 3"),
  L = c(78.0, 73.0, 67.5),
  a = c(0.5, 2.8, 4.0),
  b = c(15.0, 21.0, 24.5)
)
nearest_shade(tooth, shades)
#>    name    L   a    b delta_e00        class
#> 1 tab 2 73.0 2.8 21.0  1.875346 unacceptable
#> 2 tab 1 78.0 0.5 15.0  3.748495 unacceptable
#> 3 tab 3 67.5 4.0 24.5  6.174621 unacceptable
```

The first shade is the closest one. Here it still isn't a good match.

Measure how much whiter a tooth became after bleaching:

```r
before <- whiteness_index(c(72, 2.5, 19))
after <- whiteness_index(c(76, 1.2, 14))
after - before
#> [1] 10.5652
```

Half of the observers notice a difference of 0.72. That value, and the ones for
color and translucency, are in `dental_thresholds()`, with their sources.

There are also functions for the translucency parameter and for converting
between CIELAB, XYZ and sRGB. See `help(package = "dentcolor")`.

## What it does not do

The package ships no coordinates of any commercial shade guide. They change with
the batch, the instrument, the measuring geometry and the backing. Measure your
own tabs or use a source that you can cite.

It does not replace a spectrophotometer, and the thresholds are quality-control
references obtained under controlled viewing conditions, not clinical rules.

## Checks

`ciede2000()` reproduces the 34 test pairs of Sharma, Wu and Dalal (2005) and
agrees with the Python version of this library on 50,000 random pairs to within
1e-12.

## Other versions

The same library exists in Python and JavaScript:
<https://github.com/mborille/dentcolor>. It feeds this color simulator (in
Portuguese): <https://www.lentedecontatodental.poa.br/simulador-de-cor/>.

## Author

Marcelo Barboza Borille, dentist in Porto Alegre, Brazil.
[ORCID 0009-0000-5422-207X](https://orcid.org/0009-0000-5422-207X). MIT license.
