param(
    [string]$UsbRoot = '',
    [string]$Dst = '',
    [switch]$NoLaunch
)
$ErrorActionPreference = 'Stop'

if (-not $UsbRoot) {
    $UsbRoot = $PSScriptRoot
    if (-not $UsbRoot.EndsWith('\')) { $UsbRoot = Split-Path -Parent $UsbRoot }
}
if (-not $UsbRoot.EndsWith('\')) { $UsbRoot += '\' }
if (-not $Dst) { $Dst = Join-Path $env:USERPROFILE '.lmstudio' }

$AppDir   = Join-Path $UsbRoot 'AI工具\LM Studio'
$AppExe   = Join-Path $AppDir 'LM Studio.exe'
$ModelDir = Join-Path $UsbRoot 'AI模型'
$PkgDir   = Join-Path $UsbRoot 'AI工具\portable-data'

function Fail([string]$msg) {
    Write-Host ('[错误] ' + $msg) -ForegroundColor Red
    exit 1
}

if (-not (Test-Path -LiteralPath $AppExe))   { Fail ('找不到软件：' + $AppExe) }
if (-not (Test-Path -LiteralPath $ModelDir)) { Fail ('找不到模型文件夹：' + $ModelDir) }
if (-not (Test-Path -LiteralPath (Join-Path $PkgDir 'extensions'))) { Fail ('便携数据不完整：缺少 ' + (Join-Path $PkgDir 'extensions')) }
if (-not (Test-Path -LiteralPath $Dst)) { New-Item -ItemType Directory -Path $Dst | Out-Null }

Write-Host ('正在准备运行环境 -> ' + $Dst)

foreach ($name in @('extensions','bin')) {
    $s = Join-Path $PkgDir $name
    $d = Join-Path $Dst $name
    & robocopy $s $d /E /MT:8 /R:2 /W:1 /NFL /NDL /NP
    if ($LASTEXITCODE -ge 8) { Fail ('复制 ' + $name + ' 失败（robocopy 返回码 ' + $LASTEXITCODE + '）') }
}

$tpl = [IO.File]::ReadAllText((Join-Path $PkgDir 'settings.json'), [Text.Encoding]::UTF8)
$bs = [string][char]92
$modelJson = $ModelDir.Replace($bs, $bs + $bs)
$key = '"downloadsFolder": "'
$i = $tpl.IndexOf($key)
if ($i -lt 0) { Fail '模板 settings.json 里没有找到 downloadsFolder 字段' }
$vStart = $i + $key.Length
$vEnd = $tpl.IndexOf('"', $vStart)
if ($vEnd -lt 0) { Fail '模板 settings.json 格式异常' }
$tpl = $tpl.Substring(0, $vStart) + $modelJson + $tpl.Substring($vEnd)
[IO.File]::WriteAllText((Join-Path $Dst 'settings.json'), $tpl, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ('模型目录已指向：' + $ModelDir)

if ($NoLaunch) { Write-Host '准备完成（测试模式，未启动软件）'; exit 0 }

Write-Host '启动 LM Studio ...'
Start-Process -FilePath $AppExe -WorkingDirectory $AppDir
exit 0
