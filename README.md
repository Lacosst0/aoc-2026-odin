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

### Why stop?

You can create a PR and I will add your solutions. 

I won't continue this repo because one of the maintainers (`Kelimion`) doesn't disclose AI usage in code (proof: see branch name in `#8244` Odin repo).

I don't like how heavily AI is used to build programming languages. [Roc](https://github.com/roc-lang/roc) is the clearest example of where that goes. \
I don't care if you review and merge PRs from AI agents. Just disclose it. \
My main issue is `Kelimion` (one of main contributors) with ~250k lines changed and ~600 commits in November. \
I don't care about 1 line AI changes. Just disclose it.

*I guess someone doesn't get the `Joy of Programming` from Odin.*
