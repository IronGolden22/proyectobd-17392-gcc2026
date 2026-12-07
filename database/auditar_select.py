#!/usr/bin/env python3
"""Inventario léxico de SELECT anidados y CTE en las fuentes SQL del proyecto.

Uso: python3 database/auditar_select.py [--ref 263a0d6] [--consolidado]
Distingue sentencias, paréntesis, comentarios, literales y bloques dollar-quoted.
Los SQL construidos en ejecución se inspeccionan por fragmentos de fuente.
No es un parser de PostgreSQL ni evalúa concatenaciones arbitrarias.
"""
import argparse
import re
import subprocess
from pathlib import Path

TOKEN = re.compile(
    r"--[^\n]*|//[^\n]*|/\*.*?\*/|"
    r"\$\w*\$|\\\$\$|'''[\s\S]*?'''|\"\"\"[\s\S]*?\"\"\"|"
    r"'(?:''|\\.|[^'])*'|\"(?:\"\"|\\.|[^\"])*\"|"
    r"[A-Za-z_][A-Za-z_0-9]*|[();,.]", re.S
)
SQL = re.compile(r"\b(select|with|update|delete|insert|perform|begin|from|where|join|exists)\b", re.I)


def tokens(source, offset=0):
    pos = 0
    while match := TOKEN.search(source, pos):
        value = match[0]
        pos = match.end()
        line = offset + source.count("\n", 0, match.start()) + 1
        if value.startswith(("--", "//", "/*")):
            continue
        if value.startswith("$") or value == r"\$$":
            end = source.find(value, pos)
            if end >= 0:
                yield ";", line
                yield from tokens(source[pos:end], line - 1)
                yield ";", line
                pos = end + len(value)
            continue
        if value[0] in "'\"":
            delimiter = 3 if value.startswith(("'''", '"""')) else 1
            inner = value[delimiter:-delimiter]
            if SQL.search(inner) and re.match(r"\s*(select|with|insert|update|delete|from|where|join|"
                                               r"cross|left|do|begin|declare|perform|[;(])\b", inner, re.I):
                yield ";", line
                yield from tokens(inner, line - 1)
                yield ";", line
            else:
                yield "<literal>", line
            continue
        yield value.lower(), line


def candidates(source):
    stream = list(tokens(source))
    for i, (word, line) in enumerate(stream):
        tail = [token for token, _ in stream[i + 1:i + 7]]
        before = stream[i - 1][0] if i else None
        if word == "select" and before == "(" and tail[:1] != ["."]:
            prefijo = [token for token, _ in stream[max(0, i - 4):i - 1]]
            cuerpo_cte = (prefijo[-1:] == ["as"] or prefijo[-2:] == ["as", "materialized"]
                          or prefijo[-3:] == ["as", "not", "materialized"])
            if not cuerpo_cte:
                yield "SELECT anidado", line
        if word == "with" and (
            tail[1:3] == ["as", "("] or tail[1:4] == ["as", "materialized", "("]
            or tail[1:5] == ["as", "not", "materialized", "("]
            or tail[:1] == ["recursive"]
        ):
            yield "CTE (sentencia WITH)", line


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ref", help="leer los archivos desde un commit")
    parser.add_argument("--consolidado", action="store_true", help="incluir la copia SQL generada")
    args = parser.parse_args()
    files = (git("ls-tree", "-r", "--name-only", args.ref) if args.ref
             else git("ls-files", "--cached", "--others", "--exclude-standard")).splitlines()
    for name in sorted(set(files)):
        path = Path(name)
        if path.suffix not in {".sql", ".java", ".py", ".sh", ".mjs", ".ts", ".yml", ".yaml"}:
            continue
        if name == "database/init/01-init.sql" and not args.consolidado:
            continue
        if name == "database/auditar_select.py" or (not args.ref and not path.is_file()):
            continue
        source = git("show", f"{args.ref}:{name}") if args.ref else path.read_text(encoding="utf-8")
        for kind, line in candidates(source):
            print(f"{kind}\t{name}:{line}")


if __name__ == "__main__":
    main()
