# State — 2026-12-06

C00 bootstrap committed and default branch readback verified. Pinned nixpkgs revision contains Uiua. Source counts verified for five implementations in results/calibration-source.json. Python and Ruby source copies from readback returned the correct value in a local non-Nix smoke test. Rust, Uiua and SBCL not executed locally because those toolchains and Nix are absent. No matched benchmark results yet.

Next:
1. Check Calibration workflow for lock generation, all-five validation and seven-sample benchmark. If workflow does not start or fails, diagnose and use local Nix QA as fallback.
2. Retrieve and commit the generated flake.lock, verify the Nix environment and preserve raw measurements (do not conflate dirty and clean tree runs).
3. Complete C00 once verified, then iterate C01 in medium effort. Bootstrap architecture is now established, so medium is suitable for routine verification and fixes.

Starter fixed-size workload is only calibration. No subsequent campaign is complete.
