"""Validate that inhabited districts differ structurally, not only by paint."""
from __future__ import annotations
from resource_paths import SCENE_DIRS, SURFACES
import json
import re
from pathlib import Path


def audit(root: Path) -> dict:
    forge = root / "制作源" / "forge"
    scenes = root
    manifest_path = forge / "architecture_styles.json"
    manifest = json.loads(manifest_path.read_text("utf-8"))
    report = {"version": manifest["version"], "districts": {}, "ok": True}
    families = set()
    for key, spec in manifest["districts"].items():
        scene_path = scenes / SCENE_DIRS[key] / f"{key}.tscn"
        source_path = forge / f"{key}.py"
        text = scene_path.read_text("utf-8") if scene_path.is_file() else ""
        source = source_path.read_text("utf-8") if source_path.is_file() else ""
        missing_signature = [token for token in spec["signature"] if token not in text]
        missing_builders = [token for token in spec["builders"] if not re.search(rf"\b{re.escape(token)}\s*\(", source)]
        missing_materials = []
        for material in spec["materials"]:
            if not (root / "地图" / "公共资源" / "材质" / SURFACES.get(material,"其他") / f"{material}.tres").is_file():
                missing_materials.append(material)
            if not (root / "地图" / "公共资源" / "贴图" / SURFACES.get(material,"其他") / f"{material}_n.png").is_file():
                missing_materials.append(f"{material}_n")
        result = {
            "family": spec["family"],
            "signature_nodes": len(spec["signature"]) - len(missing_signature),
            "builders": len(spec["builders"]) - len(missing_builders),
            "materials_and_normals": len(spec["materials"]) * 2 - len(missing_materials),
            "missing_signature": missing_signature,
            "missing_builders": missing_builders,
            "missing_materials": missing_materials,
            "scene_root": bool(re.search(r'^\[node name="[^"]+" type="Node3D"', text, re.M)),
        }
        result["ok"] = not (missing_signature or missing_builders or missing_materials or not result["scene_root"])
        report["districts"][key] = result
        if "parent" in spec:
            report["ok"] &= manifest["districts"][spec["parent"]]["family"] == spec["family"]
        else:
            families.add(spec["family"])
        report["ok"] &= result["ok"]
    report["unique_structural_families"] = len(families)
    report["ok"] &= len(families) == sum("parent" not in spec for spec in manifest["districts"].values())
    output = forge / "architecture_style_audit.json"
    output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", "utf-8")
    if not report["ok"]:
        problems = []
        for key, result in report["districts"].items():
            if not result["ok"]:
                problems.append(f"{key}: {result}")
        raise SystemExit("Architecture style audit failed\n" + "\n".join(problems))
    print("Architecture audit passed", len(report["districts"]), "districts with", report["unique_structural_families"], "distinct structural families.", flush=True)
    return report


if __name__ == "__main__":
    audit(Path(__file__).resolve().parents[2])
