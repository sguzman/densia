#!/usr/bin/env python3
"""Check Blood compiler diagnostics without executing network or I/O operations."""
import subprocess
import tempfile
from pathlib import Path

PACKAGE = """Package {
    name: "contracts"
    src: "src"
    entry: "contracts.main"
}
"""
CASES = {
    "live_view": (
        """pub fn main() {
    let bytes = std.bytes.Bytes.new()
    let view = bytes.view_of()
    bytes.push_str("x")
    let _n = view.len()
}""",
        """pub fn main() {
    let bytes = std.bytes.Bytes.new()
    let view = bytes.view_of()
    let _n = view.len()
    bytes.push_str("x")
}""",
    ),
    "service_wiring": (
        'pub fn main() { std.sys.Stdio.write_out("hello") }',
        'pub fn main() needs { std.sys.Stdio } fails { std.sys.IoError } { std.sys.Stdio.write_out("hello")? }',
    ),
    "unhandled_failure": (
        'pub fn main() needs { std.sys.Stdio } { std.sys.Stdio.write_out("hello")? }',
        'pub fn main() needs { std.sys.Stdio } fails { std.sys.IoError } { std.sys.Stdio.write_out("hello")? }',
    ),
    "linear_not_consumed": (
        """pub fn main() needs { std.sys.Net } fails { std.sys.IoError } {
    let _fd = std.sys.Net.connect(std.sys.SocketAddr.localhost(80u16), .None)?
}""",
        """pub fn main() needs { std.sys.Net } fails { std.sys.IoError } {
    let fd = std.sys.Net.connect(std.sys.SocketAddr.localhost(80u16), .None)?
    std.sys.Net.close_quiet(move fd)
}""",
    ),
}


def main():
    with tempfile.TemporaryDirectory(prefix="densia-blood-contracts-") as tmp:
        root = Path(tmp)
        (root / "src").mkdir()
        (root / "package.blood").write_text(PACKAGE)
        for diagnostic, (invalid, valid) in CASES.items():
            for source, expected in ((invalid, diagnostic), (valid, None)):
                (root / "src/main.blood").write_text("namespace contracts\n" + source + "\n")
                result = subprocess.run(["blood", "check", "--no-color"], cwd=root,
                                        capture_output=True, text=True, timeout=60)
                output = result.stdout + result.stderr
                if expected:
                    if result.returncode == 0 or f"rejected {expected}:" not in output:
                        raise AssertionError(f"Expected {expected}, got {result.returncode}: {output}")
                elif result.returncode != 0:
                    raise AssertionError(f"Valid {diagnostic} rejected: {output}")
            print(f"Passed {diagnostic} rejection and accepted counterpart")


if __name__ == "__main__":
    main()
