"""
Genera el fixture anonimizado en data/fixtures/ a partir de los CSV reales de data/raw/csv/.

Reglas (FASE-0 §5):
- Reproducible: Faker con seed fija, locale es_ES.
- Se anonimizan SOLO datos personales: nombres de persona y emails corporativos.
- Se PRESERVAN: ids, relaciones entre tablas, áreas, turnos/centros, fechas de
  adiestramiento y antigüedad (no son dato personal sensible y son necesarias para
  probar la lógica de periodos).
- Anticolisión: ningún apellido/token de un nombre real puede reaparecer como token
  de un nombre falso (se reintenta hasta que no colisiona).
- Nota fechas de nacimiento: las tablas vivas NO contienen fecha de nacimiento
  (solo FcAntig/Fecha fin, que se conservan). El desplazamiento ±180 días descrito
  en la fase se aplicaría a una columna 'fcnac' si existiera; aquí no hay ninguna.

Uso: python3 scripts/anonymize.py
"""
import csv
import os
import re
import unicodedata
from faker import Faker

SRC = "data/raw/csv"
DST = "data/fixtures"
SEED = 20260703

# Tablas que se migran (§2 del informe) → van al fixture. Las OLD/tmp/snapshots no.
MIGRATE = [
    "MT", "Funciones", "FuncActiv", "AdF", "HorasCursoSemana",
    "DescrContratos", "Area", "tblComiteAdf", "tblAsistenciaComite",
    "t_PlanesAccion", "t_SeguimientoAccion",
    "tblSolicitudFormacion", "tblSolicitudPersonal", "tblPlanFormacion",
]

fake = Faker("es_ES")
Faker.seed(SEED)


