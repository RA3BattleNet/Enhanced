"""Build RA UI streams separately from game data. Windows / Python 3.10+."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
FLASH_STREAMS = ("CoronaUIMain", "CoronaMainMenuOverlay", "PerformanceStatistics")
STREAMS = (*FLASH_STREAMS, "feg_m_main_cor")
PARTS = (".manifest", ".bin", ".imp", ".relo")
SHIPPED = ROOT / "Additional/Data/aptui"


def selector(name):
    if name == "feg_m_main_cor":
        return "feg_m_main.version", b"_cor"
    return name + ".version", b" \r\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sdk", type=Path, default=ROOT.parents[1], help="RA3 MOD SDK-X directory")
    parser.add_argument("--only", choices=STREAMS, help="Build just this stream")
    parser.add_argument("--source", type=Path, default=ROOT / "UI/aptui", help="APT input tree")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--edit", type=Path, help="Rebuild an expanded script XML for a Flash stream (unchanged art)")
    parser.add_argument("--cli", type=Path, help="Path to ra3apt-cli.exe for --edit")
    mode.add_argument("--swf", type=Path, help="Convert one SWF first (requires --only)")
    parser.add_argument("--converter", type=Path, help="eaf2apt.exe with --ra3 --optimize support")
    parser.add_argument("--check", action="store_true", help="Require byte equality with every shipped file")
    args = parser.parse_args()
    sdk = args.sdk.resolve()
    converter = args.converter or sdk / "ARModExtraTools/swf2apt/compiled/eaf2apt.exe"
    if args.swf:
        if args.only not in FLASH_STREAMS or args.swf.name != args.only + ".swf":
            parser.error(f"--swf needs --only ({', '.join(FLASH_STREAMS)}) and a matching SWF name")
        if not converter.is_file() or not args.swf.is_file():
            parser.error("Missing converter or SWF. Check --converter and --swf.")
    elif args.converter:
        parser.error("--converter requires --swf")
    if args.edit:
        if args.only not in FLASH_STREAMS or not args.edit.is_file():
            parser.error(f"--edit needs --only ({', '.join(FLASH_STREAMS)}) and a script XML")
        cli = args.cli.resolve() if args.cli else shutil.which("ra3apt-cli.exe")
        if not cli or not Path(cli).is_file():
            parser.error("Use --cli to supply ra3apt-cli.exe")
    elif args.cli:
        parser.error("--cli requires --edit")
    selected = (args.only,) if args.only else STREAMS
    work = ROOT / ".work"
    work.mkdir(exist_ok=True)
    job = Path(tempfile.mkdtemp(prefix="ui-", dir=work))
    print("Working directory:", job, flush=True)
    tools = job / "sdk/tools"
    tools.mkdir(parents=True)
    shutil.copytree(sdk / "Schemas", tools.parent / "Schemas")
    for item in (sdk / "tools").iterdir():
        if item.is_file() and (item.stem in ("BinaryAssetBuilder", "HashFix")
                               or item.suffix.lower() in (".dll", ".config", ".txt")):
            shutil.copyfile(item, tools / item.name)
    payload = job / "Additional/Data/aptui"
    payload.mkdir(parents=True)

    def run(label, cwd, *command):
        log = job / (label + ".log")
        print(label, flush=True)
        with log.open("wb") as file:
            subprocess.run(command, cwd=cwd, check=True, stdout=file, stderr=subprocess.STDOUT,
                           env={**os.environ, "TEMP": str(job), "TMP": str(job)},
                           creationflags=subprocess.CREATE_NO_WINDOW)

    changed = []
    for name in selected:
        stage, out = job / name / "src", job / name / "out"
        # The shell and performance manifests record DATA:mods/coronaui/data/aptui/... as their source.
        # Preserve that relative name in the private staging tree, independent of the SDK location.
        data_root = stage
        if name in ("feg_m_main_cor", "PerformanceStatistics"):
            stage = data_root / "mods/CoronaUI/Data/aptui" / name
        stage.mkdir(parents=True)
        out.mkdir()
        if args.swf:
            swf = stage / args.swf.name
            shutil.copyfile(args.swf, swf)
            # eaf2apt writes the input path into XML. Keep temporary job names out of asset checksums.
            run(name + "-convert", stage, converter.resolve(), swf.name, "--ra3", "--optimize")
            for ext in (".xml", ".apt", ".const", ".dat"):
                if not swf.with_suffix(ext).is_file():
                    raise RuntimeError(f"Incomplete SWF conversion. See {job}/{name}-convert.log")
        else:
            shutil.copytree(args.source / name, stage, dirs_exist_ok=True)

        if args.edit:
            # Script and text edits keep the original geometry, texture, DAT and BAB XML together.
            # The editor generates its own copies of these. Only consume its APT/CONST pair.
            edit = job / name / "edit"
            edit.mkdir()
            # ra3apt-cli treats CR and LF in a multiline edittext as separate line breaks.
            source_xml = edit / "input.xml"
            source_xml.write_bytes(args.edit.read_bytes().replace(b"\r\n", b"\n"))
            run(name + "-edit", edit, cli, "build", source_xml, "-o", edit / (name + ".apt"))
            for ext in (".apt", ".const"):
                shutil.copyfile(edit / (name + ext), stage / (name + ext))
        entry = stage / (name + ".xml")
        run(name + "-build", stage, tools / "BinaryAssetBuilder.exe", entry, f"/od:{out}", f"/iod:{out}",
            "/csc:false", "/ls:true", "/osh:false", "/pc:true", "/res:true", "/slowclean:true", "/ss:true",
            f"/sp:{tools.parent / 'Schemas/xsd/CnC3Types.xsd'}", f"/data:{data_root};{sdk / 'SageXml'}",
            f"/art:{stage};{sdk / 'Art'}", f"/audio:{stage}")
        out = out / stage.relative_to(data_root)
        if not (out / (name + ".manifest")).is_file():
            raise RuntimeError(f"No manifest. See {job}/{name}-build.log")
        run(name + "-hash", stage, tools / "HashFix.exe", out / (name + ".manifest"))
        for ext in PARTS:
            file = name.lower() + ext
            new = (out / file).read_bytes()
            if len(new) < 4:
                raise RuntimeError(f"Truncated {file}")
            if not (SHIPPED / file).is_file() or new != (SHIPPED / file).read_bytes():
                changed.append(file)
            (payload / file).write_bytes(new)
        # feg_m_main is the original lookup key. Its suffix selects our _cor stream.
        version, contents = selector(name)
        (payload / version).write_bytes(contents)
        if not (SHIPPED / version).is_file() or contents != (SHIPPED / version).read_bytes():
            changed.append(version)
    print("Output:", payload)
    if changed:
        print("Different from the precompiled files:", ", ".join(changed))
        if args.check:
            raise SystemExit(1)
    else:
        print("All selected files match the precompiled streams.")


if __name__ == "__main__":
    main()
