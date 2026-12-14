extends RefCounted
## Level plans share a local survey grid. A point on a stair is lifted
## in the 3D set by terrain_height(). Movement and pathfinding share the same mask.
const FILES=["hq","bazaar","train","ruin","yard","well","plant","ice","coach","diner"]
const NAMES=["第七治安局","霓虹夜市","旧环线 07 站","潮痕渠桥","沉降街口","回声井","牵引机房","零度档案库","末班车厢","阿满面馆"]
const DISTRICTS=["中层 · 新九龙区","中层 · 七街东","中层 · 停运线","下层 · 旧水道","下层 · 封锁区","数据深渊 · 节点零","旧环线 · 地下三层","治安局 · 冷存层","旧环线 · 七号车","七街东 · 灯笼巷"]
const EN=["PRECINCT 07","LANTERN ROW","OLD LOOP 07","TIDEWAY","THE SINK","ECHO WELL","DYNAMO","COLD ARCHIVE","CARRIAGE 07","AFTER HOURS"]
const RECOMMEND=[0,0,1,2,4,5,3,8,0,0]
const HOMES=[Vector2(783,708),Vector2(348,639),Vector2(368,752),Vector2(133,589),Vector2(114,540),Vector2(798,814),Vector2(794,827),Vector2(795,887),Vector2(795,635),Vector2(799,655)]
const SCALE=[72.,65.,65.,55.,55.,68.,59.,60.,103.,93.]
const VIEW=[1120.,1130.,1090.,945.,972.,1050.,985.,1030.,1210.,1230.]
const SKIES=[Color("ffcb8b"),Color("72eadf"),Color("ffd78e"),Color("a9ffcb"),Color("d7acff"),Color("e7b8ff"),Color("ffb678"),Color("a6e8ff"),Color("ffc164"),Color("ffae6c")]
const WEATHER=["日暮","小雨","月光","初晴","冷雨","星尘","蒸汽","霜降","停靠","营业中"]
const CARDS=[
	"夕阳打在沙盘上。下一班巡逻还有十分钟。",
	"店主们给错过末班车的人留着灯。",
	"站钟停在 18:42，车门仍然敞着。",
	"高架水道贯穿旧城。两座小桥通向不同的旧日生活。",
	"弃置的伴随终端在雨里发出微弱的脉冲。",
	"这里的钟没有指针，却能听见它们走动。",
	"旧线的供电中枢。先查看入口处的值班记录。",
	"第七治安局的旧档案封存在这里。结案后，北侧电梯会恢复运行。",
	"车窗上还留着水汽。调查七号车的座椅，听一段到站前的录音。",
	"热汤、夜班电台和一张四人桌。更换领队，听听不同的桌边闲话。"]
const EDGES=[[0,1],[1,2],[2,3],[3,4],[4,5],[2,6],[0,7],[2,8],[1,9]]
const PORTS={
	"lift":[1,Vector2(275,621),1],"to_hq":[0,Vector2(1319,523),0],
	"metro":[2,Vector2(343,751),2],"to_bazaar":[1,Vector2(958,518),0],
	"tunnel":[3,Vector2(132,583),4],"to_train":[2,Vector2(1139,742),0],
	"east":[4,Vector2(100,545),6],"to_canal":[3,Vector2(1435,592),0],
	"rift":[5,Vector2(799,810),8],"to_yard":[4,Vector2(1418,236),0],
	"service":[6,Vector2(790,824),2],"to_track":[2,Vector2(499,413),0],
	"vault":[7,Vector2(792,886),11],"to_lobby":[0,Vector2(542,439),0],
	"train_door":[8,Vector2(794,635),4],"to_platform":[2,Vector2(1139,416),0],
	"eat_in":[9,Vector2(799,655),1],"to_row":[1,Vector2(1355,553),0]
}
const MAIN_DEST=[
	[0,"leo"],[1,"master"],[2,"mimic"],[2,"train_door"],[3,"repair"],[3,"post_a"],[4,"lens"],[4,"relay"],[5,"gate_w"],[5,"wyrm"],[0,"leo"],[0,"leo"]]
