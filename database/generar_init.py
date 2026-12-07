"""Expande el manifiesto de psql para el entrypoint de PostgreSQL."""
import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parent
TARGET = ROOT / "init/01-init.sql"


def expandir(path):
    for line in path.read_text(encoding="utf-8").splitlines(keepends=True):
        if line.startswith("\\ir "):
            incluido = path.parent / line.split(maxsplit=1)[1].strip()
            yield from expandir(incluido)
            yield "\n"
        else:
            yield line


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    generado = "-- Generado con python3 database/generar_init.py desde install_all.sql.\n\n"
    generado += "".join(expandir(ROOT / "install_all.sql"))
    if args.check:
        if TARGET.read_text(encoding="utf-8") != generado:
            parser.exit(1, "El init consolidado no coincide con el manifiesto.\n")
    else:
        TARGET.write_text(generado, encoding="utf-8")


if __name__ == "__main__":
    main()
