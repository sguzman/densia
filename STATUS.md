# State — 2026-12-06

C04.01 ray tracer: five languages verified. Uiua passes background, single sphere and asymmetric overlap in CI 47705896930; exact depth tie chose second sphere (100 instead of 50). Input accumulation likely prepended each row, reversing scene order. Swapped join operands to preserve input order; candidate pending CI. 113/114 verified. Next verify tie and large fixtures, archive final results, then N-body. Medium effort.
