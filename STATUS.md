# State — 2026-12-06

C00: all five implementations passed Nix CI run 47663196687 (source commit 56e49e4aaf1e7e0399b1d3a7c6618ac56ed3accd). Raw test and seven-sample benchmark reports recovered from job logs and committed in results/. CI generated flake.lock; exact lock contents still need recovery. Reports have dirty=true because lock and report files were generated in checkout. Timing is noisy, startup-inclusive, and not kernel throughput. Rust may optimize the constant workload. No broad language conclusions.

Next: recover lock from CI artifact or print it in CI, move report output outside checkout, rerun clean verification, then C01 variable-input math workloads. Medium effort is appropriate.
