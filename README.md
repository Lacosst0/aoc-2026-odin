# [Advent Of Code](https://adventofcode.com/) 2026 with [Odin language](https://odin-lang.org/) (days 1-8)

This repo also has a small [xmake](https://xmake.io/) helper script to generate and run days.

Solutions are 100% suboptimal but all under a `100ms` runtime

### Usage:

```
xmake day <action> [day] [input]

xmake day generate 5         create days/5.odin from templates/day.odin
xmake day run 5              build and run on inputs/5.txt (both parts)
xmake day run 5 other.txt    run on another input file
xmake day test 5             build and run on inputs/5_test.txt
```
