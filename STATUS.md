# State — 2026-12-06

C00 complete. All 18 earlier implementations verified. Dot product CI 47666769273 passed Rust, Python, Ruby, Common Lisp and V on all five fixtures, but Uiua returned 14 instead of 32 for the first fixture (consistent with reading one vector once and squaring it). Changed zero-argument Read binding to a one-argument Parse function and placed independent stdin reads at the call site. Fix is pending CI. Next: verify all six, archive matched measurements, then continue C01 statistics/matrix/prime workloads. Medium effort.
