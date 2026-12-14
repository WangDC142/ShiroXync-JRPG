param([string]$SkillPath=(Join-Path $HOME '.codex/skills/sprite-style-transfer/scripts/extract_slot.py'))
$ErrorActionPreference = 'Stop'
$SourceDir = Join-Path $PSScriptRoot 'bestiary'
$DestDir = Join-Path $SourceDir 'slot'
New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
foreach ($Sheet in @('wolf','wolf_walk','bear_walk','gargoyle_walk')) {
    foreach ($Index in 0..5) {
        $Row = 1+[int][Math]::Floor($Index/3)
        $Col = 1+$Index%3
        $Tolerance = if ($Sheet -eq 'wolf') { 83 } elseif ($Sheet -eq 'gargoyle_walk') { 97 } else { 116 }
        python $SkillPath --rows 2 --cols 3 --input "$SourceDir/$Sheet.png" --out "$DestDir/$Sheet$Index.png" --target-slot "$Row,$Col" --tol $Tolerance --pad 4
        if ($LASTEXITCODE -ne 0) {throw "Slot extraction failed for $Sheet $Index"}
    }
}
