"""Prepare a fresh RA source tree for an SDK. Does not compile, install or edit the original mod."""
import argparse
from pathlib import Path
import shutil
import tempfile

from build_ui import PARTS, ROOT, STREAMS, selector


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--extras", choices=("Additional", "Misc"), required=True,
                        help="Directory the target build script packages as extra files")
    parser.add_argument("--compile-ui", nargs="+", choices=STREAMS, default=[],
                        help="Include APT sources for these streams and omit their precompiled outputs")
    parser.add_argument("--zip", action="store_true",
                        help="Also create a ZIP for extraction into the SDK Mods directory")
    args = parser.parse_args()
    sources = ROOT / "UI/aptui"
    extra = ROOT / "Additional"
    menu = Path("Data/aptui")
    selected = list(dict.fromkeys(args.compile_ui))

    # Only skip outputs that the other compiler will create. The original game's
    # feg_m_main.version selects _cor and must stay in the extra files.
    generated = set()
    for name in selected:
        for ext in (*PARTS, ".version"):
            generated.add((menu / (name + ext)).as_posix().lower())
    key, suffix = selector("feg_m_main_cor")
    entry_selector = extra / menu / key
    if not entry_selector.is_file() or entry_selector.read_bytes() != suffix:
        parser.error(f"{entry_selector} must contain exactly {suffix!r}")

    work = ROOT / ".work"
    work.mkdir(exist_ok=True)
    project = Path(tempfile.mkdtemp(prefix="export-", dir=work)) / "RA"
    for folder in ("Data", "ART"):
        shutil.copytree(ROOT / folder, project / folder)
    for name in selected:
        entry = name + ".xml"
        shutil.copytree(sources / name, project / menu / name)
        shutil.copyfile(sources / entry, project / menu / entry)

    for file in extra.rglob("*"):
        relative = file.relative_to(extra)
        if file.is_file() and relative.as_posix().lower() not in generated:
            target = project / args.extras / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(file, target)
    print("Exported:", project)
    if args.zip:
        name = "RA-SDK-X" if args.extras == "Additional" else "RA-Misc"
        archive = shutil.make_archive(str(project.parent / name), "zip",
                                      root_dir=project.parent, base_dir=project.name)
        print("Archive:", archive)


if __name__ == "__main__":
    main()
