# ShiroSync 6.4 · 霜痕

使用 Godot 4.7 标准版打开 `project.godot`，完成导入后按 F5。目标平台为 Windows x86-64，使用 Compatibility 渲染器。工程自带 15 个已烘焙场景以及字体、美术、音乐、音效和导出模板。玩游戏时无需 Blender、Python 或网络。为提高 Windows 上首次打开工程的稳定性，本项目在编辑器中依次导入资源。此项设置只影响导入过程，游戏内仍会后台构建寻路图。

## 6.4 · 换招与探明弱点

雪镇或林道自由探索时，依次按 **F6 → ↑ → Tab → 回车**。选中代码巨龙、打开「研习技试用」，四人就能带着八招新技能上场。演练只借用队伍数据，不会扣除 JP 或物品，也不会把技能和弱点写回存档。战斗中 Tab 切换 1× 和 2×。按回车、手柄 A 或点击「跳过」可以略过登场。

- 轮到自己时，按 **R**、按下手柄左摇杆或点指令上方的武器栏切换。切换不消耗行动、增幅点或 SP。已在确认目标时，先取消选敌。**7** 选择当前页的研习技，**B** 选择同步爆发，**L** 回看探明的弱点和每招结果。
- 探索中按 **K**，在每人最后两项学习研习技。第一项需要 Lv.1 和 2 JP，第二项需要 Lv.3 和 3 JP。学会后对应页自动多一条指令，原有主动技和被动技都能保留。

| 队员 | 第一页与研习技 | 第二页与研习技 |
| --- | --- | --- |
| 律 | 双刀 · 燎原双刃，双刀与火焰二连击 | 大剑 · 霜落断岳，大剑与冰霜二连击 |
| 悠 | 手枪 · 焰尾弹，火焰攻击全体 | 机枪 · 雷光齐射，闪电四连击 |
| 露娜 | 星术 · 星轨叩击，法杖与神秘二连击 | 杖击 · 霜花杖，法杖与冰霜攻击全体两次 |
| 绘茉 | 治疗无人机 · 光谱扫描，神秘攻击并额外揭示一项未知弱点 | 匕首 · 薄冰回刃，匕首与冰霜三连击 |

悠的爆发继续使用浮游炮。绘茉的无人机负责治疗、救援和扫描。露娜的纯法术仅试探元素，法杖实际敲中才试探法杖弱点。

### 每次命中分别结算

六种物理弱点为双刀、大剑、手枪、机枪、法杖、匕首。四种属性为闪电、火焰、冰霜、神秘。未探明的图标显示问号。带属性的物理攻击每一击分别检验两项，单项命中削 1 盾，两项都命中削 2 盾。伤害系数分别为 1.16 和 1.24。失衡后基础伤害系数为 1.75，追击不会延长失衡。部分绝技有保底削盾，详见技能说明。预估和自动战斗只使用已掌握的信息。

同种敌人共享探明记录。巨龙分阶段记录。野外获胜后纳入该篇章的存档，同一场重试会保留已命中的试探，退出演练后还原。破盾后本回合剩余行动和下回合行动均取消，下下回合开始恢复。战斗中按 F1 查看十个标记的含义。

<details>
<summary>代码巨龙三阶段攻略（含弱点）</summary>

| 阶段 | 标准难度恢复护盾 | 弱点 | 可尝试的组合 |
| --- | --- | --- | --- |
| 伏钟 · 开场 | 12 | 双刀、手枪、闪电、火焰 | 燎原双刃两击削 4 盾，弧光连射三击削 6 盾 |
| 折光 · 生命降至 69% | 9 | 双刀、机枪、法杖、火焰、神秘 | 星轨叩击一次检验法杖和神秘 |
| 终刻 · 生命降至 34% | 13 | 大剑、匕首、闪电、冰霜、神秘 | 霜落断岳和薄冰回刃合计最多削 10 盾 |

换相保留剩余盾数与失衡回合。恢复时按所在阶段回盾，高压难度每阶段再加 2 盾。想用固定队伍挑战高压难度，可以从「失响站台」标题页进入「战术演练」，选「深渊回声」。

</details>

### 在教堂与营地近看

祈光大教堂的六盏吊灯悬在柱间。圣火亭的屋脊、四柱、石阶和火盆都有独立的体积，烛台的分枝向前后错开。雾松林道的营火改为四脚支架、悬锅、河石和两堆木柴。按 **F2** 取景，滚轮可以推得更近，按 **Q / E** 环绕，按 **R / T** 改变俯仰。

