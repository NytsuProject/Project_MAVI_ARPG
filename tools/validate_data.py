#!/usr/bin/env python3
"""Valida esquemas v2 (Draft 2020-12) y ejemplos de schemas/examples/.

Uso:  python3 tools/validate_data.py
Requiere: pip install jsonschema
Valida (1) el metamodelo de cada esquema, (2) cada ejemplo contra su esquema,
y (3) reglas cruzadas que JSON Schema no puede expresar (fracciones que
suman <=1, unicidad de slots de build, conteo prefijo/sufijo de items,
secuencia de tiers de afijo, compatibilidad clase/maestria de ejemplos).
Sale con codigo 1 si algo falla.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCHEMAS = ROOT / "schemas"
EXAMPLES = SCHEMAS / "examples"

SCHEMA_FILES = {
    "ability": "ability.schema.json",
    "conduit": "conduit.schema.json",
    "build": "build.schema.json",
    "affix-definition": "affix-definition.schema.json",
    "item-definition": "item-definition.schema.json",
    "item": "item.schema.json",
}

EXAMPLE_SCHEMA_PREFIXES = [
    ("ability_", "ability"),
    ("conduit_", "conduit"),
    ("build_", "build"),
    ("affix_", "affix-definition"),
    ("item-definition_", "item-definition"),
    ("item_", "item"),
]


def load_json(path: Path):
    with path.open(encoding="utf-8") as fh:
        return json.load(fh)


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

    def validator_for(key: str) -> Draft202012Validator:
        return Draft202012Validator(schemas[key], registry=registry)

    examples: dict[str, list[dict]] = {key: [] for key in SCHEMA_FILES}
    for path in sorted(EXAMPLES.glob("*.json")):
        key = next((k for prefix, k in EXAMPLE_SCHEMA_PREFIXES if path.name.startswith(prefix)), None)
        if key is None:
            errors.append(f"{path.name}: sin esquema asociado")
            continue
        data = load_json(path)
        errs = sorted(validator_for(key).iter_errors(data), key=lambda e: list(e.path))
        if errs:
            for e in errs:
                loc = ".".join(str(p) for p in e.path) or "<raiz>"
                errors.append(f"{path.name}: {loc}: {e.message}")
        else:
            print(f"PASO  ejemplo {key}: {path.name}")
        examples[key].append(data)

    # --- Reglas cruzadas -------------------------------------------------
    abilities = {a["id"]: a for a in examples["ability"]}
    conduits = {c["id"]: c for c in examples["conduit"]}
    affixes = {a["id"]: a for a in examples["affix-definition"]}
    item_defs = {d["id"]: d for d in examples["item-definition"]}

    for a in examples["ability"]:
        types = a["damage_profile"]["damage_types"]
        total = sum(t["fraction"] for t in types)
        if total > 1.0 + 1e-9:
            errors.append(f"ability {a['id']}: fracciones de tipo suman {total} > 1")
        for conv in a["damage_profile"].get("conversions") or []:
            if conv["from_type"] == conv["to_type"]:
                errors.append(f"ability {a['id']}: conversion del mismo tipo {conv['from_type']}")
        node_ids = [n["id"] for r in a["specialization"]["routes"] for n in r["nodes"]]
        if len(node_ids) != len(set(node_ids)):
            errors.append(f"ability {a['id']}: nodos de especializacion duplicados")
        route_ids = [r["id"] for r in a["specialization"]["routes"]]
        if len(route_ids) != len(set(route_ids)):
            errors.append(f"ability {a['id']}: rutas duplicadas")
        for tr in a["specialization"]["major_transformations"]:
            if tr["id"] not in node_ids and not any(tr["id"] == t["id"] for t in a["specialization"]["major_transformations"]):
                errors.append(f"ability {a['id']}: transformacion huerfana {tr['id']}")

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

    for b in examples["build"]:
        slots = [s["slot_index"] for s in b["active_skills"]]
        if len(slots) != len(set(slots)):
            errors.append(f"build {b['id']}: slot_index duplicado {slots}")
        for s in b["active_skills"]:
            ab = abilities.get(s["ability_id"])
            if ab is None:
                errors.append(f"build {b['id']}: habilidad desconocida {s['ability_id']}")
                continue
            if ab["class_id"] != b["class_id"]:
                errors.append(f"build {b['id']}: {s['ability_id']} es de {ab['class_id']}, no de {b['class_id']}")
            for cid in s.get("conduits") or []:
                conduit = conduits.get(cid)
                if conduit is None:
                    errors.append(f"build {b['id']}: conducto desconocido {cid}")
                elif not conduit_ok(conduit, ab):
                    errors.append(f"build {b['id']}: conducto {cid} incompatible con {s['ability_id']} por tags")

    for a in examples["affix-definition"]:
        tiers = [t["tier"] for t in a["tier_ranges"]]
        if tiers != [1, 2, 3, 4, 5]:
            errors.append(f"affix {a['id']}: tier_ranges no es T1..T5 en orden: {tiers}")
        for t in a["tier_ranges"]:
            if t["min_roll"] > t["max_roll"]:
                errors.append(f"affix {a['id']} T{t['tier']}: min_roll > max_roll")

    for it in examples["item"]:
        prefixes = [x for x in it["affixes"] if x["kind"] == "prefix"]
        suffixes = [x for x in it["affixes"] if x["kind"] == "suffix"]
        if len(prefixes) > 2 or len(suffixes) > 2:
            errors.append(f"item {it['id']}: mas de 2 prefijos/sufijos ({len(prefixes)}P/{len(suffixes)}S)")
        groups = [x["group_id"] for x in it["affixes"]]
        if len(groups) != len(set(groups)):
            errors.append(f"item {it['id']}: grupo de afijo duplicado")
        if it["rarity"] == "base" and it["affixes"]:
            errors.append(f"item {it['id']}: rareza base con afijos")
        if it["rarity"] == "tempered" and not (len(prefixes) == 1 and len(suffixes) == 1):
            errors.append(f"item {it['id']}: templado debe ser exactamente 1P+1S")
        if it["rarity"] == "relic" and len(it["affixes"]) > 2:
            errors.append(f"item {it['id']}: reliquia con mas de 2 afijos variables")
        if it["rarity"] == "relic" and not it.get("relic_power_id"):
            errors.append(f"item {it['id']}: reliquia sin relic_power_id")
        definition = item_defs.get(it["definition_id"])
        if definition is None:
            errors.append(f"item {it['id']}: definicion desconocida {it['definition_id']}")
            continue
        base_slot = definition["slot"]
        equipped = it["slot"]
        if base_slot == "ring":
            if equipped not in ("ring_a", "ring_b"):
                errors.append(f"item {it['id']}: anillo equipado en slot invalido {equipped}")
        elif equipped != base_slot:
            errors.append(f"item {it['id']}: slot {equipped} no coincide con definicion {base_slot}")
        if not (definition["item_level_min"] <= it["item_level"] <= definition["item_level_max"]):
            errors.append(f"item {it['id']}: item_level fuera de la definicion")
        for x in it["affixes"]:
            affix = affixes.get(x["affix_id"])
            if affix is None:
                errors.append(f"item {it['id']}: afijo desconocido {x['affix_id']}")
                continue
            if affix["kind"] != x["kind"] or affix["group_id"] != x["group_id"]:
                errors.append(f"item {it['id']}: afijo {x['affix_id']} con kind/grupo distinto de su definicion")
            tier_range = next((t for t in affix["tier_ranges"] if t["tier"] == x["tier"]), None)
            if tier_range and not (tier_range["min_roll"] <= x["roll"] <= tier_range["max_roll"]):
                errors.append(f"item {it['id']}: roll {x['roll']} fuera de T{x['tier']} de {x['affix_id']}")

    if errors:
        print("\nFALLO la validacion:")
        for e in errors:
            print(f"  - {e}")
        return 1
    total = sum(len(v) for v in examples.values())
    print(f"\nVALIDACION COMPLETA PASO: {len(SCHEMA_FILES)} esquemas v2, {total} ejemplos, reglas cruzadas OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
