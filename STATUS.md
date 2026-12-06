# State — 2026-12-06

C00 complete. C01 dot product verified in CI 47667119840. Variance CI 47671746628 passed Rust, Python, Ruby, Common Lisp and V on all five fixtures; Uiua passed singleton and constant but returned -56 instead of 56 on signed fixture. Swapped fork branches to correct subtraction operand order; fix pending CI. Next verify all six, archive matched results, then matrix/prime workloads. Medium effort. Startup-inclusive timings are noisy.