const MAIN_TITLE=["晨昏交班","末班车停运","失响站台","第七名乘客","顺流而下","重启旧线","逆流街口","沿着铃声","双星校准","深渊回声","最后一份报告","巡逻继续"]
const MAIN_HINT=[
	"去沙盘前找雷欧科长，接取今晚的出勤任务。",
	"从东侧电梯前往夜市，向车站台阶旁的站长询问情况。",
	"进入旧环线，主动接触站台东侧的拟态售货机。",
	"调查站台右侧敞开的车门，确认第七名乘客的状态。",
	"从站台东南的隧道下行，到潮痕渠桥找抢修员。",
	"重接渠桥的两座信号桩。沿北侧台阶和东侧弯道上行。",
	"沿渠桥东侧进入沉降街口，接触守在候车亭前的窥镜蛛。",
	"调查沉降街口东北侧的信号中继器，追索铃声。",
	"穿过裂隙，依次校准回声井西、东两座星盘。",
	"接触北面阶梯前的代码巨龙，让绘茉接回孩子的终端。",
	"返回第七治安局向雷欧复命。可在地图页直接转乘。",
	"七名乘客已经回家。可以继续巡逻、寻宝或补完委托。"]
const CHESTS={
	"box0":[55,15,0,{"soda":1}],"box1":[74,15,1,{"kit":1}],"box2":[40,20,1,{"r1":1}],
	"box3":[88,20,1,{"meal":1}],"box4":[65,25,1,{"c2":1}],"box5":[175,35,2,{"r3":1}],
	"box6":[68,20,1,{"gel":1}],"box7":[130,25,1,{"c3":1}],"box8":[120,25,2,{"a2":1}],
	"box9":[150,35,2,{"soda":2,"kit":2}],"box10":[130,32,1,{"c4":1}],"box11":[65,20,1,{"meal":2}],
	"box12":[160,55,2,{"gel":2,"soda":3}],"box13":[180,65,2,{"a4":1}]}
