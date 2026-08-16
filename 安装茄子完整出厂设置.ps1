#requires -Version 5.1
<#
  茄子完整出厂设置 —— Windows 版（PowerShell）
  对应 macOS 版「安装茄子完整出厂设置.command」：
  1. 安装茄子桌宠；
  2. 修改 Codex 的 app.asar（仅支持 26.803.61601 / Build 6396），
     使阿拉丁动画播放 3 秒并停留到第 8 秒。
  注意：会破坏应用代码签名，Codex 更新可能覆盖；脚本会自动备份，
        版本或代码特征不匹配时不会修改。
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$SCRIPT_DIR = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($SCRIPT_DIR)) { $SCRIPT_DIR = (Get-Location).Path }

. (Join-Path $SCRIPT_DIR "scripts\windows-common.ps1")

Write-Host "茄子完整出厂设置将执行两件事："
Write-Host "1. 安装茄子桌宠；"
Write-Host "2. 修改 Codex 的 app.asar，使阿拉丁动画播放 3 秒并停留到第 8 秒。"
Write-Host ""
Write-Host "注意：这会使应用代码签名校验失败，且 Codex 更新可能覆盖修改。"
Write-Host "脚本会先自动备份；版本或代码特征不匹配时不会修改。"
Write-Host ""
$CONFIRM = Read-Host "确认继续请输入 YES"
if ($CONFIRM -ne "YES") {
  Write-Host "已取消，没有修改 Codex 应用。"
  Read-Host "按回车键关闭……"
  exit 0
}

# 1) 安装桌宠（在子进程中运行，避免脚本内 exit 结束本脚本）
$installScript = Join-Path $SCRIPT_DIR "安装茄子桌宠.ps1"
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $installScript -NonInteractive
if ($LASTEXITCODE -ne 0) {
  Write-Host "桌宠安装失败，已中止高级安装。" -ForegroundColor Red
  Read-Host "按回车键关闭……"
  exit 1
}

# 2) 定位并修补 app.asar
$TARGET = Find-CodexAsar
if (-not $TARGET) {
  Write-Host "未找到 Codex 应用文件（app.asar），未做修改。请确认已安装 Codex 桌面版。" -ForegroundColor Yellow
  Read-Host "按回车键关闭……"
  exit 1
}
Write-Host "定位到应用文件：$TARGET"

$version = Get-CodexVersion -AsarPath $TARGET
if ($version -and $version -ne $QIEZI_EXPECTED_VERSION) {
  Write-Host "版本不匹配：仅支持 $QIEZI_EXPECTED_VERSION（Build 6396），当前为 $version。未做修改。" -ForegroundColor Yellow
  Read-Host "按回车键关闭……"
  exit 0
}

if (-not (Test-IsAdmin) -and ($TARGET -like "C:\Program Files\WindowsApps\*" -or $TARGET -like "C:\Program Files\*")) {
  Write-Host "目标位于受保护目录（WindowsApps / Program Files），需要以管理员身份运行本脚本。未做修改。" -ForegroundColor Red
  Write-Host "请右键“以管理员身份运行”PowerShell 后，再执行本脚本。"
  Read-Host "按回车键关闭……"
  exit 1
}

$BACKUP = "$TARGET$QIEZI_BACKUP_SUFFIX"

$patches = @(
  @{ Name = "动画循环与阿拉丁/拍照单次播放"; Original = 'function f(e,t){let n=b[e];if(t)return{frames:[p(n,0)],loopStartIndex:null};if(e===`idle`)return{frames:y,loopStartIndex:0};let r=[...n,...n,...n];return{frames:[...r,...y],loopStartIndex:r.length}}'; Replacement = 'function f(e,t){let n=b[e];if(t)return{frames:[p(n,0)]};if(e===`jumping`||e===`waving`)return{frames:n};if(e===`idle`)return{frames:y,loopStartIndex:0};return{frames:n,loopStartIndex:0}}' },
  @{ Name = "网页层每次打开触发阿拉丁"; Original = 'function Gr(e,t){return Ge(e,t)||le(oi,[]).includes(e.id)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}'; Replacement = 'function Gr(e,t){return Ge(e,t)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}' },
  @{ Name = "原生层每次打开触发阿拉丁"; Original = 'function _n(e,t){return Ue(e,t)||ye(An,[]).includes(e.id)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}'; Replacement = 'function _n(e,t){return Ue(e,t)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}' },
  @{ Name = "阿拉丁出场优先级"; Original = 'function yn(e){switch(e){case`activity`:return-2;case`attention`:return-1;case`first-awake`:case`multi-agent`:case`session`:return 4}}'; Replacement = 'function yn(e){switch(e){case`first-awake`:return-3;case`attention`:return-2;case`activity`:return-1;default:return 4}}' },
  @{ Name = "工作状态优先级"; Original = 'function bn(e){switch(e){case`waiting`:return 0;case`failed`:return 1;case`review`:return 2;case`running`:return 3;case`idle`:return 4}}'; Replacement = 'function bn(e){switch(e){case`waiting`:return 0;case`running`:return 1;case`failed`:return 2;case`review`:return 3;case`idle`:return 4}}' },
  @{ Name = "拍照三秒"; Original = 'jumping:m(4,5,140,280)'; Replacement = 'jumping:m(4,5,600,600)' },
  @{ Name = "阿拉丁三秒并停留"; Original = 'waving:m(3,4,140,280)'; Replacement = 'waving:m(3,4,1e3,1e3)' }
)

