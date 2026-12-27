"""Rebuild selected Westland surveys, chart leaves and encounter stages locally.

Example: python 制作源/forge/rebuild.py --godot "D:/Godot/Godot_console.exe" lake snow
The default builds the full set of 15 surveys and all 8 combat settings.
"""
from resource_paths import SCENE_DIRS
import argparse
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

from style_audit import audit as audit_architecture

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
SCENES = ROOT
CHARTS = ROOT / "界面" / "地图图册"
DISTRICTS = ("town", "passage", "fen", "estuary", "lake", "chimes", "col", "mist", "snow", "levee", "port", "downs", "gold", "root", "crown")
FIELDS = ("fen", "col", "mist", "levee", "downs", "root", "estuary")
PAINT = ("academy_paint", "paint", "province_paint", "district_paint", "atelier_paint")
STAGES = ("arena", *(f"fight_{k}" for k in FIELDS))

def require(executable):
    resolved = shutil.which(executable)
    if not resolved:
        raise SystemExit("Executable not found: "+executable)
    return str(Path(resolved).resolve())

def run(cmd, env, expect=()):
    print(">",subprocess.list2cmdline([str(x) for x in cmd]),flush=True)
    proc = subprocess.run(cmd, cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          text=True, encoding="utf-8", errors="replace")
    log = proc.stdout
    if proc.returncode or re.search(r"(?:SCRIPT |SHADER )?ERROR:|Failed to load", log):
        print(log[-6000:],file=sys.stderr)
        raise SystemExit("Command failed, status "+str(proc.returncode))
    for key in expect:
        if key+" saved." not in log:
            raise SystemExit("Missing assembly confirmation: "+key)
    for line in log.splitlines():
        if " tris " in line or " saved. " in line or "Baked " in line or "WARNING:" in line:
            print(line,flush=True)

def verify(areas, stages):
    imports = set()
    geometry = set()
    for key in [*areas,*stages]:
        plan = json.loads((SCENES/SCENE_DIRS[key]/(key+".json")).read_text("utf-8"))
        text = (SCENES/SCENE_DIRS[key]/(key+".tscn")).read_text("utf-8")
        if key != plan.get("key") or "MeshInstance3D" not in text:
            raise SystemExit("Scene mismatch: "+key)
        if key in areas:
            if not (CHARTS/(key+".svg")).is_file() or not plan["floors"]:
                raise SystemExit("No map or walkable surfaces for "+key)
            for link in plan.get("transits",{}).values():
                if link["to"] not in DISTRICTS:
                    raise SystemExit("Bad destination: "+link["to"])
        for rel in re.findall(r'path="res://([^"]+)"',text):
            if not (ROOT/rel).is_file():
                raise SystemExit("Missing scene resource: "+rel)
            if rel.endswith(".res"):geometry.add(rel)
            imports.add(rel)
    print("Verified",len(areas),"maps,",len(stages),"stages,",len(geometry),"meshes and",len(imports),"direct scene dependencies.",flush=True)
    # Keep the region dialects auditable. This checks structural scene nodes,
    # modelling builders, and the matching colour/normal material pairs.
    audit_architecture(ROOT)

def main():
    opt=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawTextHelpFormatter)
    opt.add_argument("areas",nargs="*",metavar="AREA",help=", ".join(DISTRICTS))
    opt.add_argument("--godot",default=os.environ.get("GODOT","godot"),help="Godot 4.7 executable, preferably the Windows console build")
    opt.add_argument("--art",action="store_true",help="also rebuild all local texture sheets, cutouts, normal maps and water noise")
    opt.add_argument("--music",action="store_true",help="also regenerate local scores and effects with SciPy and FFmpeg")
    opt.add_argument("--check",action="store_true",help="check the existing scenes without rewriting any file")
    opt.add_argument("--cache",type=Path,help="directory for intermediate mesh streams (default WIND_FORGE or 制作源/forge/.cache)")
    opt.add_argument("--export",action="store_true",help="also run the Windows preset after validating the project")
    args=opt.parse_args()
    if set(args.areas)-set(DISTRICTS):opt.error("Unknown survey. Choose from "+", ".join(DISTRICTS))
    areas=list(dict.fromkeys(args.areas or DISTRICTS))
    stages=[*(['arena'] if 'passage' in areas or 'town' in areas else []),*("fight_"+k for k in FIELDS if k in areas)]
    if args.check:
        if args.art or args.music or args.export:opt.error("--check is read-only")
        verify(areas,stages)
        return
    gd=require(args.godot)
    version=subprocess.check_output([gd,"--version"],cwd=ROOT,encoding="utf-8",errors="replace").strip()
    if not version.startswith("4.7"):raise SystemExit("Godot 4.7 required for this build, found "+version)
    for module in (["numpy","scipy"] if args.music else ["numpy"]):
        if not importlib.util.find_spec(module):raise SystemExit("Missing Python dependency: "+module)
    if args.music:require("ffmpeg")
    cache=(args.cache or Path(os.environ.get("WIND_FORGE",HERE/".cache"))).resolve()
    cache.mkdir(parents=True,exist_ok=True)
    env=dict(os.environ,PYTHONUTF8="1",PYTHONDONTWRITEBYTECODE="1",WIND_FORGE=str(cache))
    engine=[gd,"--headless","--path",str(ROOT)]
    def script(stem,*words,expect=()):
        run([*engine,"--script","res://制作源/forge/"+stem+".gd",*words],env,expect)
    def launch(stem,*words):
        run([sys.executable,str(HERE/(stem+".py")),*words],env)
    if args.art:
        for stem in PAINT:script(stem)
    if args.music:
        launch("score");launch("province_score");launch("chime_score")
    run([*engine,"--import"],env)
    for key in areas:launch(key)
    if "arena" in stages:launch("arena")
    fields=[k for k in FIELDS if k in areas]
    if fields:launch("fronts",*fields)
    for keys in (areas,stages):
        if keys:script("assemble","--",*keys,expect=keys)
    launch("atlas",*areas)
    run([*engine,"--import"],env)
    verify(areas,stages)
    if args.export:run([*engine,"--export-release","Windows"],env)

if __name__=="__main__":
    main()
