"""Rebuild the campaign survey from the preserved, localized Snowbell event list."""
import json,math
from pathlib import Path
D=Path(__file__).resolve().parent
G=D.parents[1]
O=G/'地图/雪钟镇/探索场景/场景配置'
N=G/'地图/雪钟镇/永冬山城'
def rd(p):return json.loads(p.read_text('utf8'))
def put(p,t):p.write_text(t,encoding='utf8')
base=rd(O/'snow.json')
town=rd(D/'中间数据/雪钟镇.json')
s={k:base[k] for k in ('key','title','subtitle','climate','texts','loot','npcs','events','foes','water','quays','boatblocks','no_spawn')}
s.update(camera=[25.8,24.5,2.8],min_pitch=12,fixed_framing=True,layout_revision=2,spawn=[6,14.8],chart=[-2,9,186,122.23],bounds=[-56,-52,51,71],toll=[.1,17,-21],transits={'snow_to_mist':dict(to='mist',axis='S',width=5.9,at=[10,3.6,63],landing=[9.5,59],face=3,manual=False)},floors=[],blocks=[],lights=[],smoke=[],leaf=[],mirrors=[],groves=[],paths=[],thresholds=[],houses=[[h['x'],h['z']] for h in town['lots']])
for npc,(x,z,y) in zip(s['npcs'],[(2.8,-13.5,8.1),(29.3,17,3.6),(-35,-12.7,6.4),(-30.5,7.6,3.6),(-18,9.7,3.6),(26,-13,8.1)]):
 npc[2:5]=x,z,y
for e,p in zip(s['events'],[[10,3.6,62.6],[6,8.1,-14.6],[-32.45,6.4,-14.1],[32.5,3.6,16.25],[20.2,3.6,5.85],[-45,6.4,-12.8],[38,8.1,-13.7]]):e[2:5]=p
for key,name,text,x,y,z in [('snow_flowers','春祭纸花','纸花的背面写着名字。最低的那枝，留给还没回镇的人。',1.8,3.6,13.4),('snow_wheel','封冻的水车','轮叶冻在河里，雪盖住了去年的水位刻痕。',-10.6,.66,1.5)]:
 s['events'].append([key,'stone',x,y,z]);s['texts'][key]=[name,[text],'','']
s['marks']=[['snow_to_mist','雾松林道',10,63,3.6,'exit'],['snow_minster','长夜大教堂',6,-25,8.1,'bell'],['snow_glasshouse','玻璃暖棚',-32,-22,6.4,'point'],['snow_sun','小太阳',33,14,3.6,'mill'],['snow_clock','修表街',-35,4,3.6,'point'],['snow_river','冰封水车',-12,0,.66,'point'],['snow_bed','停摆的怀表',18,1,3.6,'inn'],['snow_square','春祭钟庭',6,10,3.6,'point']]
s['offsets']={v[0]:[0,-25] for v in s['marks']}
put(O/'snowbell.json',json.dumps(s,ensure_ascii=False,indent=1))
t=(N/'雪钟镇.tscn').read_text('utf8')
t=t[:t.index('[sub_resource type="Environment"')]+t[t.index('[sub_resource type="Terrain3DMaterial"'):]
t=t[:t.index('[node name="Sun"')]+t[t.index('[node name="Terrain3D"'):]
put(O/'snowbell.tscn',t.replace('/snowbell.gd','/campaign.gd'))
def patch(p,pairs):
 t=p.read_text('utf8')
 for a,b in pairs:
  if b in t:continue
  assert a in t,a
  t=t.replace(a,b,1)
 put(p,t)
W=G/'程序/世界'
patch(G/'程序/系统/资源路径.gd',[('static func scene(key: String) -> String:', 'static func scene(key: String) -> String:\n\tif key=="snow":return "res://地图/雪钟镇/探索场景/场景配置/snowbell"')])
patch(W/'journey.gd',[
 ('var hollow_y=6.45','var hollow_y=6.45\nvar snow_y=3.6\nvar snow_room=-1\nvar snow_floor=0'),
 ('if area=="hollow":\n\t\thollow_y=float','''if area=="snow":
		if int(f.get_value("crossing","snow_layout",0))!=int(surveys.snow.layout_revision):
			foot=Vector2(surveys.snow.spawn[0],surveys.snow.spawn[1])
			snow_y=3.6
			snow_room=-1
			snow_floor=0
		else:
			snow_y=float(f.get_value("crossing","snow_y",3.6))
			snow_room=int(f.get_value("crossing","snow_room",-1))
			snow_floor=clampi(int(f.get_value("crossing","snow_floor",0)),0,1)
	if area=="hollow":
		hollow_y=float'''),
 ('f.set_value("crossing","schema",1)','''f.set_value("crossing","schema",1)
	if area=="snow":
		f.set_value("crossing","snow_layout",surveys.snow.layout_revision)
		f.set_value("crossing","snow_y",snow_y)
		f.set_value("crossing","snow_room",snow_room)
		f.set_value("crossing","snow_floor",snow_floor)'''),
 ('area=zone\n\tsailing=false','area=zone\n\tsnow_room=-1\n\tsnow_floor=0\n\tsnow_y=3.6\n\tsailing=false'),
 ('沿供热铜管寻找教堂前的暖炉','沿钟庭东街寻找供暖炉，或循石阶上山敲钟')])
patch(W/'voyage.gd',[
 ('match Journey.area:\n\t\t"passage":terrain=', 'match Journey.area:\n\t\t"snow":terrain=scenery\n\t\t"passage":terrain='),
 ('func _nearest():','func _nearest():\n\tif Journey.area=="snow":\n\t\tvar choice=scenery.prompt()\n\t\tif not choice.is_empty() or scenery.nav.inside>=0:return choice'),
 ('func speak(id):','func speak(id):\n\tif Journey.area=="snow" and scenery.use(id,self):return'),
 ('func _toll_cathedral():','func _toll_cathedral():\n\tif Journey.area=="snow":scenery.nav.ring()'),
 ('if Journey.area in ["passage","hollow"]:\n\t\tcam.fov=', 'if Journey.area in ["passage","hollow","snow"]:\n\t\tcam.fov='),
 ('if Journey.area in ["passage","hollow"]:scenery.follow','if Journey.area=="snow":scenery.follow(dt,weather)\n\tif Journey.area in ["passage","hollow"]:scenery.follow'),
 ('var position2=terrain.walk(old,velocity*dt,assist)','var position2=scenery.travel(velocity*dt,dt) if Journey.area=="snow" else terrain.walk(old,velocity*dt,assist)'),
 ('if next in ["route_lake"', 'if Journey.area=="snow" or next in ["route_snow","warp_snow"]:Journey.arrival_zoom=zoom\n\tif next in ["route_lake"')])
print('Campaign survey ready')
