extends RefCounted
# Timing in milliseconds, relative to the start of each clip.
const CLIPS={
	"bristle": {
		"rush": {"prefix":"res://人物/敌人/战斗序列帧/bristle/rush/rush_","dur":[100,95,160,92,86,75,85,85,170],"hit":[447]},
		"toss": {"prefix":"res://人物/敌人/战斗序列帧/bristle/toss/toss_","dur":[85,180,80,140,55,110,115,165],"hit":[540]},
		"hurt": {"prefix":"res://人物/敌人/战斗序列帧/bristle/hurt/hurt_","dur":[95,62,65,58,160],"hit":[95]},
		"broken": {"prefix":"res://人物/敌人/战斗序列帧/bristle/broken/broken_","dur":[1350],"hit":[]}
	},
	"pine": {
		"fang": {"prefix":"res://人物/敌人/战斗序列帧/pine/fang/fang_","dur":[110,110,155,115,85,90,120,170],"hit":[490]},
		"rend": {"prefix":"res://人物/敌人/战斗序列帧/pine/rend/rend_","dur":[90,165,90,80,145,75,98,115,165],"hit":[345,645]},
		"howl": {"prefix":"res://人物/敌人/战斗序列帧/pine/howl/howl_","dur":[100,120,100,165,330,115,80,165],"hit":[485]},
		"hurt": {"prefix":"res://人物/敌人/战斗序列帧/pine/hurt/hurt_","dur":[95,62,65,58,160],"hit":[95]},
		"broken": {"prefix":"res://人物/敌人/战斗序列帧/pine/broken/broken_","dur":[1350],"hit":[]}
	},
	"ridge": {
		"gore": {"prefix":"res://人物/敌人/战斗序列帧/ridge/gore/gore_","dur":[105,150,200,85,100,140,85,90,190],"hit":[540]},
		"grind": {"prefix":"res://人物/敌人/战斗序列帧/ridge/grind/grind_","dur":[135,125,170,75,155,85,220,105,130],"hit":[]},
		"trample": {"prefix":"res://人物/敌人/战斗序列帧/ridge/trample/trample_","dur":[100,130,140,90,135,225,85,110,135,200],"hit":[820]},
		"hurt": {"prefix":"res://人物/敌人/战斗序列帧/ridge/hurt/hurt_","dur":[95,62,65,58,160],"hit":[95]},
		"broken": {"prefix":"res://人物/敌人/战斗序列帧/ridge/broken/broken_","dur":[1350],"hit":[]}
	},
	"maple": {
		"pounce": {
			"prefix": "res://人物/敌人/战斗序列帧/maple/pounce/pounce_",
			"dur": [105,145,58,65,85,66,85,170],
			"hit": [373]
		},
		"sweep": {
			"prefix": "res://人物/敌人/战斗序列帧/maple/sweep/sweep_",
			"dur": [105,85,155,55,105,88,65,96,170],
			"hit": [400]
		},
		"hurt": {
			"prefix": "res://人物/敌人/战斗序列帧/maple/hurt/hurt_",
			"dur": [95,42,58,53,67,185],
			"hit": [95]
		},
		"broken": {
			"prefix": "res://人物/敌人/战斗序列帧/maple/broken/broken_",
			"dur": [1350],
			"hit": []
		}
	},
	"reed": {
		"plume": {
			"prefix": "res://人物/敌人/战斗序列帧/reed/plume/plume_",
			"dur": [110,85,96,150,60,65,70,104,58,78,85,90,150],
			"hit": [636]
		},
		"bump": {
			"prefix": "res://人物/敌人/战斗序列帧/reed/bump/bump_",
			"dur": [95,80,128,65,80,88,90,75,80,145],
			"hit": [448]
		},
		"hurt": {
			"prefix": "res://人物/敌人/战斗序列帧/reed/hurt/hurt_",
			"dur": [95,42,58,53,67,185],
			"hit": [95]
		},
		"broken": {
			"prefix": "res://人物/敌人/战斗序列帧/reed/broken/broken_",
			"dur": [1350],
			"hit": []
		}
	},
	"frog": {
		"drip": {
			"prefix": "res://人物/敌人/战斗序列帧/frog/drip/drip_",
			"dur": [75,50,65,55,100,220,115,92,180],
			"hit": [565]
		},
		"wave": {
			"prefix": "res://人物/敌人/战斗序列帧/frog/wave/wave_",
			"dur": [105,85,100,65,60,65,65,96,290,135,93,75,68,190],
			"hit": [931]
		},
		"hurt": {
			"prefix": "res://人物/敌人/战斗序列帧/frog/hurt/hurt_",
			"dur": [95,42,58,53,67,185],
			"hit": [95]
		},
		"broken": {
			"prefix": "res://人物/敌人/战斗序列帧/frog/broken/broken_",
			"dur": [1350],
			"hit": []
		}
	},
	"crab": {
		"pinch": {
			"prefix": "res://人物/敌人/战斗序列帧/crab/pinch/pinch_",
			"dur": [95,94,80,155,65,47,105,58,80,95,160],
			"hit": [536]
		},
		"scissor": {
			"prefix": "res://人物/敌人/战斗序列帧/crab/scissor/scissor_",
			"dur": [90,80,85,140,54,42,85,65,130,115,90,180],
			"hit": [491,771]
		},
		"hurt": {
			"prefix": "res://人物/敌人/战斗序列帧/crab/hurt/hurt_",
			"dur": [95,42,58,53,67,185],
			"hit": [95]
		},
		"broken": {
			"prefix": "res://人物/敌人/战斗序列帧/crab/broken/broken_",
			"dur": [1350],
			"hit": []
		}
	}
}

var pivots={}

func load_kind(textures,kind):
	for state in CLIPS[kind]:
		var clip=CLIPS[kind][state]
		for j in clip.dur.size():
			var path=clip.prefix+"%02d.png"%j
			var image=load(path).get_image()
			if image.is_compressed():image.decompress()
			var rect=image.get_used_rect()
			var key=kind+"_"+state+str(j)
			textures[key]=ImageTexture.create_from_image(image.get_region(rect))
			pivots[key]=Vector2(rect.position.x+(rect.size.x-image.get_width())*.5,image.get_height()-rect.end.y)
			if state=="hurt" and j==0:textures[kind]=textures[key]

func cel(kind,state,time):
	var clip=CLIPS[kind][state]
	var ms=time*1000.
	for j in clip.dur.size():
		ms-=clip.dur[j]
		if ms<0:return kind+"_"+state+str(j)
	return kind

func motion(u,event,home,dest,slow):
	var key=u.kind
	var offset=Vector2.ZERO
	if u.broken or u.hp<=0:
		key+="_broken0"
	elif not event.is_empty():
		if event.actor==u.id and event.has("field_move"):
			key=cel(key,event.field_move,event.time)
			if preload("res://程序/战斗/beast_motion.gd").close_hit(event):
				var hit=event.track[0].at
				var last=event.track[-1].at
				var amount=smoothstep(hit*.28,hit,event.time)*(1.-smoothstep(last+.08,event.duration-.04,event.time))
				var reach={"gore":215.,"rush":135.,"toss":135.,"fang":145.,"rend":145.,"sweep":146.,"pounce":142.}.get(event.field_move,113.)
				offset=(dest-home-Vector2(reach,0.))*amount*(.135 if slow else 1.)
		elif event.last_hit.has(u.id) and event.last_hit[u.id][1].damage>0:
			key=cel(key,"hurt",event.time-event.last_hit[u.id][0]+.095)
	return [key,offset,pivots.get(key,Vector2.ZERO)]
