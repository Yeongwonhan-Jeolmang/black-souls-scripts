"""Where things are, for the Python tools. The same rules as ../config.rb:
BS_GAME is the game folder (default: the "game" folder in debug-dev)."""

import glob, os, sys, unicodedata

DEV = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = os.path.abspath(os.environ.get("BS_GAME") or os.path.join(DEV, "game"))
SCRIPTS = os.path.abspath(
    os.environ.get("BS_MODS") or os.path.join(DEV, "..", "scripts")
)
GEN = os.path.join(DEV, "work", "gen")  # everything made on the way ends up here
IMG = os.path.join(GEN, "img")
os.makedirs(IMG, exist_ok=True)


def norm(name):
    """File names with Japanese letters can be written in two ways."""
    return unicodedata.normalize("NFC", name)


def graphics(folder):
    """{name without extension: file} for one folder in the game's Graphics."""
    files = [
        f
        for f in glob.glob(
            os.path.join(GAME, "Graphics", folder, "**", "*.*"), recursive=True
        )
        if f.lower().endswith((".png", ".jpg", ".jpeg", ".bmp"))
    ]
    if not files:
        sys.exit(
            f"No pictures in {os.path.join(GAME, 'Graphics', folder)}. Set BS_GAME to your unpacked BLACK SOULS folder."
        )
    return {norm(os.path.splitext(os.path.basename(f))[0]).lower(): f for f in files}


def need(name, made_by):
    path = os.path.join(GEN, name)
    if not os.path.exists(path):
        sys.exit(f"{name} isn't there yet: run {made_by} first.")
    return path