def strip_accents(s):
    return "".join(c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn")


def tokens(name):
    """Tokens alfabéticos de un nombre, en mayúsculas y sin tildes, para comparar/colisionar."""
    clean = strip_accents(name).upper()
    return set(re.findall(r"[A-Z]{2,}", clean))


def load(name):
    with open(os.path.join(SRC, name + ".csv"), newline="", encoding="utf-8", errors="replace") as f:
        r = csv.DictReader(f)
        return r.fieldnames, list(r)


def looks_like_name(v):
    """Heurística: contiene al menos dos letras seguidas (es un nombre, no un id numérico)."""
    return bool(re.search(r"[A-Za-zÁÉÍÓÚÑáéíóúñ]{2,}", v or ""))


# Campos de texto libre (prosa) que pueden mencionar personas reales por su nombre.
# Se redactan por completo: no aportan a la lógica de negocio y son imposibles de
# anonimizar token a token con garantías. Se preserva la señal "tenía contenido"
# (relevante p.ej. para QryResumenAdF: "última observación no nula") con un marcador.
REDACT = {
    "AdF": ["observaciones"],
    "HorasCursoSemana": ["OBSERVACIONES"],
    "t_PlanesAccion": ["Descripcion", "RelacionadoCon"],
    "t_SeguimientoAccion": ["Acción"],
    "tblSolicitudFormacion": ["Observaciones", "NombreCurso", "EntidadPonente",
                               "Lugar", "DptoSolicitante"],
    "tblSolicitudPersonal": ["Observaciones"],
}
PLACEHOLDER = "[anonimizado]"


def redact(table, fields, rows):
    for col in REDACT.get(table, []):
        if col in fields:
            for r in rows:
                if (r.get(col) or "").strip():
                    r[col] = PLACEHOLDER
    return rows


# --- 1) Recolectar todos los tokens reales para la anticolisión ---
real_name_fields = {
    "MT": ["ApellidosNombre"],
    "tblComiteAdf": ["ApellidosNombre"],
    "t_PlanesAccion": ["Responsable"],
    "t_SeguimientoAccion": ["Responsable"],
    "tblSolicitudFormacion": ["id_ResponsableDpto"],
}
REAL_TOKENS = set()
for tbl, cols in real_name_fields.items():
    _, rows = load(tbl)
    for row in rows:
        for c in cols:
            v = row.get(c, "")
            if looks_like_name(v):
                REAL_TOKENS |= tokens(v)


def fake_surname():
    for _ in range(200):
        s = strip_accents(fake.last_name()).upper()
        if s and not (tokens(s) & REAL_TOKENS):
            return s
    # último recurso: sufijo sintético
    return "FICT" + str(fake.random_int(100, 999))


def fake_given():
    for _ in range(200):
        g = strip_accents(fake.first_name()).upper()
        if g and not (tokens(g) & REAL_TOKENS):
            return g
    return "NOMBRE" + str(fake.random_int(100, 999))


def new_person():
    """Nombre falso en formato del origen: 'APELLIDO1 APELLIDO2, NOMBRE'."""
    a1, a2, g = fake_surname(), fake_surname(), fake_given()
    full = f"{a1} {a2}, {g}"
    email = f"{g[0].lower()}.{a1.lower()}@example.test"
    return full, email


# --- 2) Mapa consistente por id_RH (misma persona → mismo alias en todas las tablas) ---
alias_by_idrh = {}
alias_by_string = {}


def alias_for_idrh(idrh):
    key = (idrh or "").strip().split(".")[0]
    if key and key not in alias_by_idrh:
        alias_by_idrh[key] = new_person()
    return alias_by_idrh.get(key) if key else new_person()


def alias_for_string(s):
    s = (s or "").strip()
    if s not in alias_by_string:
        alias_by_string[s] = new_person()
    return alias_by_string[s]


def write(name, fieldnames, rows):
    os.makedirs(DST, exist_ok=True)
    redact(name, fieldnames, rows)
    with open(os.path.join(DST, name + ".csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(rows)


def main():
    os.makedirs(DST, exist_ok=True)

    # MT: fija el alias por id_RH
    fields, rows = load("MT")
    for r in rows:
        r["ApellidosNombre"] = alias_for_idrh(r["id_RH"])[0]
    write("MT", fields, rows)

    # tblComiteAdf: reusa alias por id_RH; email derivado del alias
    fields, rows = load("tblComiteAdf")
    for r in rows:
        full, email = alias_for_idrh(r["id_RH"])
        r["ApellidosNombre"] = full
        if r.get("Email", "").strip():
            r["Email"] = email
        if r.get("Email2", "").strip():
            r["Email2"] = email
    write("tblComiteAdf", fields, rows)

    # Responsables en texto libre (no ligados a id_RH fiable)
    for tbl, col in [("t_PlanesAccion", "Responsable"), ("t_SeguimientoAccion", "Responsable")]:
        fields, rows = load(tbl)
        for r in rows:
            if looks_like_name(r.get(col, "")):
                r[col] = alias_for_string(r[col])[0]
        write(tbl, fields, rows)

    # Solicitud: id_ResponsableDpto puede ser nombre o id numérico
    fields, rows = load("tblSolicitudFormacion")
    for r in rows:
        v = r.get("id_ResponsableDpto", "")
        if looks_like_name(v):
            r["id_ResponsableDpto"] = alias_for_string(v)[0]
    write("tblSolicitudFormacion", fields, rows)

    # Resto de tablas migradas: copia fiel (sin datos personales)
    already = {"MT", "tblComiteAdf", "t_PlanesAccion", "t_SeguimientoAccion", "tblSolicitudFormacion"}
    for tbl in MIGRATE:
        if tbl in already:
            continue
        fields, rows = load(tbl)
        write(tbl, fields, rows)

    print(f"Fixture generado en {DST}/ ({len(MIGRATE)} tablas).")
    print(f"Personas anonimizadas por id_RH: {len(alias_by_idrh)}; por texto libre: {len(alias_by_string)}.")
    print(f"Tokens reales usados en anticolisión: {len(REAL_TOKENS)}.")


if __name__ == "__main__":
    main()
