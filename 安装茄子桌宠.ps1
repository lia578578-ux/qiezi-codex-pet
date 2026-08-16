#requires -Version 5.1
<#
  茄子 Codex 桌宠 —— Windows 一键安装脚本（PowerShell 版）
  对应 macOS 版「安装茄子桌宠.command」，逻辑保持一致：
  1. 合并图集分片（如果没有完整 spritesheet.webp）
  2. 校验 SHA256
  3. 备份同名旧桌宠后，安装到 ~/.codex/pets/qiezi
#>
[CmdletBinding()]
param(
  [switch]$NonInteractive
)

$ErrorActionPreference = "Stop"

$SCRIPT_DIR = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($SCRIPT_DIR)) { $SCRIPT_DIR = (Get-Location).Path }

$SOURCE_DIR   = Join-Path $SCRIPT_DIR "qiezi"
$TARGET_ROOT  = if ($env:CODEX_PET_INSTALL_ROOT) { $env:CODEX_PET_INSTALL_ROOT } else { Join-Path $HOME ".codex\pets" }
$TARGET_DIR   = Join-Path $TARGET_ROOT "qiezi"
$EXPECTED_SHA = "8e02322390b59345fa3010e1a450f63c4624b2c66af4ef27cc06cc614f1fa8fb"

function Pause-IfInteractive {
  if (-not $NonInteractive) { Read-Host "按回车键关闭……" }
}

if (-not (Test-Path -LiteralPath (Join-Path $SOURCE_DIR "pet.json"))) {
  Write-Host "安装失败：文件内容不完整，请重新下载并完整解压。" -ForegroundColor Red
  Pause-IfInteractive
  exit 1
}

New-Item -ItemType Directory -Path $TARGET_ROOT -Force | Out-Null
$TEMP_DIR = Join-Path $TARGET_ROOT (".qiezi-install." + [System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $TEMP_DIR | Out-Null

try {
  Copy-Item -LiteralPath (Join-Path $SOURCE_DIR "pet.json") -Destination (Join-Path $TEMP_DIR "pet.json")

  $SPRITE_SRC = Join-Path $SOURCE_DIR "spritesheet.webp"
  if (Test-Path -LiteralPath $SPRITE_SRC) {
    Copy-Item -LiteralPath $SPRITE_SRC -Destination (Join-Path $TEMP_DIR "spritesheet.webp")
  } else {
    $parts = @(Get-ChildItem -LiteralPath (Join-Path $SOURCE_DIR "parts") -Filter "spritesheet.webp.part-*" -ErrorAction SilentlyContinue | Sort-Object Name)
    if ($parts.Count -eq 0) {
      Write-Host "安装失败：没有找到完整图集或图集分片。" -ForegroundColor Red
      Pause-IfInteractive
      exit 1
    }
    $SPRITE_OUT = Join-Path $TEMP_DIR "spritesheet.webp"
    $fs = [System.IO.File]::Create($SPRITE_OUT)
    try {
      foreach ($p in $parts) {
        $bytes = [System.IO.File]::ReadAllBytes($p.FullName)
        $fs.Write($bytes, 0, $bytes.Length)
      }
    } finally {
      $fs.Close()
    }
  }

  $ACTUAL = (Get-FileHash -LiteralPath (Join-Path $TEMP_DIR "spritesheet.webp") -Algorithm SHA256).Hash.ToLower()
  if ($ACTUAL -ne $EXPECTED_SHA) {
    Write-Host "安装失败：图集校验不通过（$ACTUAL），请重新下载。" -ForegroundColor Red
    Pause-IfInteractive
    exit 1
  }

  if (Test-Path -LiteralPath $TARGET_DIR) {
    $BACKUP_DIR = Join-Path $TARGET_ROOT ("qiezi.backup." + (Get-Date -Format "yyyyMMdd-HHmmss"))
    Move-Item -LiteralPath $TARGET_DIR -Destination $BACKUP_DIR
    Write-Host "已备份原有茄子桌宠到：$BACKUP_DIR"
  }

  Move-Item -LiteralPath $TEMP_DIR -Destination $TARGET_DIR
  Write-Host ""
  Write-Host "茄子桌宠安装完成。" -ForegroundColor Green
  Write-Host "安装位置：$TARGET_DIR"
  Write-Host "请完全退出 Codex（退出托盘/任务栏全部进程）后重新打开，在桌宠列表中选择“茄子”。"
} finally {
  if (Test-Path -LiteralPath $TEMP_DIR) { Remove-Item -LiteralPath $TEMP_DIR -Recurse -Force }
}

Pause-IfInteractive