# State — 2026-12-06

C00: all five implementations passed Nix CI run 47663196687. Raw test and seven-sample benchmark reports recovered from job logs and committed in results/. Second CI run 47663881295 also succeeded. Lockfile reconstructed from the exact revision, GitHub commit timestamp and Nix-reported NAR hash; not yet validated by CI. Workflow now rejects lock updates and writes reports outside checkout. First reports had dirty=true due to generated lock/report files. Timing is noisy, startup-inclusive, and Rust may optimize the constant workload.

Next: verify new CI run, persist clean reports, then C01 variable-input math workloads with shared fixtures. Medium effort.