# [id, short label, x, y, NPC index or prop key, role]. No hidden encounter tiles.
const OBJECTS=[
	[["leo","雷欧科长",818,542,0,"talk"],["supply","军需官 · 桐",291,513,1,"shop"],["clinic","值班医师",1116,698,2,"rest"],
	["notice","交班公告",471,400,"p2","read"],["lift","电梯 · 霓虹夜市",1460,474,"","exit"],["box0","支援箱",509,832,"p0","chest"],
	["log0","终端 · 本班记录",1062,388,"p2","read"],["officer","外勤警员",1278,588,3,"talk"],["vault","冷存电梯 · 档案库",568,381,"","exit"],["unit07","伴随终端 07",781,857,15,"talk"]],
	[["to_hq","升降梯 · 治安局",97,595,"","exit"],["tech","青禾 · 修配铺",333,552,5,"shop"],["master","程站长",887,495,6,"talk"],
	["metro","站门 · 旧环线",990,145,"","exit"],["cook","阿满 · 面馆",1441,567,4,"talk"],["noodle","外带点单",1552,581,"p3","shop"],
	["raincoat","等车的客人",1148,672,7,"talk"],["cat","黑猫 · 芝麻",543,688,11,"talk"],["box1","支援箱",1262,503,"p0","chest"],
	["ad","街区广播",639,492,"p2","read"],["outlook","俯瞰下层",828,757,"","read"],["postman","迷路的投递机",1377,712,10,"talk"],
	["traveller","赶车的上班族",683,603,16,"talk"],["umbrella","撑伞的女孩",1127,724,20,"talk"],
	["eat_in","进店 · 阿满面馆",1357,488,"","exit"]],
	[["to_bazaar","上行 · 霓虹夜市",255,739,"","exit"],["service","检修车厢 · 机房",467,353,"","exit"],
	["train_door","右侧车门 · 末班车厢",1141,355,"","exit"],["tunnel","隧道 · 潮痕渠桥",1221,763,"","exit"],
	["porter","巡线员冯叔",364,662,8,"talk"],["ticket","候车椅下的票根",618,671,"","item"],["box2","失物箱",159,464,"p0","chest"],
	["box3","紧急补给",1474,561,"p0","chest"],["log2","列车时刻簿",866,398,"p3","read"]],
	[["to_train","西行 · 旧环线",44,584,"","exit"],["repair","抢修员 · 苇",217,577,12,"talk"],["east","东行 · 沉降街口",1543,588,"","exit"],
	["post_a","北岸信号桩",807,279,"p3","relay"],["post_b","水闸信号桩",1429,220,"p3","relay"],
	["hermit","拾荒人 · 折枝",197,257,9,"talk"],["box4","遗落的箱子",379,760,"p0","chest"],["box5","防水箱",1114,153,"p0","chest"],
	["tram","废弃电车",1008,482,"","read"],["box11","藏在树下的箱子",711,279,"p0","chest"],["log3","水道测流仪",512,461,"p2","read"]],
	[["to_canal","西行 · 潮痕渠桥",43,541,"","exit"],["van","救援车 · 补给",378,902,3,"shop"],
	["camp","简易医疗点",233,913,"p11","rest"],["relay","检视信号中继器",1467,336,"p3","relay"],
	["rift","裂隙 · 回声井",1435,145,"","exit"],["box6","救援物资",300,309,"p0","chest"],["box7","观测箱",1501,897,"p0","chest"],
	["sleep","沉溺的住民",1016,477,13,"talk"],["tag","遗落的投递机",808,853,10,"item"],["log4","稽查记录",615,260,"p2","read"]],
	[["to_yard","远离星门",795,924,"","exit"],["gate_w","西侧星盘",214,410,"p3","relay"],["gate_e","东侧星盘",1384,411,"p3","relay"],
	["box8","时间胶囊",145,461,"p0","chest"],["box9","时间胶囊",1489,446,"p0","chest"],["log5","越界记录",802,614,"p2","read"]],
	[["to_track","返回站台",789,931,"","exit"],["fuse_l","西侧断路器",251,238,"","relay"],["fuse_m","北侧断路器",790,160,"","relay"],
	["fuse_r","东侧断路器",1348,240,"","relay"],["box10","检修箱",1437,810,"p0","chest"],["log6","值班记录",646,822,"p2","read"]],
	[["to_lobby","升降梯 · 治安局",794,951,"","exit"],["spool_l","西库 · 送达回执",188,344,"p3","relay"],
	["spool_r","东库 · 原始音轨",1394,343,"p3","relay"],["last_bell","再听一次铃声",793,278,"","read"],
	["box12","冷藏补给",218,882,"p0","chest"],["box13","白昼箱",1414,883,"p0","chest"],["log7","保管员留言",648,889,"p2","read"]],
	[["to_platform","下车 · 返回站台",792,771,"","exit"],["yellow","长椅旁的黄伞",213,433,"","item"],
	["newspaper","昨天的晚报",360,431,"","read"],["seat7","第七个座位",830,443,"","read"],
	["crane","折起的纸鹤",1252,430,"","read"],["cab_audio","车载留声机",1493,435,"","relay"],["latch","乘务员室",87,433,"","read"]],
	[["to_row","出门 · 霓虹夜市",794,756,"","exit"],["supper","夜班套餐",1100,404,"","rest"],
	["jukebox","夜班电台 · 换台",531,410,"","read"],["table","窗边四人桌",491,621,"","talk"],
	["umbrellas","门边的借伞架",1103,776,"","item"],["counter","柜台 · 外带点单",1377,410,"","shop"],
	["window","看看窗外",275,402,"","read"],["round_table","拼桌的常客",1089,584,19,"talk"]]]
