# Esquemas de datos — v2

Contratos JSON Schema (borrador 2020-12) del contenido de NÁCAR. Las definiciones son datos estáticos; el estado runtime (HP, cooldowns, afijos rodados ya en partida) se modela aparte y nunca referencia nodos guardados.

| Esquema | Qué describe |
|---|---|
| `ability.schema.json` | Habilidad activa: tags, entrega, recurso, perfil de daño, especialización |
| `conduit.schema.json` | Conducto de soporte y su compatibilidad por tags |
| `build.schema.json` | Configuración de build: 0–5 habilidades, maestría nullable |
| `affix-definition.schema.json` | Familia de afijo (prefijo/sufijo, grupo, tiers T1–T5) |
| `item-definition.schema.json` | Base de objeto (slot, familia de arma, implícitos) |
| `item.schema.json` | Instancia rodada (rareza, afijos concretos, ranura equipada `ring_a`/`ring_b`) |

Ejemplos representativos en `examples/` (17): habilidades de melee, proyectil, trampa, tótem, maldición, cadena, teletransporte y definitiva; 2 conductos; 2 afijos; 2 bases e instancias; 1 build temprana con 2/5 ranuras y maestría `null`.

## Validación

```bash
pip install jsonschema
python3 tools/validate_data.py
```

El script verifica el **metamodelo** de cada esquema, valida cada ejemplo contra su esquema y aplica las reglas cruzadas que JSON Schema no expresa (suma de fracciones de daño ≤ 1, unicidad de `slot_index`, compatibilidad conducto↔habilidad por tags, clase↔build, máximo 2 prefijos/sufijos y unicidad de grupo en items, secuencia T1–T5 y rangos de roll en afijos, coherencia instancia↔definición). Validez sintáctica del JSON ≠ validez de contrato: hay que ejecutar este script.

## Registro cerrado de tags

Formato `namespace:valor`. Una tag fuera de esta tabla no valida. Los namespaces separan los ejes que la v1 mezclaba (CR-02/CR-03):

| Namespace | Valores |
|---|---|
| `use:` | `attack`, `spell`, `minion`, `trap`, `totem`, `mobility`, `guard`, `curse`, `channel`, `ultimate`, `empower` |
| `delivery:` | `melee`, `projectile`, `area`, `cone`, `line`, `chain`, `ground`, `self`, `targeted`, `summon`, `dash`, `teleport` |
| `damage:` | `physical`, `fire`, `frost`, `storm`, `decay` |
| `function:` | `single_target`, `clear`, `control`, `defense`, `resource`, `mark`, `support`, `interrupt`, `counter`, `summon` |
| `status:` | `bleed`, `burn`, `chill`, `freeze`, `shock`, `ruin`, `stagger` |
| `behavior:` | `pierce`, `fork`, `bounce`, `return`, `charge`, `repeat`, `risk` |

Notas de mapeo desde el catálogo (`docs/06_CATALOGO_HABILIDADES.md`): `summon` como tag pasa a `use:minion`/`use:totem` + `function:summon`; `mobility` como rol se conserva en `role`, no como `function:`; `burn/chill/shock/bleed` son `status:`; `fork/pierce/charge/counter/interrupt` quedan en `behavior:`/`function:` según su eje. La transformación «Monolito» del Tótem de Vigilia se identifica como `monolito_tom` en el ejemplo para no colisionar con la maestría Monolito del Tejedor.

## Cambios incompatibles v1 → v2 (2027-01-01)

Motivo: CR-03, CR-04, CR-11 de `AUDITORIA_FASE_10.md`. No hay instancias v1 en producción; la ruptura es segura.

1. **Tags namespaced y cerrados.** Toda tag v1 suelta (`attack`, `melee`, `physical`…) deja de validar; ahora `use:attack`, `delivery:melee`, `damage:physical`.
2. **`ability`:** nuevos `schema_version: 2`, `resource_id` (qué recurso de clase gasta), `empowered_cost` (coste condicional del catálogo), `damage_profile` estructurado (scaling, tipos con fracción, conversiones) en sustitución de `base_damage`/`weapon_coefficient` sueltos, `resource_gain_icd_sec`, `max_repeats`, `support_compatibility` por tags, y nodos de especialización como objetos (`id/kind/cost`, mínimo 1 por ruta; la v1 admitía rutas vacías).
3. **`build`:** `active_skills` pasa de exactamente 5 a **0–5** con `slot_index` (D-08: ranuras opcionales, definitiva compite por una ranura); `mastery_id` admite `null` (antes del desbloqueo); `gear_ids` → `equipped_item_ids`; nuevos `specialization_points` por habilidad.
4. **Items separados en definición e instancia.** Desaparece la mezcla v1: `item-definition.schema.json` (base) y `item.schema.json` (instancia) son contratos distintos. La instancia exige `kind` y `group_id` por afijo; `slot` equipado admite `ring_a`/`ring_b`; `relic_power` (string libre) → `relic_power_id` (referencia).
5. **Nuevos contratos:** `conduit.schema.json` y `affix-definition.schema.json` (la v1 no tenía forma de validar conductos ni familias de afijos).

## Pendiente (fuera de v2)

El esquema de enemigo v2 (VS-00, `enemy.schema.json` + 4 ejemplos: Hostigador, Bruto, Heraldo élite y Campanero Ciego) ya existe y se valida junto a los demás (7 esquemas y 21 ejemplos positivos en total). Esquemas de estado alterado, clase/maestría, nodo pasivo y guardado se definirán cuando existan esos sistemas; el formato de guardado v1 está especificado en `docs/19` §9. Las reglas cruzadas de `tools/validate_data.py` se extienden con cada contrato nuevo.

## Actualizacion PRE-05 (2027-01-01)

- **Determinacion transformaciones/especializaciones:** las transformaciones mayores son entradas independientes del arbol (no nodos de ruta). El validador exige ids unicos y sin colision con nodos, y que la `transformation_id` de una build exista en la habilidad; `requires_route_points` se comprueba en runtime al distribuir puntos por ruta.
- **Corpus negativo:** `examples-negative/` con `manifest.json` (15 casos: tag fuera de registro, tipo duplicado, fracciones > 1, ciclo de conversion, suma de conversion > 1, nodo duplicado, `requires_node_id` inexistente, 6 habilidades, slot duplicado, transformacion inexistente, conducto incompatible, 3 prefijos, definicion desconocida, roll fuera de tier, tiers desordenados). `tools/validate_data.py` exige que cada negativo sea rechazado por su regla.
- **Endurecimientos PRE-05 del validador:** ids duplicados por categoria, unicidad de tipo de dano, validacion de conversiones (pares unicos, suma por origen <= 1, origen presente en `damage_types`, sin ciclos), `requires_node_id` resoluble, rangos de tier crecientes sin solape, afijo admisible en la base destino e integridad de referencias item<->definicion<->afijo.
- **Semantica de conversion para el resolver:** `fraction` es la parte de la cantidad **original** del tipo origen que pasa al destino, una sola vez; el escalado especifico se aplica por tipo final (ver `docs/08_COMBATE_BALANCE.md` §2.bis y `scripts/gameplay/combat/damage_resolver.gd`).
