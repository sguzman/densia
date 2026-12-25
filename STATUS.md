# State — 2026-12-25

C04 is complete. C05.01 polynomial algebra, C05.02 software renderer, C05.03 fluid simulator and C05.04 expression compiler passed all six pinned toolchains. The [compiler calibration](https://github.com/sguzman/densia/actions/runs/51803910349) passed 174 implementations across 29 projects. Compiler reports retain nine fixture groups and seven samples per benchmark case in results/.

C05.05 turn-based roguelike encounter passed all nine fixtures in all six pinned toolchains in [CI](https://github.com/sguzman/densia/actions/runs/51806912566). The run covered 180 implementations across 30 projects. Its scoped [test](results/c05-roguelike-test.json) and [benchmark](results/c05-roguelike-benchmark.json) reports are retained.

C05.06 transactional database session passed all ten fixtures in all six pinned toolchains in [focused CI](https://github.com/sguzman/densia/actions/runs/51812562622). The [test](results/c05-database-server-test.json) and [benchmark](results/c05-database-server-benchmark.json) reports are retained. This experiment models one session over standard I/O; network transport and persistence are outside its scope.

C05.07 fixed-point causal transformer inference passed all ten fixtures in six pinned toolchains in [CI](https://github.com/sguzman/densia/actions/runs/51818055801). The [test](results/c05-transformer-inference-test.json) and [benchmark](results/c05-transformer-inference-benchmark.json) reports are retained. C05.07 is complete. No human action is needed.

C05.08 filtered join and grouped query engine passed all ten fixtures in six pinned toolchains in [CI](https://github.com/sguzman/densia/actions/runs/51819588200). The [test](results/c05-query-engine-test.json) and [benchmark](results/c05-query-engine-benchmark.json) reports are retained. C06 is complete locally. The [offline browser](results/browser.html) and [cross-domain analysis](results/c06-cross-domain.md) cover 198 implementation records from selected clean reports. Five dirty or unknown reports were excluded. Regenerate with `python3 tools/results_browser.py` and verify with `--check` and `python3 -m unittest discover -s tests -v`. CI verification is pending.
