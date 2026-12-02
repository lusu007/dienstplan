"""Snapshot a production build's mappings before the next build overwrites them."""

import argparse
import hashlib
import json
from pathlib import Path
import shutil
import uuid
import zipfile

BUNDLE_MAPPING = "BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map"
BUNDLE_SYMBOLS = "BUNDLE-METADATA/com.android.tools.build.debugsymbols/"


def sha256(path):
    with path.open("rb") as source:
        return hashlib.file_digest(source, "sha256").hexdigest()


def mapping_id(properties):
    for line in properties.decode().splitlines():
        if line.startswith("io.sentry.ProguardUuids="):
            return str(uuid.UUID(line.split("=", 1)[1].strip()))
    raise ValueError("Sentry mapping ID missing")


def id_for_mapping(mapping):
    # Match Sentry Gradle 6.28.0's contentHash + UUID.nameUUIDFromBytes.
    # R8 supplies its hash in the header; older mappings use an MD5 fallback.
    prefix = b"# pg_map_hash: SHA-256 "
    content_hash = next(
        (
            line[len(prefix) :]
            for line in mapping.splitlines()[:21]
            if line.startswith(prefix)
        ),
        None,
    )
    if not content_hash:
        content_hash = hashlib.md5(mapping, usedforsecurity=False).hexdigest().encode()
    digest = hashlib.md5(content_hash, usedforsecurity=False).digest()
    return str(uuid.UUID(bytes=digest, version=3))


def archive_symbols(
    artifact,
    mapping_dir,
    properties,
    native_symbols,
    output,
    revision,
    version,
    build_number,
):
    mapping = (mapping_dir / "mapping.txt").read_bytes()
    if not mapping.strip():
        raise ValueError("R8 mapping is empty")
    expected_id = mapping_id(properties.read_bytes())
    if id_for_mapping(mapping) != expected_id:
        raise ValueError("R8 mapping does not match the Sentry mapping ID")
    with zipfile.ZipFile(artifact) as package:
        prefix = "base/" if artifact.suffix == ".aab" else ""
        packaged_properties = package.read(
            prefix + "assets/sentry-debug-meta.properties"
        )
        if mapping_id(packaged_properties) != expected_id:
            raise ValueError("Sentry mapping ID differs from the packaged build")
        if artifact.suffix == ".aab" and package.read(BUNDLE_MAPPING) != mapping:
            raise ValueError("R8 mapping differs from the packaged bundle")
        # bundleProdRelease embeds symbols but does not refresh assemble's ZIP.
        bundle_symbols = (
            {
                name[len(BUNDLE_SYMBOLS) :]: package.read(name)
                for name in package.namelist()
                if name.startswith(BUNDLE_SYMBOLS) and not name.endswith("/")
            }
            if artifact.suffix == ".aab"
            else None
        )
        if bundle_symbols == {}:
            raise ValueError("Bundle contains no native debug symbols")
    if bundle_symbols is None and not native_symbols.is_file():
        raise FileNotFoundError(native_symbols)

    # Refuse to overwrite an earlier snapshot of the same artifact kind.
    output.mkdir(parents=True, exist_ok=False)
    for source in mapping_dir.iterdir():
        if source.is_file():
            shutil.copy2(source, output / source.name)
    (output / "sentry-debug-meta.properties").write_bytes(packaged_properties)
    if bundle_symbols is None:
        shutil.copy2(native_symbols, output / native_symbols.name)
    else:
        with zipfile.ZipFile(
            output / "native-debug-symbols.zip", "w", compression=zipfile.ZIP_DEFLATED
        ) as symbols:
            for name, content in bundle_symbols.items():
                symbols.writestr(name, content)
    metadata = {
        "revision": revision,
        "version": version,
        "build_number": build_number,
        "release": f"io.scelus.dienstplan@{version}+{build_number}",
        "artifact": artifact.name,
        "artifact_sha256": sha256(artifact),
        "proguard_uuid": expected_id,
        "files_sha256": {path.name: sha256(path) for path in sorted(output.iterdir())},
    }
    (output / "metadata.json").write_text(json.dumps(metadata, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--revision", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--build-number", required=True)
    args = parser.parse_args()
    archive_symbols(
        args.artifact,
        Path("build/app/outputs/mapping/prodRelease"),
        Path(
            "build/app/intermediates/sentry/prodRelease/proguard-uuid/"
            "sentry-proguard-uuid.properties"
        ),
        Path(
            "build/app/outputs/native-debug-symbols/prodRelease/native-debug-symbols.zip"
        ),
        args.output,
        args.revision,
        args.version,
        args.build_number,
    )


if __name__ == "__main__":
    main()