const COMMUTES={"unit07":[610.,978.,41.],"traveller":[482.,1278.,42.],"umbrella":[699.,1350.,34.]}
# Moving enemies follow a short, visible path. No step counter or random encounter roll.
# id,title,stage,party,hp factor,damage factor,x,y,patrol delta X/Y,boss,credits,xp,jp,physical contact radius
const PACKS=[
	[],[],
	[["mimic","失响站台",0,["vendor","jelly","jelly"],1.07,1.05,1280,515,0,0,true,200,82,2,42],
	["sparks","站台漏电",0,["jelly","jelly"],1.1,.92,815,749,110,0,false,70,40,1,25],
	["lost","游离信号",0,["jelly","mantis"],.92,.90,986,437,64,0,false,75,43,1,27]],
	[["cross","桥上的双镰",1,["mantis","mantis"],1.08,1.,455,471,85,0,false,92,52,1,25],
	["mist","灯下浮游",1,["jelly","jelly","mantis"],1.23,1.04,876,585,106,0,false,105,52,1,28],
	["scout","旧车守卫",1,["tortoise","mantis"],1.14,1.12,1371,479,0,42,false,117,56,1,30]],
	[["lens","逆流街口",1,["spider","mantis","mantis"],1.44,1.23,1000,543,0,0,true,310,132,3,41],
	["loop","弃置的镜头",1,["mantis","jelly","mantis"],1.38,1.16,450,524,85,0,false,122,66,1,28],
	["sentinel","断翼哨兵",1,["gargoyle","gargoyle","mantis"],1.65,1.37,864,257,62,0,true,200,95,2,31],
	["drain","雨下觅食",1,["wolf","wolf","jelly"],1.27,1.15,645,847,72,0,false,137,64,1,33],
	["eastwing","裂隙巡游",1,["wolf","mantis","jelly"],1.58,1.26,1207,436,0,47,false,150,72,2,28]],
	[["wyrm","深渊回声",2,["dragon","gargoyle","jelly"],1.66,1.30,797,350,0,0,true,660,230,4,49],
	["star_l","滞留的影子",2,["gargoyle","jelly"],1.64,1.2,535,459,0,63,false,182,85,2,32],
	["star_r","倒行的刻度",2,["mantis","gargoyle","mantis"],1.53,1.27,1050,462,0,71,false,188,88,2,30]],
	[["volt","驻留电弧",0,["jelly","jelly","jelly"],1.53,1.35,187,457,-12,72,false,95,54,1,28],
	["motor","过载散热器",0,["tortoise","mantis"],1.22,1.16,1403,464,10,79,false,115,65,2,36]],
	[["custodian","封存的晚安",2,["bear","tortoise","wolf"],1.56,1.41,793,389,0,0,true,840,320,5,48],
	["sled","无主的脚印",2,["wolf","wolf","gargoyle"],1.6,1.35,475,759,95,0,false,219,109,2,28],
	["hoarfrost","结霜的管线",2,["tortoise","jelly","jelly"],1.58,1.27,1180,762,100,0,false,215,104,2,30]],[],[]]
const DRESS=[
	[[7,211,625,54],[6,1162,861,125],[8,561,905,62],[11,1233,700,94]],
	[[6,645,748,125],[8,443,741,65],[5,707,754,135],[5,1242,744,122],[7,213,519,58],[6,1532,756,145]],
	[[4,357,408,79],[5,1140,828,116],[7,428,824,57],[4,963,808,82],[10,1444,550,88]],
	[[5,306,629,85],[7,672,631,42],[8,880,274,39],[6,1144,623,91],[5,1314,628,75]],
	[[7,293,927,47],[9,401,448,59],[7,743,455,36],[9,1139,594,65],[9,1501,518,72],[5,555,887,79]],
	[[9,667,766,82],[9,937,771,83],[9,420,466,71],[9,1169,495,84],[9,958,624,41],[9,634,599,42]],
	[[7,123,829,48],[7,154,302,41],[5,463,864,88],[7,1068,865,51],[7,1466,318,57]],
	[[7,397,903,43],[7,1269,931,52],[7,1461,495,44],[7,93,491,36]],[],[]]