## 6.3 更新记录 · 三相与四人爆发

- 看巨龙的翼骨便能辨认阶段。伏钟披着绿鳞和黄铜胸甲，折光长出冰晶翼和刃尾，终刻展开裂翼，露出铠甲下的熔火炉心。生命降到 69% 和 34% 时换相。三套造型各有 12 个姿势，普通受击只后仰。伏地时换相仍保持原有的破盾时限。
- 普通攻击、主动技能和可学习的替换技都按招式设计动作与特效。每位角色的两套服装各新增 6 个动作，共 48 张透明角色帧。战斗数值、增幅与技能费用沿用 6.2。
- 律以翼盾冲撞、挑斩和巨剑落地守护全队。悠指挥四台浮游机合击，第五击由电虎贯穿。露娜先降陨星，随后引爆裂月。绘茉展翼，借光莲救起队友并恢复生命与 SP。
- 同一场战斗，首次施展每人的爆发会完整播放像素报幕，重复发动时略缩短报幕停留。实际施展时长不变。提前击倒最后一个目标会省去多余追击，爆发保留标志性的最后一击。
- 想对比造型，可打开离线手册的故障兽图鉴，选好「受击」或「失衡」后切换三阶段。手册中的四人档案可并排查看常态与爆发姿势。巡逻篇的行动档案也能查看，在取景中用 R 换姿势、Tab 换形态。
- 初始队伍原速手动约三分钟，按 T 可切换自动。自由探索时按 F6，再按一次上方向键即可从首项跳到代码巨龙，回车确认。

## 6.2 的变化

- 林道吊桥后方的水车使用磨坊同款木材、铁件和积雪。分段轮圈、双面轮辐和水斗绕同一轮轴转动。水车也会出现在雪林战场。
- 三个入口的代码巨龙均为独战。登场、换阶段、退场与六种招式各有独立音轨。双爪连续攻击同一目标，镜翼飞刃轮流追击两人，吐息与逆时震分两次命中，雷阵与坠星会提前预警。
- 伏钟、折光、终刻三阶段的切换点为 69% 与 34% 生命。转阶段更换弱点，保留当前盾数和失衡时间。叠满增幅的弱点普攻能连削四盾。破盾能直接取消预告中的雷阵和坠星。来不及时可用律的掩护阵列或让队员防御。
- 巨龙有独立的站立受击帧。普通命中只后仰，护盾归零后才会伏地。后续追击、换阶段都不会让它提前站起。四人同步爆发使用新的像素特写。
- 标准初始队伍以约 11 回合、原速手动选招约三分钟为调校目标。战斗没有倒计时。练度、技能和选择会影响耗时。林道演练和巡逻剧情按全队永久攻击增益小幅上调首领耐久，最多增加 58%。不会按战斗中的增幅、爆发、治疗或实战耗时补血。
- 在战斗中按 F1，末页可读本战提示。巡逻篇的行动档案里选中巨龙，按 F2 取景、R 切换 12 个姿势。手册也可逐帧查看。

## 第一次进入

新队伍从钟楼下街东段出发，向右穿过石桥就能到达雾松林道。若从 6.3、6.2、6.1、6.0、5.0 或 4.0 接续，在雪镇按 M 再按 1 可直接到东口。林道与雪镇共用存档和队伍。按 Esc 选择「失响站台」可前往原有十区巡逻篇，该篇单独记录进度。

