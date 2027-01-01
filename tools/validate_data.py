#!/usr/bin/env python3
"""Valida esquemas v2 (Draft 2020-12), ejemplos y ejemplos negativos.

Uso:  python3 tools/validate_data.py
Requiere: pip install jsonschema

Valida (1) el metamodelo de cada esquema, (2) ejemplos positivos contra su
esquema y contra las reglas cruzadas, (3) que cada ejemplo negativo de
schemas/examples-negative/ (segun su manifiesto) ES rechazado por el esquema
o por su regla cruzada concreta. Sale con codigo 1 si algo falla.

Determinacion de diseno (PRE-05): las transformaciones mayores son entradas
INDEPENDIENTES del arbol de especializacion (docs/05: "solo puede activar una
transformacion mayor por habilidad"), no nodos de ruta. Por tanto el
validador NO exige que existan como nodos; si exige unicidad de sus ids y
que no colisionen con ids de nodo (las referencias serian ambiguas). La
condicion requires_route_points se verifica en runtime, cuando la build
conozca la distribucion por ruta; aqui solo se valida la existencia.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCHEMAS = ROOT / "schemas"
EXAMPLES = SCHEMAS / "examples"
NEGATIVES = SCHEMAS / "examples-negative"

SCHEMA_FILES = {
    "ability": "ability.schema.json",
    "conduit": "conduit.schema.json",
    "build": "build.schema.json",
    "affix-definition": "affix-definition.schema.json",
    "item-definition": "item-definition.schema.json",
    "item": "item.schema.json",
    "enemy": "enemy.schema.json",
}

EXAMPLE_SCHEMA_PREFIXES = [
    ("ability_", "ability"),
    ("conduit_", "conduit"),
    ("build_", "build"),
    ("affix_", "affix-definition"),
    ("item-definition_", "item-definition"),
    ("item_", "item"),
    ("enemy_", "enemy"),
]

DAMAGE_TYPES = {"physical", "fire", "frost", "storm", "decay"}


def load_json(path: Path):
    with path.open(encoding="utf-8") as fh:
        return json.load(fh)


def has_cycle(edges: dict[str, list[str]]) -> bool:
    state: dict[str, int] = {}

    def visit(node: str) -> bool:
        mark = state.get(node, 0)
        if mark == 1:
            return True
        if mark == 2:
            return False
        state[node] = 1
        for nxt in edges.get(node, []):
            if visit(nxt):
                return True
        state[node] = 2
        return False

    return any(visit(n) for n in list(edges))


def check_ability(a: dict) -> list[str]:
    errors: list[str] = []
    label = f"ability {a.get('id', '?')}"
    profile = a.get("damage_profile") or {}
    types = [t.get("type") for t in profile.get("damage_types") or []]
    if len(types) != len(set(types)):
        dupes = sorted({t for t in types if types.count(t) > 1})
        errors.append(f"{label}: tipo de dano duplicado: {dupes}")
    total = sum(float(t.get("fraction", 0.0)) for t in profile.get("damage_types") or [])
    if total > 1.0 + 1e-9:
        errors.append(f"{label}: fracciones de tipo suman {total} > 1")
    edges: dict[str, list[str]] = {}
    seen_pairs: set[tuple[str, str]] = set()
    per_from: dict[str, float] = {}
    for conv in profile.get("conversions") or []:
        frm, to, frac = conv.get("from_type"), conv.get("to_type"), float(conv.get("fraction", 0.0))
        if frm == to:
            errors.append(f"{label}: conversion del mismo tipo {frm}")
            continue
        if frm not in types:
            errors.append(f"{label}: conversion desde tipo no presente en damage_types: {frm}")
            continue
        if (frm, to) in seen_pairs:
            errors.append(f"{label}: conversion duplicada {frm}->{to}")
            continue
        seen_pairs.add((frm, to))
        per_from[frm] = per_from.get(frm, 0.0) + frac
        if per_from[frm] > 1.0 + 1e-9:
            errors.append(f"{label}: fracciones de conversion desde {frm} suman > 1")
        edges.setdefault(frm, []).append(to)
    if has_cycle(edges):
        errors.append(f"{label}: conversiones con ciclo detectado")
    spec = a.get("specialization") or {}
    route_ids = [r.get("id") for r in spec.get("routes") or []]
    if len(route_ids) != len(set(route_ids)):
        errors.append(f"{label}: rutas duplicadas")
    node_ids = [n.get("id") for r in spec.get("routes") or [] for n in r.get("nodes") or []]
    if len(node_ids) != len(set(node_ids)):
        errors.append(f"{label}: nodos de especializacion duplicados")
    node_set = set(node_ids)
    for r in spec.get("routes") or []:
        for n in r.get("nodes") or []:
            req = n.get("requires_node_id")
            if req is not None and req not in node_set:
                errors.append(f"{label}: requires_node_id inexistente: {req}")
    transforms = [t.get("id") for t in spec.get("major_transformations") or []]
    if len(transforms) != len(set(transforms)):
        errors.append(f"{label}: transformaciones duplicadas")
    collisions = sorted(set(transforms) & node_set)
    if collisions:
        errors.append(f"{label}: id de transformacion colisiona con nodo: {collisions}")
    return errors


def conduit_ok(conduit: dict, ability: dict) -> bool:
    tags = set(ability["tags"])
    compat = conduit.get("compatibility") or {}
    if set(compat.get("forbidden_tags") or []) & tags:
        return False
    if not set(compat.get("required_all_tags") or []) <= tags:
        return False
    any_tags = set(compat.get("required_any_tags") or [])
    if any_tags and not (any_tags & tags):
        return False
    return True


def check_build(b: dict, abilities: dict, conduits: dict) -> list[str]:
    errors: list[str] = []
    label = f"build {b.get('id', '?')}"
    slots = [s.get("slot_index") for s in b.get("active_skills") or []]
    if len(slots) != len(set(slots)):
        errors.append(f"{label}: slot_index duplicado {slots}")
    for s in b.get("active_skills") or []:
        ab = abilities.get(s.get("ability_id"))
        if ab is None:
            errors.append(f"{label}: habilidad desconocida {s.get('ability_id')}")
            continue
        if ab["class_id"] != b.get("class_id"):
            errors.append(
                f"{label}: {s.get('ability_id')} es de {ab['class_id']}, no de {b.get('class_id')}"
            )
        transform_ids = {
            t.get("id") for t in ab["specialization"]["major_transformations"]
        }
        chosen = s.get("transformation_id")
        if chosen and chosen not in transform_ids:
            errors.append(
                f"{label}: transformacion '{chosen}' no existe en las "
                f"transformaciones de {s.get('ability_id')}"
            )
        for cid in s.get("conduits") or []:
            conduit = conduits.get(cid)
            if conduit is None:
                errors.append(f"{label}: conducto desconocido {cid}")
            elif not conduit_ok(conduit, ab):
                errors.append(
                    f"{label}: conducto {cid} incompatible con {s.get('ability_id')} por tags"
                )
    return errors


def check_affix(a: dict) -> list[str]:
    errors: list[str] = []
    label = f"affix {a.get('id', '?')}"
    tiers = [t.get("tier") for t in a.get("tier_ranges") or []]
    if tiers != [1, 2, 3, 4, 5]:
        errors.append(f"{label}: tier_ranges no es T1..T5 en orden: {tiers}")
    ranges = a.get("tier_ranges") or []
    for t in ranges:
        if float(t.get("min_roll", 0.0)) > float(t.get("max_roll", 0.0)):
            errors.append(f"{label} T{t.get('tier')}: min_roll > max_roll")
    for prev, cur in zip(ranges, ranges[1:]):
        if float(cur.get("min_roll", 0.0)) <= float(prev.get("max_roll", 0.0)):
            errors.append(f"{label}: rangos de tier solapados o no crecientes en T{cur.get('tier')}")
    return errors


def check_item(it: dict, definitions: dict, affixes: dict) -> list[str]:
    errors: list[str] = []
    label = f"item {it.get('id', '?')}"
    affix_list = it.get("affixes") or []
    prefixes = [x for x in affix_list if x.get("kind") == "prefix"]
    suffixes = [x for x in affix_list if x.get("kind") == "suffix"]
    if len(prefixes) > 2 or len(suffixes) > 2:
        errors.append(f"{label}: mas de 2 prefijos/sufijos ({len(prefixes)}P/{len(suffixes)}S)")
    groups = [x.get("group_id") for x in affix_list]
    if len(groups) != len(set(groups)):
        errors.append(f"{label}: grupo de afijo duplicado")
    if it.get("rarity") == "base" and affix_list:
        errors.append(f"{label}: rareza base con afijos")
    if it.get("rarity") == "tempered" and not (len(prefixes) == 1 and len(suffixes) == 1):
        errors.append(f"{label}: templado debe ser exactamente 1P+1S")
    if it.get("rarity") == "relic" and len(affix_list) > 2:
        errors.append(f"{label}: reliquia con mas de 2 afijos variables")
    if it.get("rarity") == "relic" and not it.get("relic_power_id"):
        errors.append(f"{label}: reliquia sin relic_power_id")
    definition = definitions.get(it.get("definition_id"))
    if definition is None:
        errors.append(f"{label}: definicion desconocida {it.get('definition_id')}")
        return errors
    base_slot = definition.get("slot")
    equipped = it.get("slot")
    if base_slot == "ring":
        if equipped not in ("ring_a", "ring_b"):
            errors.append(f"{label}: anillo equipado en slot invalido {equipped}")
    elif equipped != base_slot:
        errors.append(f"{label}: slot {equipped} no coincide con definicion {base_slot}")
    if not (definition["item_level_min"] <= int(it.get("item_level", 0)) <= definition["item_level_max"]):
        errors.append(f"{label}: item_level fuera de la definicion")
    for x in affix_list:
        affix = affixes.get(x.get("affix_id"))
        if affix is None:
            errors.append(f"{label}: afijo desconocido {x.get('affix_id')}")
            continue
        if affix.get("kind") != x.get("kind") or affix.get("group_id") != x.get("group_id"):
            errors.append(
                f"{label}: afijo {x.get('affix_id')} con kind/grupo distinto de su definicion"
            )
        if base_slot not in (affix.get("slots") or []):
            errors.append(
                f"{label}: afijo {x.get('affix_id')} no admisible en la base {base_slot}"
            )
        tier_range = next(
            (t for t in affix.get("tier_ranges") or [] if t.get("tier") == x.get("tier")), None
        )
        if tier_range and not (
            float(tier_range["min_roll"]) <= float(x.get("roll", 0.0)) <= float(tier_range["max_roll"])
        ):
            errors.append(
                f"{label}: roll {x.get('roll')} fuera de T{x.get('tier')} de {x.get('affix_id')}"
            )
    return errors



def check_enemy(e: dict, definitions: dict) -> list[str]:
    errors: list[str] = []
    label = f"enemy {e.get('id', '?')}"
    attack_ids = [a.get("id") for a in e.get("attacks") or []]
    if len(attack_ids) != len(set(attack_ids)):
        errors.append(f"{label}: ataques duplicados")
    for a in e.get("attacks") or []:
        types = [p.get("type") for p in a.get("portions") or []]
        if len(types) != len(set(types)):
            errors.append(f"{label}: ataque {a.get('id')} con tipo de dano duplicado")
    for d in e.get("drops") or []:
        if definitions and d.get("item_definition_id") not in definitions:
            errors.append(
                f"{label}: drop referencia definicion desconocida {d.get('item_definition_id')}"
            )
        lo = d.get("min_item_level")
        hi = d.get("max_item_level")
        if lo is not None and hi is not None and int(lo) > int(hi):
            errors.append(f"{label}: drop con min_item_level > max_item_level")
    return errors


def duplicate_id_errors(items: list[dict], category: str) -> list[str]:
    ids = [i.get("id") for i in items]
    dupes = sorted({i for i in ids if ids.count(i) > 1})
    return [f"id duplicado en ejemplos {category}: {dupes}"] if dupes else []


def main() -> int:
    try:
        from jsonschema import Draft202012Validator
        from referencing import Registry, Resource
    except ImportError:
        print("FALLO: falta la libreria 'jsonschema'. Instala con: pip install jsonschema")
        return 1

    errors: list[str] = []
    schemas = {}
    resources = []
    for key, fname in SCHEMA_FILES.items():
        schema = load_json(SCHEMAS / fname)
        schemas[key] = schema
        Draft202012Validator.check_schema(schema)
        resources.append((schema["$id"], Resource.from_contents(schema)))
        print(f"PASO  metamodelo v2: {fname}")
    registry = Registry().with_resources(resources)

    def schema_errors(key: str, data: dict) -> list[str]:
        validator = Draft202012Validator(schemas[key], registry=registry)
        out = []
        for e in sorted(validator.iter_errors(data), key=lambda err: list(err.path)):
            loc = ".".join(str(p) for p in e.path) or "<raiz>"
            out.append(f"{loc}: {e.message}")
        return out

    def schema_key_for(path: Path):
        return next(
            (k for prefix, k in EXAMPLE_SCHEMA_PREFIXES if path.name.startswith(prefix)), None
        )

    examples: dict[str, list[dict]] = {key: [] for key in SCHEMA_FILES}
    for path in sorted(EXAMPLES.glob("*.json")):
        key = schema_key_for(path)
        if key is None:
            errors.append(f"{path.name}: sin esquema asociado")
            continue
        data = load_json(path)
        errs = schema_errors(key, data)
        if errs:
            errors.extend(f"{path.name}: {e}" for e in errs)
        else:
            print(f"PASO  ejemplo {key}: {path.name}")
        examples[key].append(data)

    abilities = {a["id"]: a for a in examples["ability"]}
    conduits = {c["id"]: c for c in examples["conduit"]}
    affixes = {a["id"]: a for a in examples["affix-definition"]}
    item_defs = {d["id"]: d for d in examples["item-definition"]}

    for category, items in examples.items():
        errors.extend(duplicate_id_errors(items, category))
    for a in examples["ability"]:
        errors.extend(check_ability(a))
    for b in examples["build"]:
        errors.extend(check_build(b, abilities, conduits))
    for a in examples["affix-definition"]:
        errors.extend(check_affix(a))
    for it in examples["item"]:
        errors.extend(check_item(it, item_defs, affixes))
    for e in examples["enemy"]:
        errors.extend(check_enemy(e, item_defs))

    def cross_errors(key: str, data: dict) -> list[str]:
        if key == "ability":
            return check_ability(data)
        if key == "build":
            return check_build(data, abilities, conduits)
        if key == "affix-definition":
            return check_affix(data)
        if key == "item":
            return check_item(data, item_defs, affixes)
        if key == "enemy":
            return check_enemy(data, item_defs)
        return []

    # --- Ejemplos negativos: cada uno DEBE ser rechazado -------------------
    manifest_path = NEGATIVES / "manifest.json"
    if manifest_path.exists():
        for entry in load_json(manifest_path):
            path = NEGATIVES / entry["file"]
            if not path.exists():
                errors.append(f"negativo {entry['file']}: archivo ausente")
                continue
            key = entry["schema"]
            data = load_json(path)
            combined = schema_errors(key, data) + cross_errors(key, data)
            expect = entry.get("expect", "")
            if not combined:
                errors.append(f"negativo {entry['file']}: NO fue rechazado (debia contener '{expect}')")
            elif expect and not any(expect in e for e in combined):
                errors.append(
                    f"negativo {entry['file']}: rechazado pero sin '{expect}': {combined}"
                )
            else:
                print(f"PASO  negativo {key}: {entry['file']} ({expect})")

    if errors:
        print("\nFALLO la validacion:")
        for e in errors:
            print(f"  - {e}")
        return 1
    total = sum(len(v) for v in examples.values())
    print(f"\nVALIDACION COMPLETA PASO: {len(SCHEMA_FILES)} esquemas v2, {total} ejemplos positivos, negativos rechazados, reglas cruzadas OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
