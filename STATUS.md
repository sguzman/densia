# State — 2026-12-07

C04.03: five interpreters verified; existing regression suite passes. Uiua arithmetic, comparisons and lazy if verified (19 fixtures at 3411e72). Boxed environment representation verified at 8091a2e (CI 47852413854, job 146744290543, actual diff passed). Added first-match lookup probes for shadowed x and distinct y; pending CI. Existing evaluator preserved. Experimental probes use continue-on-error; inspect detailed logs.

Next: verify lookup, generalize to dynamic symbol names, thread environment through recursive evaluator and implement let, fn/call, stdin loop, shared fixtures, registration and benchmarks. No host eval or spec reductions. No human action.
