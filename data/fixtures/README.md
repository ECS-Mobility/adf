# data/fixtures — datos anonimizados (versionados)

Fixture generado en la fase 0 a partir del Access, con nombres y emails ficticios
(Faker, seed fija) y campos de texto libre redactados. Preserva ids, relaciones,
áreas, contratos y fechas para poder probar la lógica de negocio.

- Generar: `python scripts/anonymize.py`
- Verificar (que no filtra datos reales): `python scripts/verify_fixture.py`

**Nunca** sustituir estos ficheros por datos reales: los datos reales viven solo en
`data/raw/` (gitignored).
