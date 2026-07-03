"""Análisis de anomalías del Access exportado a CSV. Solo lectura, no toca datos reales fuera de data/."""
import csv, os, re
from collections import Counter

CSV = "data/raw/csv"

def load(name):
    path = os.path.join(CSV, name + ".csv")
    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        return list(csv.DictReader(f))

def col(rows, c):
    return [r.get(c, "") for r in rows]

def nonempty(vals):
    return [v for v in vals if v is not None and v.strip() != ""]

def as_set(rows, c):
    return set(v.strip() for v in nonempty(col(rows, c)))

def is_intlike(v):
    v = v.strip()
    return bool(re.fullmatch(r"-?\d+(\.0+)?", v))

def report(title):
    print("\n" + "=" * 60)
    print(title)
    print("=" * 60)

# --- Carga ---
MT = load("MT")
AdF = load("AdF")
Func = load("Funciones")
FuncActiv = load("FuncActiv")
HCS = load("HorasCursoSemana")
Descr = load("DescrContratos")

report("CONTEOS BASE")
for n, r in [("MT", MT), ("AdF", AdF), ("Funciones", Func), ("FuncActiv", FuncActiv),
             ("HorasCursoSemana", HCS), ("DescrContratos", Descr)]:
    print(f"  {n}: {len(r)} filas")

# --- id_RH: unicidad y tipos ---
report("MT.id_RH — unicidad y formato")
ids = col(MT, "id_RH")
c = Counter(v.strip() for v in ids)
dups = {k: v for k, v in c.items() if v > 1 and k != ""}
print(f"  ids no vacíos: {len(nonempty(ids))}  distintos: {len(as_set(MT,'id_RH'))}")
print(f"  duplicados: {dups if dups else 'ninguno'}")
floatish = [v for v in nonempty(ids) if "." in v]
print(f"  con parte decimal (DOUBLE): {len(floatish)} ej: {floatish[:5]}")

mt_ids = set()
for v in nonempty(ids):
    mt_ids.add(v.strip().split(".")[0])

# --- Huérfanos: AdF -> MT / Funciones ---
report("HUÉRFANOS AdF")
func_ids = set(v.strip() for v in nonempty(col(Func, "id_Func")))
def norm(v): return v.strip().split(".")[0]
adf_rh = [norm(v) for v in nonempty(col(AdF, "id_RH"))]
adf_func = [norm(v) for v in nonempty(col(AdF, "id_Func"))]
orph_rh = [v for v in adf_rh if v not in mt_ids]
orph_func = [v for v in adf_func if v not in func_ids]
print(f"  AdF.id_RH sin MT: {len(orph_rh)} -> {sorted(set(orph_rh))[:10]}")
print(f"  AdF.id_Func sin Funciones: {len(orph_func)} -> {sorted(set(orph_func))[:10]}")
# encargado / instructor deben existir en MT
adf_enc = [norm(v) for v in nonempty(col(AdF, "id_Encargado"))]
adf_ins = [norm(v) for v in nonempty(col(AdF, "id_Instructor"))]
print(f"  AdF.id_Encargado sin MT: {len([v for v in adf_enc if v not in mt_ids])}")
print(f"  AdF.id_Instructor sin MT: {len([v for v in adf_ins if v not in mt_ids])}")

# --- Huérfanos HorasCursoSemana -> AdF ---
report("HUÉRFANOS HorasCursoSemana")
adf_key = set(v.strip() for v in nonempty(col(AdF, "id_AdF")))
hcs_adf = [v.strip() for v in nonempty(col(HCS, "id_AdF"))]
orph_hcs = [v for v in hcs_adf if v not in adf_key]
print(f"  HCS.id_AdF sin AdF: {len(orph_hcs)} de {len(hcs_adf)} -> {sorted(set(orph_hcs))[:10]}")
hcs_rh = [norm(v) for v in nonempty(col(HCS, "id_RH"))]
print(f"  HCS.id_RH sin MT: {len([v for v in hcs_rh if v not in mt_ids])}")

# --- FuncActiv -> Funciones ---
report("HUÉRFANOS FuncActiv")
fa_func = [norm(v) for v in nonempty(col(FuncActiv, "id_Func"))]
print(f"  FuncActiv.id_Func sin Funciones: {len([v for v in fa_func if v not in func_ids])}")
print(f"  funciones distintas en FuncActiv: {len(set(fa_func))} (de {len(func_ids)} en Funciones)")

# --- Tipos incoherentes apto/eficacia ---
report("TIPOS apto/eficacia")
print("  AdF.Apto valores:", Counter(v.strip() for v in col(AdF, "Apto")))
print("  AdF.Eficacia valores:", Counter(v.strip() for v in col(AdF, "Eficacia")))
print("  HCS.APTO valores:", dict(Counter(v.strip() for v in col(HCS, "APTO")).most_common(10)))
print("  HCS.EFICACIA valores:", dict(Counter(v.strip() for v in col(HCS, "EFICACIA")).most_common(10)))

# --- Conocimiento / rendimiento rango ---
report("RANGOS conocimiento (1-4) / rendimiento (1-3)")
kn = Counter(v.strip() for v in col(HCS, "Conocimiento"))
rd = Counter(v.strip() for v in col(HCS, "Rendimiento"))
print("  Conocimiento:", dict(sorted(kn.items())))
print("  Rendimiento:", dict(sorted(rd.items())))

# --- Nulos relevantes ---
report("NULOS relevantes")
def pct_empty(rows, c):
    vals = col(rows, c); e = len(rows) - len(nonempty(vals))
    return f"{e}/{len(rows)}"
print(f"  MT.Contrato vacío: {pct_empty(MT,'Contrato')}")
print(f"  MT.Area vacío: {pct_empty(MT,'Area')}")
print(f"  MT.Rol vacío: {pct_empty(MT,'Rol')}")
print(f"  MT.Fecha fin vacío: {pct_empty(MT,'Fecha fin')} (esperado: contratos indefinidos)")
print(f"  AdF.FcFin vacío (adf en curso): {pct_empty(AdF,'FcFin')}")
print(f"  AdF.id_RH vacío: {pct_empty(AdF,'id_RH')}")
print(f"  AdF.id_Instructor vacío: {pct_empty(AdF,'id_Instructor')}")

# --- Contrato -> DescrContratos ---
report("MT.Contrato -> DescrContratos")
descr_ids = set(norm(v) for v in nonempty(col(Descr, "Contrato")))
mt_contr = [norm(v) for v in nonempty(col(MT, "Contrato"))]
print(f"  contratos en MT sin descripción: {sorted(set(v for v in mt_contr if v not in descr_ids))}")

# --- Rol / Area distintos (para entender dominio) ---
report("DOMINIOS MT")
print("  Rol:", dict(Counter(v.strip() for v in col(MT,'Rol')).most_common()))
print("  Nivel:", dict(Counter(v.strip() for v in col(MT,'Nivel')).most_common()))
print("  Area (top):", dict(Counter(v.strip() for v in col(MT,'Area')).most_common(15)))
print("  SITU:", dict(Counter(v.strip() for v in col(MT,'SITU')).most_common()))

# --- AdF.id_AdF duplicados ---
report("AdF.id_AdF duplicados")
cadf = Counter(v.strip() for v in nonempty(col(AdF,'id_AdF')))
dadf = {k:v for k,v in cadf.items() if v>1}
print(f"  claves duplicadas: {len(dadf)} -> {dict(list(dadf.items())[:5])}")
