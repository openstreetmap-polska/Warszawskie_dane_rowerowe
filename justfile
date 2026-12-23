# Show available commands
list:
    just --list

# Generate all diffs
all: generate_diff osm_diff

downloads := env("HOME") / "Downloads"

# Unpack the newest Trasy_rowerowe_{Warszawa,WOF}_*.zip from Downloads into rowery_wawa/
unpack: (_unpack "Trasy_rowerowe_Warszawa_" "Warszawa") (_unpack "Trasy_rowerowe_WOF_" "Warszawa-Okolice")

_unpack prefix target:
    #!/usr/bin/env python3
    import sys, zipfile
    from pathlib import Path
    zips = sorted(Path("{{ downloads }}").glob("{{ prefix }}*.zip"))
    if not zips:
        sys.exit("No {{ prefix }}*.zip in {{ downloads }}")
    src = zips[-1]
    with zipfile.ZipFile(src) as z:
        for info in z.infolist():
            if info.is_dir():
                continue
            # Keep the full extension (e.g. ".shp.xml"), replace the base name
            name = Path(info.filename).name
            ext = name[name.index("."):]
            dest = Path("rowery_wawa") / ("{{ target }}" + ext)
            dest.write_bytes(z.read(info))
            print(f"{src.name}: {info.filename} -> {dest}")

# Run diff between current data and OSM
osm_diff:
    uv run python osm_diff.py

# Run diff between current and previous data
generate_diff:
    uv run python generate_diff.py

# Run ruff Python linter and formatter
ruff:
    uv run ruff format
    uv run ruff check --fix