const LAMPS=[
	[[792,337,176,"41f1ff"],[1464,318,95,"39ffd9"],[186,327,109,"ffab48"],[1122,86,168,"ffb461"]],
	[[984,254,186,"36faff"],[1458,385,184,"ff7b31"],[204,350,125,"35ffde"],[650,386,104,"ff4dcd"]],
	[[478,282,124,"ff973d"],[1163,283,120,"ff9b45"],[619,446,86,"ffad38"],[1030,95,222,"89eaff"]],
	[[448,398,174,"ffd689"],[497,668,155,"18ffdf"],[1325,120,84,"ffa757"]],
	[[1376,120,230,"bf44ff"],[815,392,102,"ff8a28"],[109,764,112,"ff9c32"],[395,502,116,"3defff"]],
	[[810,183,264,"c756ff"],[802,168,133,"fff8bc"],[190,340,91,"ff9326"],[1450,315,96,"ffbb5c"]],
	[[780,540,250,"37caff"],[430,612,191,"ff6f11"],[1086,681,192,"ff7b16"],[788,113,98,"ffb72d"]],
	[[791,84,230,"ee1f69"],[450,469,120,"26bcff"],[1154,455,127,"52eaff"],[194,263,130,"ff9344"],[1397,268,112,"ff9848"]],
	[[166,209,113,"ff9437"],[703,201,123,"ffab4e"],[1231,243,142,"388ddc"],[1501,297,92,"ff7b28"]],
	[[312,214,141,"cb57ff"],[710,319,102,"ffac46"],[1212,175,162,"ff8945"],[291,576,86,"ffc74d"],[1310,555,87,"ffa94c"]]]


# Ground polygons, followed by additional lane centerlines and excluded solids.
const FLOORS=[
	[[112,537,298,477,376,383,520,361,1120,354,1270,395,1468,457,1509,503,1373,632,1134,673,1137,941,426,941,431,654,301,611,114,605]],
	[[74,559,319,528,494,464,1353,462,1609,553,1594,680,1394,746,303,747,113,665],[806,474,862,302,1100,302,1151,474],[708,306,711,205,884,187,893,128,1098,128,1103,186,1240,202,1243,306]],
	[[105,397,1377,390,1465,541,1481,576,1262,606,1194,702,1191,844,334,846,284,726,234,681,95,527]],
	[[21,555,311,542,363,574,325,629,23,627],[623,554,1527,548,1539,628,622,631],[647,263,811,241,920,269,818,339,748,304],[931,454,1026,443,1082,465,1015,545,974,550]],
	[[27,490,260,465,521,500,1185,485,1543,478,1554,575,1323,604,1144,577,501,583,279,595,32,577],[128,888,318,899,438,888,482,940,212,961],[1257,885,1536,868,1540,948,1257,951]],
	[[411,407,558,343,681,330,921,330,1046,344,1170,410,1185,486,1116,570,1022,630,926,658,688,662,548,610,435,544,401,466],[696,564,899,564,911,954,677,954],[712,213,876,213,924,356,672,365],[101,417,231,363,323,416,254,462,131,477],[1297,414,1397,361,1505,404,1504,447,1375,467]],
	[[226,784,1346,782,1363,850,222,853],[720,790,859,792,846,949,738,949],[205,233,1389,227,1365,268,243,273]],
	[[467,866,1091,867,1174,943,965,943,941,978,667,978,621,947,441,943],[740,846,743,292,842,292,852,888],
	[103,559,245,553,326,608,501,611,580,556,998,557,1053,607,1272,610,1343,557,1475,555,1444,605,1350,605,1273,654,1052,654,984,607,588,607,540,652,318,652,234,606,112,606]],
	[[51,410,1536,410,1536,676,879,676,867,804,723,804,710,676,51,676]],
	[[254,396,1393,396,1398,480,1511,516,1472,780,1041,789,974,775,593,775,537,789,91,789,85,516,246,478]]]
