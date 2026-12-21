"""Build a local RA3E test package with RA3 MOD SDK-X. Python 3.10+ on Windows."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
STREAM_PARTS = (".manifest", ".bin", ".imp", ".relo")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sdk", type=Path, default=ROOT.parents[1],
                        help="SDK-X root (default assumes Mods/RA)")
    parser.add_argument("--ui", type=Path, action="append", default=[], metavar="APTUI_DIR",
                        help="Use a build_ui.py output directory for this preview only. May be repeated.")
    args = parser.parse_args()
    sdk = args.sdk.resolve()
    overlays = {}
    if args.ui:
        from build_ui import STREAMS, selector
        for directory in args.ui:
            selected = []
            for stream in STREAMS:
                name = stream.lower()
                version, expected = selector(stream)
                group = [directory / (name + suffix) for suffix in STREAM_PARTS]
                group.append(directory / version)
                if not any(path.exists() for path in group):
                    continue
                if not all(path.is_file() for path in group):
                    parser.error(f"Incomplete UI stream: {directory}/{name}")
                if name in overlays:
                    parser.error(f"Duplicate UI stream: {name}")
                if group[-1].read_bytes() != expected:
                    parser.error(f"Unexpected version selector: {group[-1]}")
                selected.append(name)
                overlays[name] = group
            if not selected:
                parser.error(f"No menu streams in {directory}")
    manifests = sdk / "builtmods-quantum/sagexml"
    tools = ("BinaryAssetBuilder", "HashFix", "ModAssetResolver", "LoDStreamBuilder", "MakeBig")
    for path in [sdk / "tools" / (name + ".exe") for name in tools] + [
        sdk / "Schemas/xsd/CnC3Types.xsd", manifests / "static.manifest",
        manifests / "global.manifest", manifests / "audio.manifest",
    ]:
        if not path.is_file():
            parser.error(f"Missing SDK input: {path}")
    if (ROOT / "Additional/Data/gamestrings.csf").exists():
        parser.error("Found an unexpected full CSF in Additional/Data. Check localization inputs.")

    # Keep BAB caches, generated files and logs out of the sources and SDK.
    work = ROOT / ".work"
    work.mkdir(exist_ok=True)
    job = Path(tempfile.mkdtemp(prefix="b", dir=work))
    print("Working directory:", job, flush=True)
    stage, local, output = job / "src", job / "sdk", job / "out"
    tools_dir, payload = local / "tools", job / "package/Data"
    tools_dir.mkdir(parents=True)
    output.mkdir()
    shutil.copytree(ROOT / "Data", stage)
    shutil.copytree(ROOT / "ART", stage / "ART")
    shutil.copytree(sdk / "Schemas", local / "Schemas")
    shutil.copytree(sdk / "tools/Shaders", tools_dir / "Shaders")
    for file in (sdk / "tools").iterdir():
        if file.is_file() and (file.stem in tools or file.suffix.lower() in {".dll", ".config", ".txt"}):
            shutil.copyfile(file, tools_dir / file.name)
    for name in ("static", "global", "audio"):
        shutil.copyfile(sdk / (name + ".xml"), stage / (name + ".xml"))
        shutil.copyfile(manifests / (name + ".manifest"), output / (name + ".manifest"))

    def run(label, tool, *args):
        log = job / (label + ".log")
        print(label, flush=True)
        with log.open("wb") as file:
            subprocess.run([tools_dir / (tool + ".exe"), *args], cwd=stage, check=True,
                           env={**os.environ, "TEMP": str(job), "TMP": str(job)},
                           stdout=file, stderr=subprocess.STDOUT, creationflags=subprocess.CREATE_NO_WINDOW)
        if tool == "ModAssetResolver" and b"Dangling assets remaining: 0" not in log.read_bytes():
            raise RuntimeError(f"Check unresolved assets in {log}")

    flags = [f"/od:{output}", f"/iod:{output}", "/csc:false", "/ls:true", "/osh:false",
             "/pc:true", "/res:true", "/slowclean:true", "/ss:true",
             f"/sp:{local / 'Schemas/xsd/CnC3Types.xsd'}",
             f"/data:{stage};{sdk / 'SageXml'}", f"/art:{stage / 'ART'};{sdk / 'Art'}", f"/audio:{stage}"]
    metadata = "additionalmaps/MapMetaData_Mod"
    run("01-main", "BinaryAssetBuilder", stage / "Mod.xml", *flags)
    run("02-maps", "BinaryAssetBuilder", stage / (metadata + ".xml"), *flags)
    for label, stream in [("main", "mod"), ("maps", metadata)]:
        manifest = output / (stream + ".manifest")
        run(label + "-hash", "HashFix", manifest)
        run(label + "-resolve", "ModAssetResolver", manifest)
        if stream == "mod":
            run(label + "-lod", "LoDStreamBuilder", manifest)

    # Package linked streams and runtime files only. Do not copy SDK reference manifests.
    shutil.copytree(ROOT / "Additional", payload.parent)
    for name, group in overlays.items():
        print(f"Preview UI override: {name}", flush=True)
        for path in group:
            shutil.copyfile(path, payload / "aptui" / path.name)
    for name in ("mod", "mod_l", "mod_m", metadata):
        for suffix in STREAM_PARTS:
            source = output / (name + suffix)
            target = payload / source.relative_to(output)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
        if (output / name).is_dir():
            shutil.copytree(output / name, payload / name)

    package = job / "RA_preview.big"
    run("pack", "MakeBig", "-f", payload.parent, "-x:*.asset", "-x:*.fxh", "-x:*.fx", f"-o:{package}")
    if not package.is_file() or package.stat().st_size == 0:
        raise RuntimeError(f"No BIG output. See {job / 'pack.log'}")
    sku = package.with_suffix(".skudef")
    sku.write_text(f"mod-game 1.12\nadd-big {package.name}\n", encoding="ascii")
    print("Built:", sku)


if __name__ == "__main__":
    main()
