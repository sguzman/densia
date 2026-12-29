import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from vulkan_lab import preview_png


class ShaderTests(unittest.TestCase):
    def test_preview_png(self):
        ppm = b"P6\n2 1\n255\n" + bytes([1, 2, 3, 4, 5, 6])
        png = preview_png(ppm)
        self.assertEqual(png[:8], b"\x89PNG\r\n\x1a\n")
        chunks = {}
        i = 8
        while i < len(png):
            size = struct.unpack(">I", png[i:i+4])[0]
            kind, data = png[i+4:i+8], png[i+8:i+8+size]
            self.assertEqual(struct.unpack(">I", png[i+8+size:i+12+size])[0], zlib.crc32(kind+data) & 0xffffffff)
            chunks[kind] = data
            i += size+12
        self.assertEqual(struct.unpack(">II", chunks[b"IHDR"][:8]), (2, 1))
        self.assertEqual(zlib.decompress(chunks[b"IDAT"]), b"\0"+bytes([1, 2, 3, 4, 5, 6]))

    @unittest.skipUnless(shutil.which("gcc"), "requires gcc")
    def test_reference_checksums(self):
        with tempfile.TemporaryDirectory() as tmp:
            binary = Path(tmp)/"shader-ref"
            subprocess.run(["gcc", "-O2", "-std=c11", "-Wall", "-Wextra", "-Werror",
                            str(ROOT/"vulkan/shader_ref.c"), "-o", str(binary)], check=True)
            for workload, size, expected in (("scene", 32, "243398ceb29fe38b"),
                                             ("scene", 64, "bd29b39a07be56b8"),
                                             ("fractal", 32, "cb2628ab4e35b747"),
                                             ("fractal", 64, "f34ea9227f101f75")):
                got = subprocess.check_output([binary, str(size), workload], text=True).strip()
                self.assertEqual(got, expected)


if __name__ == "__main__":
    unittest.main()