const LANES=[
	[[32,476,402,580,377],[32,430,550,269,547,227,508],[34,1259,517,1455,472],[36,1079,593,1108,712]],
	[[37,96,594,410,605],[24,1183,490,1355,495],[26,510,718,1340,739],[34,351,542,486,499]],
	[[26,467,350,467,401],[28,1140,350,1140,408],[37,254,740,403,737],[39,1118,751,1221,764],[19,134,449,167,457]],
	[[39,283,584,306,514,311,467,604,467,700,567],[26,319,611,327,690,311,764,565,764,671,648,702,594],
	[27,292,496,261,406,214,355,199,278,186,251],[28,703,558,766,507,787,425,802,300],[22,752,476,761,420],
	[32,1376,584,1375,457,1459,392,1508,286,1436,224,1385,233,1252,169,1102,141],[30,990,582,1008,479],[30,114,585,327,585],[24,44,583,116,586]],
	[[33,154,516,215,443,248,326,333,307,403,260,735,246,1064,285,1207,365,1208,444,1198,515],
	[34,340,547,331,654,439,754,584,858,849,857,1145,832,1274,771,1227,635,1212,555],
	[24,589,819,493,889,471,937,333,929,200,914],[27,1248,738,1299,806,1302,913,1501,907],
	[24,1324,531,1379,414,1485,350,1363,282,1458,232,1376,182,1439,143],[28,999,510,1018,462]],
	[[26,218,418,470,419],[27,1080,417,1429,413],[34,799,355,798,250]],
	[[43,324,808,274,683,172,535,186,420,236,282,297,250],[42,1257,810,1305,680,1421,548,1395,364,1365,279,1269,248],
	[35,789,245,790,157],[33,1320,798,1451,820],[29,318,810,139,815],[27,787,831,795,717]],
	[[36,792,946,792,267],[25,788,580,584,580,515,629,322,629,249,583,130,583],[25,787,580,997,580,1053,627,1271,630,1342,578,1445,578],
	[32,798,757,356,757,253,737,173,685,137,620,132,536,174,448,255,404,355,377,508,376,599,406,636,439],
	[32,789,758,1240,763,1355,728,1420,667,1457,576,1423,460,1349,410,1241,382,1090,379,992,410,965,434],
	[30,130,528,119,442,169,376,184,335],[30,1458,559,1479,445,1415,388,1394,339],
	[24,209,700,202,832,217,874],[24,1396,699,1410,839,1418,871],[25,550,901,232,901],[25,1051,909,1418,901],
	[32,691,889,883,886],[23,145,513,138,455],[23,1460,488,1449,445],[32,1414,627,1443,582,1437,542],[33,178,634,138,601,127,537]],[],[]]
const SOLIDS=[
	[[592,329,399,167],[606,477,371,39],[267,642,173,155],[1140,650,327,152]],
	[[645,444,117,14],[1168,423,63,37]],
	[[363,491,492,136],[421,607,391,45]],
	[],[],[],[],[],[],[[109,503,341,273],[1141,498,322,268],[506,712,78,108],[989,705,55,96]]]
# Short matching silhouettes for real occlusion in front of the far walkway.
const CUTS=[
	[[516,[608,408,628,379,684,348,693,321,723,310,736,282,762,280,792,234,814,273,841,283,858,320,905,337,963,381,988,425,982,485,951,503,813,512,680,501,633,482,615,455]]],
	[],
	[[655,[367,578,392,528,413,526,420,489,463,487,477,459,519,433,547,452,586,495,601,475,599,445,582,419,607,398,618,370,652,425,629,444,642,492,710,464,757,487,795,480,803,510,835,518,851,605,809,621,728,638,714,653,521,657,455,647,382,614]]],
	[[458,[967,430,954,392,975,347,1111,307,1139,285,1191,285,1174,261,1160,226,1211,260,1268,225,1321,215,1281,287,1249,312,1269,367,1323,414,1263,447,1105,461,1036,442]]],
	[[473,[803,452,813,347,842,310,1068,302,1108,320,1117,348,1103,403,1148,442,1091,462,851,472]],[808,[548,741,606,704,697,718,862,691,1059,555,1114,623,1090,704,1169,739,1156,785,962,808,635,800]]],
	[],
	[[690,[521,564,555,453,571,348,637,304,748,268,761,230,819,228,839,265,978,311,1016,400,1027,536,1060,602,962,679,887,696,709,697,608,665,541,610]]],
	[[561,[249,542,281,493,302,489,307,445,348,436,356,407,399,401,408,353,448,337,488,358,485,439,522,447,552,475,554,541,514,563,327,579]],
	[561,[1032,550,1038,465,1089,433,1107,363,1149,338,1193,364,1197,398,1241,408,1250,446,1281,451,1301,522,1336,539,1269,572,1105,580]]],
	[[891,[0,708,684,702,705,718,705,889,0,893]],[891,[888,720,922,696,1585,698,1585,890,888,892]]],
	[[767,[117,567,202,546,209,513,267,514,276,553,328,557,325,507,403,503,408,554,448,555,432,726,409,765,175,767,153,715]],
	[765,[1146,617,1169,549,1168,505,1237,501,1234,530,1312,492,1379,508,1417,517,1430,562,1460,646,1443,758,1191,749]],
	[906,[582,744,992,744,987,889,928,884,884,902,831,888,759,900,695,889,599,905]]]]
