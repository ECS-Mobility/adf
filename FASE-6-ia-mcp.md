# FASE 6 — Capa IA: servidor MCP y scoring de recomendación de formación

## Objetivo

Exponer la herramienta a OpenClaw/Claude vía MCP y añadir la recomendación de
"a quién formar" como sistema de soporte a decisión: scoring determinista, explicable
y auditable; el LLM explica y conversa, nunca decide.

## Principio de diseño (no negociable)

Las decisiones sobre formación de trabajadores son de alto impacto y entran en
territorio regulado (AI Act). Por tanto:
- El ranking lo produce una función determinista con pesos explícitos y versionados.
- Toda recomendación almacena su desglose de scoring (reproducible).
- La UI presenta las recomendaciones como propuesta; la acción la toma una persona.
- El LLM se usa para: redactar la explicación en lenguaje natural del desglose,
  responder preguntas vía MCP y generar borradores (plan anual, actas). Nada más.

## Tareas

1. **Scoring de recomendación** (servicio en backend, sin LLM):
   - Factores: gap de cobertura por función×turno (peso alto), riesgo contractual
     (fin de contrato de los aptos actuales), adyacencia de competencias (funciones
     con actividades compartidas con las ya dominadas), coste de oportunidad (no
     proponer al único apto de otra función crítica), progresión histórica del
     empleado (valoraciones).
   - Pesos en BD, editables por admin, con versionado: cada recomendación guarda la
     versión de pesos usada.
   - Endpoint: top-N recomendaciones por función o por empleado, con desglose por factor.
   - Validar los pesos iniciales con Erik antes de dar por buena la primera versión.
2. **Vista de recomendaciones** en la UI: ranking con desglose visual por factor,
   y acción directa "abrir adiestramiento" desde la recomendación.
3. **Servidor MCP** (`mcp/`, Python, streamable HTTP) sobre la API con service token
   propio y rol de solo lectura + tools:
   - `get_matrix(area?, turno?, funcion?)` — matriz filtrada
   - `get_coverage_gaps(umbral?)` — funciones en riesgo
   - `get_employee_record(id|nombre)` — ficha e historial
   - `get_training_recommendations(funcion?, top_n?)` — scoring con desglose
   - `get_open_alerts()` — alertas activas
   - `simulate_absence(empleado_ids[])` — impacto en cobertura
   - Sin tools de escritura en la primera versión: la mutación por voz/chat se
     valorará después con Erik.
4. **Explicación LLM**: endpoint que toma el desglose de una recomendación y produce
   el párrafo explicativo. Proveedor configurable; por defecto el Ollama local de
   Erik (URL en `.env`), con la API de Anthropic como alternativa opcional. La
   explicación se marca como generada y cachea.
5. **Integración OpenClaw**: documentar en `docs/OPENCLAW.md` el registro del MCP y
   el consumo del webhook de alertas de fase 5. Las credenciales las configura Erik.
6. Tests: scoring con casos sintéticos de resultado conocido (golden tests), contrato
   de cada tool MCP, y test de que el desglose almacenado reproduce el ranking.

## Fuera de alcance

- Escritura vía MCP/voz.
- Cualquier decisión automatizada sin validación humana.

## Criterio de cierre

OpenClaw responde correctamente a consultas reales contra el fixture vía MCP;
el scoring reproduce los golden tests; Erik ha validado pesos y desgloses; la
explicación LLM funciona contra Ollama local. Tests en verde.
