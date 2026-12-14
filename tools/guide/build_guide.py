"""Build the standalone field guide with Python 3 and an imported Godot project."""
import argparse
import base64
import json
import subprocess
import tempfile
from pathlib import Path

KIT = Path(__file__).resolve().parent
ROOT = KIT.parent.parent
parser = argparse.ArgumentParser(description="Compile the ShiroSync guide")
parser.add_argument("--godot", default="godot")
parser.add_argument("--project", type=Path, default=ROOT)
parser.add_argument("--data", type=Path, help="Reuse a JSON export instead of running Godot")
parser.add_argument("--out", type=Path, default=KIT / "霜痕手册.html")
args = parser.parse_args()
with tempfile.TemporaryDirectory(prefix="field_guide_") as tmp:
    source = args.data or Path(tmp) / "atlas.json"
    if not args.data:
        subprocess.run([args.godot, "--headless", "--path", str(args.project.resolve()),
                        "--script", str(KIT / "export_guide.gd"), "--", str(source)], check=True)
    data = json.loads(source.read_text(encoding="utf-8"))
battle = (KIT / "battle.png").read_bytes()
data["snow"] = "data:image/png;base64," + base64.b64encode((KIT / "porch.png").read_bytes()).decode("ascii")
data["pine"] = json.loads((KIT / "pine_routes.json").read_text(encoding="utf-8"))
data["paper"] = "data:image/png;base64," + base64.b64encode((KIT / "paper.png").read_bytes()).decode("ascii")
data["battle"] = "data:image/png;base64," + base64.b64encode(battle).decode("ascii")
template = (KIT / "guide.template.html").read_text(encoding="utf-8")
assert template.count("__FIELD_DATA__") == 1
literal = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
result = template.replace("__FIELD_DATA__", literal)
args.out.parent.mkdir(exist_ok=True, parents=True)
args.out.write_text(result, encoding="utf-8")
print("GUIDE", args.out.name, args.out.stat().st_size, "bytes")