var area=0
var bounds=Vector2(1586,992)
var floors=[]
var lanes=[]
var obstacles=[]
var objects=[]
var mobs=[]
var nav:AStarGrid2D
var next_id={}
const GRID=10
func _poly(row):
	var arr=PackedVector2Array()
	for i in range(0,row.size(),2):arr.append(Vector2(row[i],row[i+1]))
	return arr
func setup(which):
	area=which
	bounds=Vector2(1672,941) if area==1 else (Vector2(1585,992) if area==8 else Vector2(1586,992))
	floors.clear();lanes.clear();obstacles.clear();objects.clear();mobs.clear();next_id.clear()
	for f in FLOORS[area]:floors.append(_poly(f))
	for row in LANES[area]:
		for i in range(1,row.size()-2,2):
			var a=Vector2(row[i],row[i+1])
			var b=Vector2(row[i+2],row[i+3])
			lanes.append([a,b,float(row[0]*row[0]),Rect2(a,Vector2.ZERO).expand(b).grow(row[0]+.1)])
	for row in SOLIDS[area]:obstacles.append(Rect2(row[0],row[1],row[2],row[3]))
	for row in DRESS[area]:
		if row[0] in [6,7,8,11]:
			obstacles.append(Rect2(row[1]-row[3]*.24,row[2]-row[3]*.105,row[3]*.48,row[3]*.21))
	for row in OBJECTS[area]:
		var o={"id":row[0],"label":row[1],"pos":Vector2(row[2],row[3]),"art":row[4],"role":row[5]}
		if COMMUTES.has(o.id):
			o.direction=1 if o.id=="umbrella" else -1
			o.distance=0.;o.driving=false;o.pause=0.
		objects.append(o)
		next_id[o.id]=o
	for row in PACKS[area]:
		var v=Vector2(row[6],row[7])
		var e={"id":row[0],"title":row[1],"stage":row[2],"wave":row[3].duplicate(),"life":row[4],"power":row[5],"pos":v,"start":v,"motion":Vector2(row[8],row[9]),"boss":row[10],"reward":[row[11],row[12],row[13]],"radius":row[14],"phase":float(mobs.size())*2.78,"warn":0.,"role":"foe"}
		mobs.append(e)
		next_id[e.id]=e
	_build_grid()
func walkable(p):
	if p.x<8 or p.x>bounds.x-8 or p.y<10 or p.y>bounds.y-7:return false
	for block in obstacles:
		if block.has_point(p):return false
	for poly in floors:
		if Geometry2D.is_point_in_polygon(p,poly):return true
	for path in lanes:
		if path[3].has_point(p) and Geometry2D.get_closest_point_to_segment(p,path[0],path[1]).distance_squared_to(p)<=path[2]:return true
	return false
func _build_grid():
	nav=AStarGrid2D.new()
	nav.region=Rect2i(0,0,ceili(bounds.x/GRID),ceili(bounds.y/GRID))
	nav.cell_size=Vector2(GRID,GRID)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.update()
	nav.fill_solid_region(nav.region,true)
	for y in nav.region.size.y:
		for x in nav.region.size.x:
			if corridor(Vector2(x,y)*GRID,4.5):nav.set_point_solid(Vector2i(x,y),false)
# A grid sample next to an acute wall can appear walkable while the line to
# its neighbour clips a corner. Keep routing centres clear of all four sides.
func corridor(p,margin):
	if not walkable(p):return false
	for axis in [Vector2(1.,1.),Vector2(1.,-1.),Vector2(-1.,1.),Vector2(-1.,-1.)]:
		if not walkable(p+axis*margin):return false
	return true
