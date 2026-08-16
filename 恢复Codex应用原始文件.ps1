#requires -Version 5.1
<#
  恢复 Codex 应用原始文件 —— Windows 版（PowerShell）
  对应 macOS 版「恢复Codex应用原始文件.command」：
  从「安装茄子完整出厂设置.ps1」自动创建的备份恢复 app.asar。
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$SCRIPT_DIR = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($SCRIPT_DIR)) { $SCRIPT_DIR = (Get-Location).Path }

. (Join-Path $SCRIPT_DIR "scripts\windows-common.ps1")

$TARGET = Find-CodexAsar
if (-not $TARGET) {
  Write-Host "未找到 Codex 应用文件（app.asar），无法恢复。" -ForegroundColor Yellow
  Read-Host "按回车键关闭……"
  exit 1
}
Write-Host "定位到应用文件：$TARGET"

$BACKUP = "$TARGET$QIEZI_BACKUP_SUFFIX"
if (-not (Test-Path -LiteralPath $BACKUP)) {
  Write-Host "没有找到可恢复的备份：$BACKUP" -ForegroundColor Yellow
  Read-Host "按回车键关闭……"
  exit 1
}

if (-not (Test-IsAdmin) -and ($TARGET -like "C:\Program Files\WindowsApps\*" -or $TARGET -like "C:\Program Files\*")) {
  Write-Host "目标位于受保护目录（WindowsApps / Program Files），需要以管理员身份运行本脚本。未做修改。" -ForegroundColor Red
  Write-Host "请右键“以管理员身份运行”PowerShell 后，再执行本脚本。"
  Read-Host "按回车键关闭……"
  exit 1
}

$tempFile = "$TARGET.qiezi-restoring-$PID"
try {
  Copy-Item -LiteralPath $BACKUP -Destination $tempFile -Force
  Move-Item -LiteralPath $tempFile -Destination $TARGET -Force
} catch {
  if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -Force }
  Write-Host "恢复失败：$($_.Exception.Message)" -ForegroundColor Red
  Read-Host "按回车键关闭……"
  exit 1
}

Write-Host "已从备份恢复 Codex 应用文件。" -ForegroundColor Green
Write-Host "请完全退出 Codex 后重新打开。"
Read-Host "按回车键关闭……"