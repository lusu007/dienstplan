import importlib.util
import json
import shutil
from pathlib import Path
import tempfile
import unittest
import zipfile


SCRIPT = Path(__file__).parents[1] / "archive_android_symbols.py"
spec = importlib.util.spec_from_file_location("archive_android_symbols", SCRIPT)
archive = importlib.util.module_from_spec(spec)
if SCRIPT.exists():
    spec.loader.exec_module(archive)


class ArchiveSymbolsTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.mapping = self.root / "mapping"
        self.mapping.mkdir()
        (self.mapping / "mapping.txt").write_text("example.Original -> a:\n")
        self.uuid = "60f122d7-93da-3645-9b66-5775452dff84"
        self.properties = self.root / "sentry-proguard-uuid.properties"
        self.properties.write_text(f"io.sentry.ProguardUuids={self.uuid}\n")
        self.native = self.root / "native-debug-symbols.zip"
        self.native.write_bytes(b"native symbols")

    def package(self, suffix="aab", mapping=None, uuid=None):
        path = self.root / f"app.{suffix}"
        with zipfile.ZipFile(path, "w") as package:
            prefix = "base/" if suffix == "aab" else ""
            package.writestr(
                prefix + "assets/sentry-debug-meta.properties",
                f"io.sentry.ProguardUuids={uuid or self.uuid}\n",
            )
            if suffix == "aab":
                package.writestr(
                    "BUNDLE-METADATA/com.android.tools.build.debugsymbols/arm64-v8a/libapp.so.sym",
                    b"bundle native symbols",
                )
                package.writestr(
                    archive.BUNDLE_MAPPING,
                    mapping or (self.mapping / "mapping.txt").read_bytes(),
                )
        return path

    def save(self, package):
        return archive.archive_symbols(
            package,
            self.mapping,
            self.properties,
            self.native,
            self.root / "snapshot",
            "revision123",
            "0.21.0",
            "42",
        )

    def test_r8_header_id_matches_the_pinned_sentry_plugin(self):
        mapping = (
            b"# pg_map_hash: SHA-256 "
            b"031ef162756a5707da010359965843d8f681e65526d3fda856be668039047fea\n"
            b"example.Original -> a:\n"
        )
        self.assertEqual(
            archive.id_for_mapping(mapping), "97fa73c9-0385-38a4-a01d-7d3c6602a20e"
        )

    def test_saves_mapping_and_artifact_identity_for_each_format(self):
        for suffix in ["apk", "aab"]:
            with self.subTest(suffix=suffix):
                output = self.root / "snapshot"
                if output.exists():
                    shutil.rmtree(output)
                package = self.package(suffix)
                self.save(package)
                metadata = json.loads((output / "metadata.json").read_text())
                self.assertEqual(metadata["revision"], "revision123")
                self.assertEqual(metadata["release"], "io.scelus.dienstplan@0.21.0+42")
                self.assertEqual(metadata["proguard_uuid"], self.uuid)
                self.assertEqual(metadata["artifact_sha256"], archive.sha256(package))
                self.assertEqual(
                    (output / "mapping.txt").read_bytes(),
                    (self.mapping / "mapping.txt").read_bytes(),
                )

    def test_rejects_mapping_from_a_different_bundle_build(self):
        with self.assertRaisesRegex(ValueError, "mapping differs"):
            self.save(self.package(mapping=b"other.Build -> b:\n"))

    def test_rejects_stale_mapping_for_apk(self):
        package = self.package("apk")
        (self.mapping / "mapping.txt").write_text("different.Build -> z:\n")
        with self.assertRaisesRegex(ValueError, "mapping does not match"):
            self.save(package)

    def test_rejects_sentry_id_from_a_different_build(self):
        with self.assertRaisesRegex(ValueError, "Sentry mapping ID differs"):
            self.save(self.package("apk", uuid="00000000-0000-0000-0000-000000000000"))

    def test_archives_bundle_symbols_instead_of_the_previous_apk_symbols(self):
        self.save(self.package())
        with zipfile.ZipFile(
            self.root / "snapshot/native-debug-symbols.zip"
        ) as symbols:
            self.assertEqual(symbols.namelist(), ["arm64-v8a/libapp.so.sym"])
            self.assertEqual(
                symbols.read("arm64-v8a/libapp.so.sym"), b"bundle native symbols"
            )

    def test_bundle_does_not_depend_on_the_apk_symbols_zip(self):
        self.native.unlink()
        self.save(self.package())

    def test_rejects_missing_native_symbols(self):
        package = self.package("apk")
        self.native.unlink()
        with self.assertRaises(FileNotFoundError):
            self.save(package)

    def test_refuses_to_replace_an_existing_snapshot(self):
        package = self.package()
        self.save(package)
        with self.assertRaises(FileExistsError):
            self.save(package)

    def test_rejects_missing_mapping(self):
        package = self.package()
        (self.mapping / "mapping.txt").unlink()
        with self.assertRaises(FileNotFoundError):
            self.save(package)


if __name__ == "__main__":
    unittest.main()