func nearest(p,max_range=24):
	var cell=Vector2i((p/GRID).round())
	if nav.region.has_point(cell) and not nav.is_point_solid(cell):return cell
	var best=cell
	var dist=INF
	for i in range(1,max_range+1):
		for x in range(-i,i+1):
			for y in range(-i,i+1):
				if absi(x)!=i and absi(y)!=i:continue
				var id=cell+Vector2i(x,y)
				if not nav.region.has_point(id) or nav.is_point_solid(id):continue
				var test=(Vector2(id)*GRID).distance_squared_to(p)
				if test<dist:best=id;dist=test
		if dist<float(i*i*GRID*GRID):break
	return best
func path_between(a,b,smooth=false):
	var start=nearest(a)
	var end=nearest(b)
	if not nav.region.has_point(start) or not nav.region.has_point(end):return PackedVector2Array()
	if nav.is_point_solid(start) or nav.is_point_solid(end):return PackedVector2Array()
	var pts=nav.get_point_path(start,end)
	if not pts.is_empty() and pts[0].distance_to(a)<3.:pts.remove_at(0)
	if not smooth or pts.size()<3:return pts
	# Remove the grid staircase without steering through railings or island edges.
	# Re-sample at roughly the same cadence for guide dots and foot contacts.
	var clean=PackedVector2Array()
	var prev=a
	var at=0
	while at<pts.size():
		var limit=mini(at+16,pts.size()-1)
		while limit>at and not straight(prev,pts[limit],true):limit-=1
		var dst=pts[limit]
		var length=prev.distance_to(dst)
		var segments=maxi(1,ceili(length/11.))
		for j in range(1,segments+1):clean.append(prev.lerp(dst,float(j)/segments))
		at=limit+1
		prev=dst
	return clean
func straight(a,b,clearance=false):
	var total=ceili(a.distance_to(b)/(3.25 if clearance else 1.6))
	for i in range(1,total):
		var point=a.lerp(b,float(i)/total)
		if clearance:
			if not corridor(point,1.9):return false
		elif not walkable(point):return false
	return true
func terrain_height(p):
	var x=p.x;var y=p.y
	match area:
		1:return 102.*clampf((465.-y)/165.,0.,1.)*smoothstep(630.,702.,x)*(1.-smoothstep(1256.,1314.,x))
		3:
			var west=73.*(1.-smoothstep(268.,416.,y))*(1.-smoothstep(296.,389.,x))
			var east=80.*(1.-smoothstep(250.,435.,y))*smoothstep(981.,1092.,x)
			var north=70.*(1.-smoothstep(339.,450.,y))*smoothstep(564.,649.,x)*(1.-smoothstep(918.,969.,x))
			return west+north+east
		4:
			var north_east=83.*(1.-smoothstep(165.,464.,y))*smoothstep(1238.,1328.,x)
			var north_west=48.*(1.-smoothstep(315.,440.,y))*(1.-smoothstep(331.,460.,x))
			return north_east+north_west-42.*smoothstep(760.,890.,y)*smoothstep(1180.,1290.,x)
		5:return 64.*(1.-smoothstep(226.,327.,y))
		6:return 42.*(1.-smoothstep(157.,223.,y))
		7:return 54.*(1.-smoothstep(276.,362.,y))*(1.-smoothstep(69.,161.,absf(x-793.)))-8.*smoothstep(820.,870.,y)
	return 0.
static func locate(which,id):
	for row in OBJECTS[which]:
		if row[0]==id:return Vector2(row[2],row[3])
	for row in PACKS[which]:
		if row[0]==id:return Vector2(row[6],row[7])
	return HOMES[which]
static func route(start,goal):
	if start==goal:return []
	var queue=[[start,[]]]
	var seen=[start]
	while queue.size():
		var u=queue.pop_front()
		for k in EDGES:
			if not u[0] in k:continue
			var n=k[0] if k[1]==u[0] else k[1]
			if n in seen:continue
			seen.append(n)
			var way=u[1].duplicate()
			way.append(n)
			if n==goal:return way
			queue.append([n,way])
	return []
func destination(id):
	for o in objects:
		if PORTS.has(o.id) and PORTS[o.id][0]==id:return o.id
	return ""