- WASD 或方向键移动，Shift 跑步，E 或 F 交互。可以点地面、居民、宝箱或怪物，右键取消。点怪物会持续追赶，领队碰到怪物时进入回合战斗。停在安全处、打开地图和查看菜单均无随机遇敌。
- M 地图，J 行程，G 罗盘，C 队伍，K 技能，U 装备，I 背包。鼠标移到地点上或按 Tab 切换目标即可预览路线，回车前往。路线会经过巡逻范围。地图上金边红标表示首领，选中怪物后，按钮下方会显示领头怪的护盾、已探明的弱点以及这组敌人的总数。
- 在雪镇或林道自由探索时，按 F6、停步后按下手柄左摇杆或点暂停菜单下方的「演练」，可反复选择九组敌人。演练沿用队伍等级、技能和装备，用满状态副本与至少三个急救包开始战斗。没有奖励，不消耗背包，不改变巡逻状态。返回后仍在原处。
- 战斗时上下选招，左右换目标，Q 和 E 调整增幅。单体指令确认后会显示伤害和护盾预估，再确认一次出招。按 1 至 6 可直达基础指令，R 切换武器页，7 选择研习技，B 选爆发，T 切换自动，Tab 切换倍速，Esc 返回或暂停，F1 查看指南。林道战后可继续探索、学习技能或回营地。
- 林道有两条过河路线、三段石阶、六组巡逻、四个补给箱、两只信号铃和一座中继塔。「雪线上的回音」允许从任一岸开始。接通双铃、击败守库熊之后登塔可获得「第八声铃」。篝火休整只重置普通巡游兽。可见巡逻兽的位置会随时间变化。
- 手柄使用 Xbox 提示。View 打开地图，Y 进入快传列表，十字键选地点，A 确认，B 取消。Start 打开菜单，Y 查看帮助，LB 和 RB 换页。取景时可用双摇杆移动和环绕。
- F2 开关取景，滚轮调整缩放，Q 和 E 环绕，R 和 T 俯仰，P 定格，Home 复位，V 调整景深，N 开关飘雪，H 开关界面，F12 拍照。

## 6.1 的变化

- 探索时恢复雪钟镇初版的交互提示。靠近居民会出现深色小签和金色细边，交谈使用下方的渐隐对白。抵达区域时短暂显示地名。右上快捷入口、罗盘以及战斗指令沿用霜痕版布局。
- 敌人破防当回合的剩余行动取消，下一回合继续失衡，承受 175% 伤害。下下回合开始时护盾全满、重新决定招式，并按速度行动。多段技能的后续命中享受增伤，不延长失衡时间。选中失衡的敌人可以看到恢复回合。
- 场景新增 30 种像素部件。路灯、火盆、营火、铜铃、木桶、水轮、栅栏、祭坛和小屋陈设按同一调色板制作。打开补给箱后会留下空箱。火焰按灯具自身坐标分帧，水轮保留旋转和镂空，雾气在地面附近逐渐消散。

## 画面与音效

- 九种故障兽共用主角的像素采样规则。每种都有待机、迈步、蓄势、出招、疾行、失衡六张战斗原帧。狼、守库熊、盾龟、水母和石像鬼各有六张额外的林道巡逻帧。巨龙增加展翼、振翅、落地、扬爪、挥爪和站立受击六种姿势。加上折光与终刻两组 24 帧，共 114 张透明精灵，图鉴、战斗、地图与离线手册共用同一套成品。
- 行走按实际路程换帧，浮游和振翅使用独立节拍。战斗以脚底为基准，蓄力、扑击和回身共用同一物理比例。出手、破盾、数值和声音由同一条命中时间轴驱动。
- 水母放电、光纤罗网、罐装风暴、汲取和龙息按各自的发射位置与命中拍点绘制。九种出招提示和一条汲取声由 `tools/production/creature_audio.py` 离线合成，使用 Python 3、NumPy 与 SciPy。它们与破盾提示分开混音。
- 左上只保留行动顺序，右上为全队状态。当前角色身旁显示指令，选敌时折叠，出手时隐藏。敌方脚下显示剩余护盾与弱点，选中目标时才展开预估与意图。
- 雪镇与林道仍为原生 3D 地形。更新了屋脊、窗框、门廊、店内货架、塔顶、岗哨、树木、积雪、岩石、木桥边的灯线和水面。灯火、枝叶、碎冰和雪地的细节按画面中的像素尺寸分层。

## 工程导航

