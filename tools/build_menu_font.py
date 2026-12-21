"""Rebuild the optional startup text font from NotoSansSC-VF.ttf and the overlay's two messages."""
import argparse
from pathlib import Path
import re
import tempfile

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "UI/flash/CoronaMainMenuOverlay/scripts/CoronaMainMenuOverlay.as"
FONTS = ROOT / "Additional/Data/Fonts"
# Retail uses the family name to order fallback fonts. Keep this after SimHei.
FAMILY = "RA Menu SC"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Noto Sans SC variable TrueType font")
    args = parser.parse_args()
    messages = re.findall(r'_summary\.text\s*=\s*"((?:\\.|[^"\\])*)"', SCRIPT.read_text("utf-8-sig"))
    if len(messages) != 2:
        parser.error("Expected both startup messages as string literals in the overlay script")
    codepoints = set(range(32, 127)) | {ord(c) for s in messages for c in s if ord(c) > 127}
    font = TTFont(args.source, recalcTimestamp=False)
    names = font["name"]
    rights = {i: names.getDebugName(i) for i in (0, 13, 14)}
    if names.getDebugName(1) != "Noto Sans SC" or "fvar" not in font or "glyf" not in font:
        parser.error("Use NotoSansSC-VF.ttf")
    if rights[0] != (FONTS / "OFL.txt").read_text("utf-8-sig").splitlines()[0] or "SIL Open Font License" not in (rights[13] or ""):
        parser.error("Check the source font copyright and license against OFL.txt")
    missing = codepoints - font.getBestCmap().keys()
    if missing:
        parser.error("Missing characters: " + "".join(chr(c) for c in sorted(missing)))

    options = subset.Options()
    options.layout_features = []
    options.layout_scripts = []
    options.hinting = False
    options.notdef_outline = True
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.drop_tables.extend(["BASE", "vhea", "vmtx", "VORG", "GDEF", "GSUB", "GPOS"])
    part = subset.Subsetter(options)
    part.populate(unicodes=codepoints)
    part.subset(font)
    instantiateVariableFont(font, {"wght": 400}, inplace=True)
    for tag in ("STAT", "DSIG", "gasp"):
        if tag in font:
            del font[tag]

    font["name"].names = []
    records = {
        **rights, 1: FAMILY, 2: "Regular", 3: FAMILY + " Regular 1.000", 4: FAMILY,
        5: "Version 1.000", 6: "RAMenuSC-Regular",
        10: f"Static {len(codepoints)}-character subset of Noto Sans SC for the RA3E startup notice. SIL OFL 1.1.",
    }
    for key, value in records.items():
        font["name"].setName(value, key, 3, 1, 0x409)
        if key != 10:
            font["name"].setName(value, key, 1, 0, 0)
    font["OS/2"].usWeightClass = 400
    font["OS/2"].fsSelection = (font["OS/2"].fsSelection & ~(1 | 32)) | 64
    font["head"].macStyle = 0
    font["head"].fontRevision = 1.0
    font["OS/2"].recalcUnicodeRanges(font)

    work = ROOT / ".work"
    work.mkdir(exist_ok=True)
    output = Path(tempfile.mkdtemp(prefix="font-", dir=work)) / "RA-Menu-CJK.ttf"
    font.save(output)
    with TTFont(output, checkChecksums=2) as result:
        if result.getBestCmap().keys() != codepoints or "fvar" in result:
            raise RuntimeError("Unexpected coverage or variable font output")
    print("Output:", output)


if __name__ == "__main__":
    main()