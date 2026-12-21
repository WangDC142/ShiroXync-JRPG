# 复测西陆行记

在工程根目录使用 PowerShell 和 Godot 4.7 控制台版。首次运行前完成资源导入。脚本要求 `--qa`，测试存档、路径数据与截图只写入 `OUT_DIR`。不要指向玩家存档目录。

```powershell
$gd = 'D:\Godot\Godot_console.exe'
$env:OUT_DIR = (New-Item -ItemType Directory -Force qa/results).FullName
$env:TAG = 'local'
& $gd --headless --path . --import
foreach ($name in 'axis','worldtrip','walk_grid','safegrid','chain','travel_settings') {
    & $gd --headless --path . --audio-driver Dummy --script "$PWD/qa/$name.gd" -- --qa
    if ($LASTEXITCODE -ne 0) { throw "$name failed" }
}
& $gd --path . --audio-driver Dummy --script "$PWD/qa/cleanbattle.gd" -- --qa
```

- `axis` 逐个接近出口，验证切图、相对方向与落地状态。`worldtrip` 检查整张路线网、区域交互、宝箱去重、音乐和进度恢复。
- `walk_grid` 从出生点寻找通往目标的路径，并用移动逻辑复走。`safegrid` 额外检查周围的可走空间，生成两岸的路径数据。**先跑 safegrid，再跑 chain**，两者使用相同输出目录。`chain` 核对实际渡口与东西边界的往返。
- `travel_settings` 检查快捷传送和镜头设置。`cleanbattle` 需要图形设备，使用模拟旧存档，直接调用战斗进入、胜利记账与返回接口，检查三个遭遇的背景和奖励。
- 检查发行包时用 `--main-pack "绝对路径/风铃渡_v1.4.0.exe"` 替换 `--path .`，保留外部测试脚本绝对路径。无需再次导入资源。