| 位置 | 用途 |
| --- | --- |
| `shirosync.tscn`、`game/chapters.gd` | 篇章切换、野外接战和战后返回 |
| `winter.tscn`、`game/adventure.gd` | 运行入口、输入和交互 |
| `game/roam.gd`、`game/ledger.gd` | 巡逻、警戒与追击、奖励、商店、背包、任务和存读档 |
| `game/chancel.gd`、`game/hearth.gd`、`game/sculpture.gd` | 吊灯、圣火亭、烛台、营火、木柴及其共用建模函数 |
| `scripts/arsenal.gd`、`scripts/armory_fx.gd`、`shaders/forge.gdshader` | 指令配置、弱点与加成、武器及复合属性演出 |
| `game/temple.gd`、`game/hollow.gd`、`game/landmarks.gd`、`game/timber.gd` | 场景装配、林道及战场、营地、水轮、塔楼、桥梁和河道 |
| `game/fixture_parts.gd`、`game/carving.gd`、`tools/production/fixtures/` | 部件尺寸、像素轮廓厚度与侧壁、原始透明图和制作脚本 |
| `game/masonry.gd`、`game/ward.gd`、`game/parish.gd` | 基础网格、街区、教堂和居民 |
| `game/streets.gd`、`game/walk.gd`、`game/session.gd` | 地面、碰撞、寻路、队形、遮挡、镜头和角色采样 |
| `game/hud.gd`、`game/folio.gd`、`game/explore_ui.gd` | 探索提示、队伍、装备、设置和地图 |
| `game/survey.gd`、`game/stock_art.gd` | 林道图、小路、地标和 21 件物品的像素图 |
| `scripts/ui_base.gd`、`scripts/battle_ui.gd`、`scripts/menus.gd`、`scripts/field_ui.gd` | 图标、战斗界面、结算、图鉴及十区巡逻界面 |
| `scripts/combat.gd`、`scripts/rpg/records.gd`、`scripts/main.gd`、`scripts/stage.gd` | 战斗规则、成长、动作、破盾和战场呈现 |
| `scripts/beast_motion.gd`、`scripts/strike_track.gd`、`scripts/fx.gd`、`scripts/hostile_fx.gd` | 巡逻步态、战斗姿势、特效与逐击结算 |
| `scripts/dragon.gd`、`scripts/dragon_motion.gd`、`scripts/dragon_fx.gd` | 巨龙的招式、阶段、演出时序、位移与特效 |
| `scripts/hero_motion.gd`、`scripts/hero_fx.gd`、`scripts/finishers.gd` | 动作关键帧、发射位置、落点时序、招式与爆发演出 |
| `tools/production/encore/`、`tools/production/compile_encore.gd` | 角色与巨龙图集、原始提示词、像素化及裁片 |
| `shaders/summon.gdshader`、`shaders/spell_light.gdshader` | 发光、实机角色轮廓遮挡、召唤物消散 |
| `tools/production/encore_audio.py` | 四组原速和二倍速爆发音效及 23 个出手、命中音色 |
| `art/signal_cutins.png`、`tools/production/signal_cutins.txt` | 四人爆发像素报幕及生成记录 |
| `tools/production/dragon_audio.py`、`audio/wyrm_*.wav` | 九组双声道音效，分别按原速和二倍速输出。重制需 NumPy、SciPy 和 FFmpeg |
| `art/enemy/`、`tools/production/bestiary/` | 114 张游戏精灵与原始图集、制作记录 |
| `sets/`、`shader/`、`shaders/` | 烘焙场景、像素采样、雪地、流水、景深和切换效果 |
| `game/sound.gd`、`audio/`、`tools/production/` | 音频、图集制作记录和 Blender 模型库 |
| `qa/`、`tests/` | 雪镇及野外验证、十区巡逻回归测试 |
| `tools/guide/`、`巡逻篇开发说明.md` | 离线手册源文件、旧篇章技术说明 |

雪镇四张探索地图使用真实的道路、石阶、建筑、门、桥和岩壁网格，战斗切入独立的雪林战场。针叶、角色、飘雪和火光等局部细节用透明面片，配合深度遮挡和屏幕像素对齐。四人各自有 12 张行走帧和 18 张跑步帧。取景角度有限制，便于保持像素立片朝向和画面构图。

导航在烘焙时写入行走高度、占用格与地图纹理。加载对应区域时才连接 AStar 图。切换到战斗时，探索场景暂停并保留现场，胜利判定只发放一次奖励。雪镇与十区共用战斗规则，角色进度分别保存。可修改 `game/roam.gd` 的 `PATROLS` 和 `BOUNTY` 调整巡逻路线、成员、奖励和宝箱。

## 存档与兼容

Windows 数据目录为 `%APPDATA%\ShiroSync\Rime64`。雪镇和林道写入 `winter.cfg`，巡逻篇写入 `districts.cfg`，前一份进度保存在同名的 `.bak`。一个篇章在新目录主档和备份均不存在时，依次尝试只读加载相邻的 `Rime63` 6.3、`Rime62` 6.2、`Rime61` 6.1、`Rime` 6.0、`Snowtrail` 5.0 和 `Frostbell` 4.0 进度。游戏只在新目录中继续保存。若旧角色站位与新烛台或柴堆重叠，会移到同一高度附近能落脚的位置。4.0 雪镇档没有林道队伍时会创建初始队伍。取景照片分别保存在 `photos` 和 `captures`。

