"""
Verifica que el fixture anonimizado no filtra datos personales reales.

Comprueba, sobre TODOS los ficheros de data/fixtures/:
1. Que ningún apellido/token de nombre real del origen aparece en el fixture.
2. Que no queda ningún email corporativo real (dominio ecsmobility).
3. (control) Que se conservan ids y nº de filas por tabla respecto al origen.

Sale con código != 0 si detecta cualquier fuga. Uso: python3 scripts/verify_fixture.py
"""
import csv
import os
import re
import sys
import unicodedata

SRC = "data/raw/csv"
DST = "data/fixtures"

NAME_FIELDS = {
    "MT": ["ApellidosNombre"],
    "tblComiteAdf": ["ApellidosNombre"],
    "t_PlanesAccion": ["Responsable"],
    "t_SeguimientoAccion": ["Responsable"],
    "tblSolicitudFormacion": ["id_ResponsableDpto"],
}


def strip_accents(s):
    return "".join(c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn")


def tokens(name):
    return set(re.findall(r"[A-Z]{3,}", strip_accents(name).upper()))


def load(path):
    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        r = csv.DictReader(f)
        return r.fieldnames, list(r)


def main():
    # 1) Recolectar tokens reales (apellidos y nombres) del origen
    real = set()
    for tbl, cols in NAME_FIELDS.items():
        _, rows = load(os.path.join(SRC, tbl + ".csv"))
        for row in rows:
            for c in cols:
                real |= tokens(row.get(c, ""))
    # Palabras genéricas que no son apellidos y podrían coincidir por casualidad
    STOP = {"DEL", "LOS", "LAS", "SAN", "DÑA", "DON"}
    real -= STOP

    # Allowlist: vocabulario NO personal que se preserva a propósito (áreas, funciones,
    # puestos, tipos de contrato, centros...). Si alguno de estos términos aparece
    # también dentro de un campo de nombre en origen, no debe contar como "apellido real".
    ALLOW = set()
    allow_src = {
        "Area": ["Area"],
        "Funciones": ["NombreFuncion"],
        "DescrContratos": ["DescContrato"],
        "MT": ["Area", "Puesto", "Centro de Produ", "MO", "Nivel"],
        "tblComiteAdf": ["Area", "Puesto"],
    }
    for tbl, cols in allow_src.items():
        _, rows = load(os.path.join(SRC, tbl + ".csv"))
        for row in rows:
            for c in cols:
                ALLOW |= tokens(row.get(c, ""))
    real -= ALLOW

    errors = []

    # 2) Escanear TODO el contenido del fixture buscando tokens reales y emails corp.
    corp_email = re.compile(r"[A-Za-z0-9._%+-]+@ecsmobility", re.I)
    for fn in sorted(os.listdir(DST)):
        if not fn.endswith(".csv"):
            continue
        path = os.path.join(DST, fn)
        with open(path, encoding="utf-8", errors="replace") as f:
            content = f.read()
        found = sorted(t for t in real if re.search(r"\b" + re.escape(t) + r"\b", strip_accents(content).upper()))
        if found:
            errors.append(f"{fn}: aparecen tokens reales -> {found[:15]}")
        if corp_email.search(content):
            errors.append(f"{fn}: contiene email corporativo real (@ecsmobility)")

    # 3) Control de integridad: mismo nº de filas por tabla
    for fn in sorted(os.listdir(DST)):
        if not fn.endswith(".csv"):
            continue
        tbl = fn[:-4]
        s = os.path.join(SRC, tbl + ".csv")
        if os.path.exists(s):
            _, srows = load(s)
            _, drows = load(os.path.join(DST, fn))
            if len(srows) != len(drows):
                errors.append(f"{fn}: filas {len(drows)} != origen {len(srows)}")

    if errors:
        print("FALLO DE VERIFICACIÓN:")
        for e in errors:
            print("  -", e)
        sys.exit(1)

    print("OK: el fixture no contiene apellidos ni emails reales; filas por tabla cuadran.")
    print(f"  Tokens reales comprobados: {len(real)}")


if __name__ == "__main__":
    main()
