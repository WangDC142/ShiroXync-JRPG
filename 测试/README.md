# 复测西陆行记

在工程根目录使用 PowerShell 和 Godot 4.7 控制台版。首次运行前完成资源导入。脚本要求 `--qa`，测试存档、路径数据与截图只写入 `OUT_DIR`。不要指向玩家存档目录。

```powershell
$gd = 'D:\Godot\Godot_console.exe'
$env:OUT_DIR = (New-Item -ItemType Directory -Force 测试/results).FullName
$env:TAG = 'local'
& $gd --headless --path . --import
foreach ($name in 'axis','worldtrip','walk_grid','safegrid','chain','travel_settings') {
    & $gd --headless --path . --audio-driver Dummy --script "$PWD/测试/$name.gd" -- --qa
    if ($LASTEXITCODE -ne 0) { throw "$name failed" }
}
& $gd --path . --audio-driver Dummy --script "$PWD/测试/hollow_walk.gd" -- --qa
if ($LASTEXITCODE -ne 0) { throw "hollow_walk failed" }
& $gd --path . --audio-driver Dummy --script "$PWD/测试/cleanbattle.gd" -- --qa
```

- `axis` 逐个接近出口，验证切图、相对方向与落地状态。`worldtrip` 检查整张路线网、区域交互、宝箱去重、音乐和进度恢复。
- `hollow_walk` 分别检查望雁古道桥上、桥下的进洞提示。进洞后以 12°、18.25°、24.5° 三个俯角双向走完东西主路和三条连接路，再往返六条支路，从南口回到古道桥下。三座岩桥逐层检查读档位置、地图显示和桥边防跌落，同时验证旧版地窟存档可回到入口。图形模式会在 `OUT_DIR` 保存洞口提示、入洞画面和桥下行走的四帧预览。
- `hollow_visibility` 在图形模式下检查主路、支路、桥面和装饰周围的角色可见性。设置 OUT_DIR 后运行下方命令。默认使用六组俯角与手动倍率。用于统计可见像素的洋红色轮廓只在测试进程中显示。默认严格检查会在任一站位的可见轮廓低于无遮挡样本的 88% 时返回失败。当前地窟已移除前景透视，出现自然遮挡时，追加 --measure-occlusion 可记录遮挡分布和截图。该模式保留校准、场景恢复和主相机检查，结果中的 fully_hidden 表示角色完全不可见的采样次数。

~~~powershell
& $gd --path . --windowed --resolution 768x432 --disable-vsync --disable-render-loop --fixed-fps 60 --audio-driver Dummy --script "$PWD/测试/hollow_visibility.gd" -- --qa
~~~

- `walk_grid` 从出生点寻找通往目标的路径，并用移动逻辑复走。`safegrid` 额外检查周围的可走空间，生成两岸的路径数据。**先跑 safegrid，再跑 chain**，两者使用相同输出目录。`chain` 核对实际渡口与东西边界的往返。
- `travel_settings` 检查快捷传送和镜头设置。`cleanbattle` 需要图形设备，使用模拟旧存档，直接调用战斗进入、胜利记账与返回接口，检查三个遭遇的背景和奖励。
- 检查发行包时用 `--main-pack "绝对路径/风铃渡_v1.4.0.exe"` 替换 `--path .`，保留外部测试脚本绝对路径。无需再次导入资源。

## 战斗系统回归

沿用上面的 Godot 4.7、OUT_DIR 和 `--qa` 配置。测试只使用临时进度。

```powershell
& $gd --headless --path . --audio-driver Dummy --script "$PWD/测试/battle_waves.gd" -- --qa
& $gd --path . --audio-driver Dummy --script "$PWD/测试/arena_test.gd" -- --qa
& $gd --path . --audio-driver Dummy --script "$PWD/测试/battle_return.gd" -- --qa
```

- `battle_waves` 读取地图配置，逐场检查阵容合法性、行动值顺序和自动战斗结局。
- `arena_test` 验证鼠标和键盘选敌、重复编队、破防姿态、技能命中帧与自动战斗，并保存选敌和开战截图。快速模拟期间关闭音频播放。
- `battle_return` 从芦湾水径进入自由对战并返回，再打完当地一场剧情遭遇，检查结算奖励和返回地图。
