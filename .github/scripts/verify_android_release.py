"""Check release optimization evidence and 16 KB alignment, without Play metrics."""

import argparse
import json
from pathlib import Path
import re
import struct
import subprocess
import zipfile

import archive_android_symbols as symbols

PAGE_SIZE = 16384
# Local regression budget; this does not calculate Play's optimization percentages.
MAX_DEX_BYTES = 10_000_000
ABI_MACHINES = {"arm64-v8a": 183, "x86_64": 62}


def verify_elf(data, name):
    if len(data) < 64 or data[:6] != b"\x7fELF\x02\x01":
        raise ValueError(f"Invalid 64-bit little-endian ELF: {name}")
    machine = struct.unpack_from("<H", data, 18)[0]
    abi = name.split("/")[-2]
    if machine != ABI_MACHINES[abi]:
        raise ValueError(f"ELF architecture differs from its ABI: {name}")
    table = struct.unpack_from("<Q", data, 32)[0]
    entry_size, count = struct.unpack_from("<HH", data, 54)
    if entry_size < 56 or not count or table + entry_size * count > len(data):
        raise ValueError(f"Invalid ELF program-header table: {name}")
    loads = 0
    for index in range(count):
        start = table + index * entry_size
        if struct.unpack_from("<I", data, start)[0] != 1:
            continue
        loads += 1
        offset, address = struct.unpack_from("<QQ", data, start + 8)
        alignment = struct.unpack_from("<Q", data, start + 48)[0]
        if (
            alignment < PAGE_SIZE
            or alignment & (alignment - 1)
            or (offset - address) % PAGE_SIZE
        ):
            raise ValueError(f"ELF LOAD segment is not 16 KB aligned: {name}")
    if not loads:
        raise ValueError(f"ELF has no LOAD segments: {name}")


def inspect_package(path, max_dex_bytes=MAX_DEX_BYTES):
    dex_bytes = 0
    native_count = 0
    native_names = set()
    is_bundle = path.suffix == ".aab"
    with zipfile.ZipFile(path) as package, path.open("rb") as raw:
        for entry in package.infolist():
            if re.search(r"(^|/)classes(?:[0-9]+)?\.dex$", entry.filename):
                dex = package.read(entry)
                if len(dex) < 112 or not dex.startswith(b"dex\n"):
                    raise ValueError(f"Invalid DEX: {entry.filename}")
                dex_bytes += entry.file_size
            match = re.search(
                r"(^|/)lib/(arm64-v8a|x86_64)/([^/]+\.so)$", entry.filename
            )
            if not match:
                continue
            verify_elf(package.read(entry), entry.filename)
            native_count += 1
            native_names.add((match[2], match[3]))
            if not is_bundle and entry.compress_type == zipfile.ZIP_STORED:
                raw.seek(entry.header_offset + 26)
                name_size, extra_size = struct.unpack("<HH", raw.read(4))
                data_offset = entry.header_offset + 30 + name_size + extra_size
                if data_offset % PAGE_SIZE:
                    raise ValueError(
                        f"ZIP native entry is not 16 KB aligned: {entry.filename}"
                    )
    if not 0 < dex_bytes <= max_dex_bytes:
        raise ValueError(
            f"DEX size exceeds budget or is missing: {dex_bytes} / {max_dex_bytes}"
        )
    for abi in ABI_MACHINES:
        for library in ["libapp.so", "libflutter.so"]:
            if (abi, library) not in native_names:
                raise ValueError(f"Flutter native library missing: {abi}/{library}")
    return {
        "artifact": path.name,
        "dex_bytes": dex_bytes,
        "native_64bit_libraries": native_count,
    }


def verify_r8(mapping_dir):
    mapping = (mapping_dir / "mapping.txt").read_text()
    if "# compiler: R8" not in mapping:
        raise ValueError("R8 mapping evidence missing")
    names = re.findall(r"^([^#\s].*?) -> ([^:]+):$", mapping, re.MULTILINE)
    if not any(
        original != renamed and "REMOVED" not in renamed for original, renamed in names
    ):
        raise ValueError("R8 obfuscation evidence missing")
    configuration = (mapping_dir / "configuration.txt").read_text()
    for flag in ["dontoptimize", "dontobfuscate", "dontshrink"]:
        if re.search(r"^\s*-" + flag + r"(?:\s|$)", configuration, re.MULTILINE):
            raise ValueError(f"R8 optimization disabled: -{flag}")
    if not (mapping_dir / "resources.txt").read_text().strip():
        raise ValueError("Resource shrinking report missing")


def verify_mapping(path, mapping):
    with zipfile.ZipFile(path) as package:
        prefix = "base/" if path.suffix == ".aab" else ""
        packaged_id = symbols.mapping_id(
            package.read(prefix + "assets/sentry-debug-meta.properties")
        )
        if packaged_id != symbols.id_for_mapping(mapping):
            raise ValueError(f"R8 mapping does not match packaged Sentry ID: {path}")
        if path.suffix == ".aab" and package.read(symbols.BUNDLE_MAPPING) != mapping:
            raise ValueError("R8 mapping differs from the bundle mapping")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", type=Path, required=True)
    parser.add_argument("--bundle", type=Path, required=True)
    parser.add_argument("--bundle-apk", type=Path)
    parser.add_argument("--apk-mapping-dir", type=Path, required=True)
    parser.add_argument("--bundle-mapping-dir", type=Path, required=True)
    parser.add_argument("--zipalign", type=Path, required=True)
    parser.add_argument("--max-dex-bytes", type=int, default=MAX_DEX_BYTES)
    args = parser.parse_args()
    verify_r8(args.apk_mapping_dir)
    verify_r8(args.bundle_mapping_dir)
    reports = []
    artifacts = [
        (args.apk, args.apk_mapping_dir),
        (args.bundle, args.bundle_mapping_dir),
    ]
    if args.bundle_apk is not None:
        artifacts.append((args.bundle_apk, args.bundle_mapping_dir))
    for path, mapping_dir in artifacts:
        mapping = (mapping_dir / "mapping.txt").read_bytes()
        report = inspect_package(path, args.max_dex_bytes)
        verify_mapping(path, mapping)
        if path.suffix == ".apk":
            subprocess.run(
                [str(args.zipalign), "-c", "-P", "16", "4", str(path)],
                check=True,
                capture_output=True,
                text=True,
            )
        reports.append(report)
    print(
        json.dumps(
            {
                "artifacts": reports,
                "dex_budget_bytes": args.max_dex_bytes,
                "play_optimization_percentages": "not measured",
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
