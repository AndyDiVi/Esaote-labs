"""Helpers shared by the notebooks: locate (and download, if needed) the lab data.

The data sets are hosted on Dropbox (links taken from the original lab notebooks).
They are NOT stored in this repository: they are downloaded into ``<repo>/data``.

Usage from a notebook::

    from lab_utils import ensure_data
    DATA_DIR = ensure_data("lab1")

Usage from a terminal (from the repository root)::

    python notebooks/lab_utils.py lab1 lab2 lab4
"""

import shutil
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DATA_ROOT = REPO_ROOT / "data"

# lab name -> (folder created in data/, download URL)
DATASETS = {
    "lab1": ("MappeSimm", "https://www.dropbox.com/s/w874sqqfo4e0ed9/MappeSimm.zip?dl=1"),
    "lab2": ("code", "https://www.dropbox.com/s/9lev4laoh1mds0r/code.zip?dl=1"),
    "lab4": ("Dataset", "https://www.dropbox.com/s/5ly92psslnpec06/Dataset.zip?dl=1"),
}


def ensure_data(lab: str) -> Path:
    """Return the data folder of ``lab``, downloading and extracting it if missing."""
    if lab not in DATASETS:
        raise KeyError(f"Unknown lab '{lab}'. Available: {', '.join(DATASETS)}")
    folder, url = DATASETS[lab]
    target = DATA_ROOT / folder
    if target.exists() and any(target.iterdir()):
        return target

    DATA_ROOT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        archive = Path(tmp) / f"{folder}.zip"
        print(f"Downloading {url} ...")
        urllib.request.urlretrieve(url, archive)
        extracted = Path(tmp) / "extracted"
        with zipfile.ZipFile(archive) as zf:
            zf.extractall(extracted)

        # Ignore macOS metadata and handle both archive layouts:
        #   (a) the archive already contains the folder  -> move it
        #   (b) the archive contains the files directly  -> create the folder
        entries = [p for p in extracted.iterdir() if p.name != "__MACOSX"]
        if len(entries) == 1 and entries[0].is_dir() and entries[0].name == folder:
            shutil.move(str(entries[0]), str(target))
        else:
            target.mkdir(parents=True, exist_ok=True)
            for p in entries:
                shutil.move(str(p), str(target / p.name))
    print(f"Data ready in {target}")
    return target


if __name__ == "__main__":
    for name in sys.argv[1:] or list(DATASETS):
        ensure_data(name)