$data = Read-TextBytes $TARGET

# 已安装检测
$already = $true
foreach ($p in $patches) {
  if (-not $data.Contains($p.Replacement)) { $already = $false; break }
}
if ($already) {
  Write-Host "阿拉丁完整出厂设置已经安装，无需重复修改。"
  Read-Host "按回车键关闭……"
  exit 0
}

if (-not $data.Contains("wn=8*1e3")) {
  Write-Host "未检测到 8 秒出场窗口，未写入应用。" -ForegroundColor Yellow
  Read-Host "按回车键关闭……"
  exit 1
}

$patched = $data
foreach ($p in $patches) {
  if ($p.Replacement.Length -gt $p.Original.Length) {
    Write-Host "补丁内容过长：$($p.Name)。未写入应用。" -ForegroundColor Red
    Read-Host "按回车键关闭……"
    exit 1
  }
  $oldCount = Count-Occurrences -Text $patched -Needle $p.Original
  $newCount = Count-Occurrences -Text $patched -Needle $p.Replacement
  if ($oldCount -ne 1 -or $newCount -ne 0) {
    Write-Host "代码特征不匹配（$($p.Name)）：old=$oldCount, new=$newCount。未写入应用。" -ForegroundColor Yellow
    Read-Host "按回车键关闭……"
    exit 1
  }
  $repl = $p.Replacement.PadRight($p.Original.Length, ';')
  $patched = $patched.Replace($p.Original, $repl)
}

if (-not (Test-Path -LiteralPath $BACKUP)) {
  [System.IO.File]::WriteAllBytes($BACKUP, [System.IO.File]::ReadAllBytes($TARGET))
  Write-Host "已备份原始应用文件：$BACKUP"
}

$tempFile = "$TARGET.qiezi-patching-$PID"
try {
  Write-TextBytes -Path $tempFile -Content $patched
} catch {
  if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -Force }
  Write-Host "写入失败：$($_.Exception.Message)" -ForegroundColor Red
  Write-Host "如果目标位于 WindowsApps（微软商店版），可能需要先取得文件所有权（TrustedInstaller），或换用非商店安装的 Codex。" -ForegroundColor Yellow
  Read-Host "按回车键关闭……"
  exit 1
}

try {
  if ((Get-Item -LiteralPath $tempFile).Length -ne (Get-Item -LiteralPath $TARGET).Length) {
    Write-Host "内部校验失败：文件长度变化，未写入应用。" -ForegroundColor Red
    exit 1
  }
  Move-Item -LiteralPath $tempFile -Destination $TARGET -Force
} finally {
  if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -Force }
}

# 写入后校验
$installed = Read-TextBytes $TARGET
$ok = $true
foreach ($p in $patches) {
  if ((Count-Occurrences -Text $installed -Needle $p.Replacement) -ne 1) { $ok = $false; break }
}
if (-not $ok) {
  Write-Host "写入后校验失败：请用「恢复Codex应用原始文件.ps1」还原。" -ForegroundColor Red
  Read-Host "按回车键关闭……"
  exit 1
}

Write-Host "已应用阿拉丁完整出厂设置。" -ForegroundColor Green
Write-Host "备份：$BACKUP"
Write-Host "时间线：0/1/2/3 秒显示四帧，最后一帧停留到第 8 秒。"
Write-Host "请完全退出 Codex 后重新打开。"
Read-Host "按回车键关闭……"