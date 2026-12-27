from valley import *
from navigation import navigation
import time
def go():
 t0=time.monotonic()
 surface()
 wilds()
 try:
  from detailing import furnish
 except ImportError: furnish=None
 if furnish:furnish()
 plan=navigation('--rooms' in sys.argv)
 if '--nav' not in sys.argv:
  for name,tree in [('街道',land),('林线',woods),('街具',district)]:
   if name=='林线' and '--keep-pines' in sys.argv:continue
   if not tree.geo and not tree.kids:continue
   print(name,export(tree,OUT/(name+'.glb')),flush=True)
 models=read(OUT/'房型.json')
 # House instances remain individually movable in the Godot editor.
 a=['[gd_scene format=3]','']
 for m in models:
  a.append('[ext_resource type="PackedScene" path="res://地图/雪钟镇/永冬山城/房屋/'+m['folder']+'.scn" id="'+str(m['kind'])+'"]')
 a+=['','[node name="Houses" type="Node3D"]','']
 for lot in plan['lots']:
  a+=['[node name="'+lot['id']+'" parent="." instance=ExtResource("'+str(lot['building'])+'")]',
      'position = Vector3(%.5f, %.5f, %.5f)'%(lot['x'],lot['y'],lot['z']),
      'metadata/title = "'+lot['title']+'"','metadata/kit = '+str(lot['building']),'']
 (BASE/'街区'/'街坊.tscn').write_text('\n'.join(a),'utf8')
 print('AUTHORED',len(lots),'houses',round(time.monotonic()-t0,1),'seconds')
if __name__=='__main__':go()