## 修改怪物原帧

直接替换 `art/enemy/` 下的 PNG 后，重新导入即可。保留文件名、透明通道和当前贴图导入选项。战斗帧以足底中心为锚点，裁切范围可变，参考高度在 `scripts/beast_motion.gd` 的 `HEIGHTS` 中。巡逻帧使用固定画布，脚底和关节要对齐。

原始 3 × 2 图集和描述保存在 `tools/production/bestiary`。四张白底图集的透明裁片保存在 `slot/`。已有裁片可以直接使用。需要从白底原图重新提取时，运行 `tools/production/import_slots.ps1 -SkillPath <extract_slot.py 的路径>`，使用 sprite-style-transfer 的提取脚本。其他图集自带透明通道。在工程根目录用以下命令重新生成基础 90 帧。仅编译飞行页时，在第一条命令后添加 `-- flight`。生成器会覆盖对应成品，请先保留手工修改。

```powershell
godot --headless --path . --script res://tools/production/compile_beasts.gd
godot --headless --path . --import
```

## 重建 6.4 战斗素材

内置图像生成工具制作的七张透明原稿与同名提示词在 `tools/production/armory/`。下列命令会重建 `art/armory/` 的 72 张常态与爆发装武器姿势，另有治疗无人机 6 帧。开发者可在第一条命令末尾加 `-- --inspect`，在工程上一级查看拼版。

```powershell
godot --headless --path . --script res://tools/production/compile_armory.gd
godot --headless --path . --import
```

## 重建 6.3 战斗素材

游戏已附成品。需要修改时，先保留自己的改图，再在工程根目录执行下列命令。生成器从十张透明原稿重新切出 24 张巨龙帧、48 张主角帧和 8 张招式图形。音频脚本使用 Python 3、NumPy、SciPy 和 FFmpeg。

```powershell
godot --headless --path . --script res://tools/production/compile_encore.gd
python -B tools/production/encore_audio.py
godot --headless --path . --import
```

## 像素部件与场景烘焙

`tools/production/fixtures/` 中的四组透明素材与对应的提示词均已随工程保留。离线脚本编译 23 种主体和 7 种手绘小物件，共用 74 色调色板。日常开发可以直接使用 `art/joinery.png`。若修改图集素材或部件尺寸，按下面的顺序编译。轮廓厚度由实际像素的透明边缘生成，因此形状改变后也需要重烘焙。

```powershell
godot --headless --path . --script res://tools/production/fixtures/assemble.gd
godot --headless --path . --import
godot --headless --path . --script res://qa/bake.gd
```

## 地图修改

在工程目录执行以下 PowerShell 命令，将 `godot` 替换为本机 Godot 4.7 控制台程序。仅运行工程时无需烘焙。若准备覆盖在编辑器里手改的 `.scn`，请先备份相应文件。

```powershell
godot --headless --path . --import
godot --path . -- --live
godot --headless --path . --script res://qa/bake.gd -- --pine
godot --headless --path . --script res://qa/network.gd
godot --headless --path . --script res://qa/routes.gd
```

`--live` 直接组装雪镇和林道网格。`--sanctuary` 更新教堂与林道，`--nave` 只更新教堂。`--pine` 只更新 `sets/snowtrail.scn`。`--mill` 更新林道和雪林战场的水车。改用 `--new` 会烘焙下街、林道和雪林战场。无额外参数则生成本篇五个场景。十区巡逻篇使用独立的 `tests/bake_sets.gd`。雪镇音轨可由 `tools/production/winter_audio.py` 重新合成，河流底噪复用工程内已有的 `audio/river_bank.ogg`。

## 验收与复现

