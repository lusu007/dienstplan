import importlib.util
from pathlib import Path
import struct
import sys
import tempfile
import unittest
import zipfile

SCRIPT = Path(__file__).parents[1] / "verify_android_release.py"
sys.path.insert(0, str(SCRIPT.parent))
spec = importlib.util.spec_from_file_location("verify_android_release", SCRIPT)
verify = importlib.util.module_from_spec(spec)
if SCRIPT.exists():
    spec.loader.exec_module(verify)


def elf64(alignment=16384, machine=183):
    data = bytearray(120)
    data[:6] = b"\x7fELF\x02\x01"
    struct.pack_into("<H", data, 18, machine)
    struct.pack_into("<Q", data, 32, 64)
    struct.pack_into("<HH", data, 54, 56, 1)
    struct.pack_into("<I", data, 64, 1)
    struct.pack_into("<Q", data, 112, alignment)
    return bytes(data)


class ReleaseVerificationTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def package(
        self, *, alignment=16384, aligned_zip=True, include_dex=True, extra_library=None
    ):
        path = self.root / "release.apk"
        with zipfile.ZipFile(path, "w") as package:
            if include_dex:
                package.writestr("classes.dex", b"dex\n035\0" + bytes(104))
            for abi, machine in [("arm64-v8a", 183), ("x86_64", 62)]:
                libraries = ["libapp.so", "libflutter.so"]
                if extra_library:
                    libraries.append(extra_library)
                for name in libraries:
                    info = zipfile.ZipInfo(f"lib/{abi}/{name}")
                    if aligned_zip:
                        # Valid ZIP extra field pads each uncompressed library to 16 KB.
                        offset = package.fp.tell() + 30 + len(info.filename.encode())
                        padding = (-offset) % 16384
                        if padding < 4:
                            padding += 16384
                        info.extra = struct.pack("<HH", 0xCAFE, padding - 4) + bytes(
                            padding - 4
                        )
                    package.writestr(info, elf64(alignment, machine))
        return path

    def test_accepts_aligned_native_libraries_and_reports_dex_bytes(self):
        result = verify.inspect_package(self.package())
        self.assertEqual(result["dex_bytes"], 112)
        self.assertEqual(result["native_64bit_libraries"], 4)

    def test_rejects_a_four_kb_elf_even_in_an_aligned_zip(self):
        with self.assertRaisesRegex(ValueError, "ELF.*16 KB"):
            verify.inspect_package(self.package(alignment=4096))

    def test_rejects_an_unaligned_zip_even_with_good_elf(self):
        with self.assertRaisesRegex(ValueError, "ZIP.*16 KB"):
            verify.inspect_package(self.package(aligned_zip=False))

    def test_checks_every_native_library_not_only_flutter(self):
        path = self.package(extra_library="libplugin.so")
        # Replace the plugin ELF without changing the positive case's ZIP layout.
        with zipfile.ZipFile(path) as source:
            entries = [(entry, source.read(entry)) for entry in source.infolist()]
        with zipfile.ZipFile(path, "w") as target:
            for entry, content in entries:
                if entry.filename == "lib/arm64-v8a/libplugin.so":
                    content = elf64(4096)
                target.writestr(entry, content)
        with self.assertRaisesRegex(ValueError, "ELF.*16 KB"):
            verify.inspect_package(path)

    def test_rejects_missing_dex(self):
        with self.assertRaisesRegex(ValueError, "DEX"):
            verify.inspect_package(self.package(include_dex=False))

    def test_rejects_dex_regression_above_the_configured_budget(self):
        with self.assertRaisesRegex(ValueError, "DEX.*budget"):
            verify.inspect_package(self.package(), max_dex_bytes=111)

    def test_checks_every_elf_load_segment(self):
        data = bytearray(elf64()) + bytearray(56)
        struct.pack_into("<H", data, 56, 2)
        struct.pack_into("<I", data, 120, 1)
        struct.pack_into("<Q", data, 168, 4096)
        with self.assertRaisesRegex(ValueError, "ELF.*16 KB"):
            verify.verify_elf(data, "lib/arm64-v8a/libplugin.so")

    def test_rejects_incongruent_elf_load_addresses(self):
        data = bytearray(elf64())
        struct.pack_into("<Q", data, 72, 1)
        with self.assertRaisesRegex(ValueError, "ELF.*16 KB"):
            verify.verify_elf(data, "lib/arm64-v8a/libplugin.so")

    def test_rejects_malformed_elf(self):
        with self.assertRaisesRegex(ValueError, "ELF"):
            verify.verify_elf(b"not an ELF", "lib/arm64-v8a/libplugin.so")

    def test_rejects_dontoptimize_in_effective_r8_configuration(self):
        mapping = self.root / "mapping"
        mapping.mkdir()
        (mapping / "mapping.txt").write_text("# compiler: R8\nexample.Original -> a:\n")
        (mapping / "configuration.txt").write_text("-dontoptimize\n")
        (mapping / "resources.txt").write_text("resource shrinking report")
        with self.assertRaisesRegex(ValueError, "dontoptimize"):
            verify.verify_r8(mapping)

    def test_rejects_non_r8_or_unobfuscated_mapping(self):
        mapping = self.root / "mapping"
        mapping.mkdir()
        (mapping / "mapping.txt").write_text("example.Original -> example.Original:\n")
        (mapping / "configuration.txt").write_text("-keep public class example.Main\n")
        (mapping / "resources.txt").write_text("resource shrinking report")
        with self.assertRaisesRegex(ValueError, "R8"):
            verify.verify_r8(mapping)


if __name__ == "__main__":
    unittest.main()