```powershell
godot --headless --path . --script res://tests/armory_rules.gd
godot --headless --path . --script res://tests/relief_rules.gd
godot --headless --path . --script res://tests/break_window.gd
godot --headless --path . --script res://tests/dragon_rules.gd
godot --headless --path . -- --reel --dragon-film --dry --rate=60
godot --headless --path . -- --walktest --background --rate=60
godot --headless --path . -- --trailqa --full-trip
godot --headless --path . -- --fieldqa --logic
New-Item -ItemType Directory -Force ../Rime64_QA
$shots = (Resolve-Path -LiteralPath '../Rime64_QA').Path
godot --path . --resolution 1920x1080 -- --proof --relief --all "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --armory-qa "--out=$shots"
godot --path . --resolution 1366x768 -- --trailqa --armory-qa --fast --gentle "--out=$shots"
godot --path . --resolution 1920x1080 -- --proof --fixtures "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --dragon-qa --dense "--out=$shots"
godot --path . --resolution 1366x768 -- --trailqa --dragon-qa --fast --gentle "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --break-qa "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --full-trip "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --practice-qa "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --beasts "--out=$shots"
godot --path . --resolution 1920x1080 -- --trailqa --beasts --effects "--out=$shots"
godot --path . --resolution 1600x900 -- --fieldqa --gallery --all-poses "--out=$shots"
godot --path . --resolution 1920x1080 -- --linktest --migration --panels "--out=$shots"
godot --path . --resolution 1920x1080 -- --wild-ui --goods "--out=$shots"
godot --path . --resolution 1920x1080 -- --idle --all "--out=$shots"
godot --path . --resolution 1920x1080 -- --idle-check "--out=$shots"
godot --path . --resolution 1920x1080 -- --optics "--out=$shots"
godot --path . --resolution 1920x1080 -- --proof --only=rope,rise,tower "--out=$shots"
```

`tests/armory_rules.gd` 验证六种武器、四种属性、技能学习、预测和分阶段探明。`--trailqa --armory-qa` 通过实际键位、手柄事件和鼠标点击检查演练、回合内切换、命中时序和存档隔离。`--reel --armory-film --rate=60` 可以重放四处取景与两回合巨龙战。`--proof --relief --all` 记录教堂和林道的三个角度，`tests/relief_rules.gd` 检查烘焙后的尺寸、灯具净空及可行走区域。

`tests/dragon_rules.gd` 覆盖重招中断、同一轮的多次阈值变化、失衡恢复、队员提前倒下、伤害预览、单次回调与高压策略。`--dragon-qa` 通过实际演练入口测试登场、选招、暂停、重试和退出。`--dense` 按每秒 60 个状态检查普通受击、失衡姿势和画面边界。`--reel --dragon-film --rate=60` 配合 Godot Movie Maker 录制吊桥水车和一场完整的 1× 对决。录制脚本通过按键输入内置推荐策略，不直接改动生命、护盾、行动顺序或进度。`--dry` 只演算流程。

用 `--trailqa --encore-qa --logic` 在雪林演练中检查 95 组指令、两套衣装、提前击倒和暂停。去掉 `--logic` 并指定 `--out` 后会保存动作截图。可加 `--fast --gentle` 复测二倍速和减弱镜头。

自动测试使用进程专属的临时档。`--proof --fixtures` 检查居民对白、场景出入口、铃、箱和水轮。`--trailqa --break-qa` 在演练中用交叉刃与弧光连射破盾，检查第 1、2 回合停手、第 3 回合恢复及其他怪物的行动。`--trailqa` 检查接战、结算、重试和篝火状态。`--full-trip` 从下街用真实移动、交互、战斗和装备流程完成六组遭遇及双铃委托。`--practice-qa` 检验演练胜败与存档隔离。`--beasts` 检验九种怪物的动作、落点、受击与破盾。`--gallery --all-poses` 检查并导出全部怪物战斗姿势。`--migration` 在临时目录构造多代旧版数据，检查升级与备份优先级。像素比较需要 GPU，覆盖行走、奔跑、居民及六组野怪双朝向。6.1 的短片用 `--reel --winter-details --rate=60` 重放。前半段剪接下街、林道、祭坛等机位，后半段使用演练的真实回合顺序。连续探索路线位于 `qa/snowreel.gd`，用 `--reel --trail-film --rate=60` 配合 Godot Movie Maker 即可重放。在此命令后加 `--motion-showcase` 会改为九场单独布置的出招演示，固定攻击方和招式轮次便于比较。这个开关只影响录制模式。

## 导出

```powershell
New-Item -ItemType Directory -Force ../霜痕6.4_试玩
godot --headless --path . --export-release "Windows Desktop" "../霜痕6.4_试玩/雪钟镇.exe"
python tools/guide/build_guide.py --godot godot --out "../霜痕6.4_试玩/霜痕手册.html"
```

发行版在可执行文件中内嵌资源。引擎及第三方许可见 `tools/windows_template`，字体许可见 `fonts`。重新发布时附带许可文本。若修改了林道地点，用 `--wild-ui --print-guide` 配合上方的截图命令，将生成的 `paper.png` 和 `pine_routes.json` 更新到 `tools/guide` 并核对地点名称，再编译离线手册。
