#requires -Version 5.1
<#
  Windows 版脚本共用函数：
  - 定位 Codex 的 app.asar（普通安装 / Microsoft Store）
  - 读取 Codex 版本号
  - 管理员判断
  - 字节安全的文本读写与统计

  WindowsApps 目录受系统保护、无法直接枚举，因此商店版通过
  Get-AppxPackage 包注册信息或运行中进程路径定位。
#>

$script:QIEZI_EXPECTED_VERSION = "26.803.61601"
$script:QIEZI_BACKUP_SUFFIX    = ".qiezi-before-aladdin-factory-26.803.61601"

function Add-Candidate {
  param([System.Collections.Generic.List[string]]$List, [string]$Path)
  if ($Path -and (Test-Path -LiteralPath $Path) -and -not $List.Contains($Path)) {
    $List.Add($Path)
  }
}

function Find-CodexAsar {
  $candidates = New-Object System.Collections.Generic.List[string]

  # 常见非商店安装
  Add-Candidate $candidates (Join-Path $env:LOCALAPPDATA "Programs\Codex\resources\app.asar")
  Add-Candidate $candidates (Join-Path ${env:ProgramFiles} "Codex\resources\app.asar")
  Add-Candidate $candidates (Join-Path ${env:ProgramFiles(x86)} "Codex\resources\app.asar")

  # Microsoft Store 安装：包注册信息
  try {
    $pkg = Get-AppxPackage -Name "OpenAI.Codex" -ErrorAction Stop |
      Sort-Object Version -Descending | Select-Object -First 1
    if ($pkg) {
      Add-Candidate $candidates (Join-Path $pkg.InstallLocation "app\resources\app.asar")
    }
  } catch { }

  # 兜底：从正在运行的 Codex 进程路径反推
  foreach ($proc in @(Get-Process -Name "ChatGPT", "codex" -ErrorAction SilentlyContinue)) {
    if ($proc.Path) {
      $dir = Split-Path $proc.Path -Parent
      Add-Candidate $candidates (Join-Path $dir "app.asar")
      Add-Candidate $candidates (Join-Path $dir "resources\app.asar")
    }
  }

  if ($candidates.Count -gt 0) { return $candidates[0] }
  return $null
}

function Get-CodexVersion {
  param([string]$AsarPath)
  # 商店版：包注册信息里的版本最可靠
  try {
    $pkg = Get-AppxPackage -Name "OpenAI.Codex" -ErrorAction Stop |
      Sort-Object Version -Descending | Select-Object -First 1
    if ($pkg -and $pkg.Version) {
      $v = $pkg.Version.ToString()
      if ($v.EndsWith(".0")) { $v = $v.Substring(0, $v.Length - 2) }
      return $v
    }
  } catch { }
  # 路径兜底
  if ($AsarPath -match "OpenAI\.Codex_([0-9.]+)") {
    return ($Matches[1] -replace "\.0$", "")
  }
  # exe 文件版本兜底
  $root = Split-Path (Split-Path $AsarPath -Parent) -Parent
  $exe = Join-Path $root "ChatGPT.exe"
  if (-not (Test-Path -LiteralPath $exe)) {
    $exe = Join-Path $root "Codex.exe"
  }
  if (Test-Path -LiteralPath $exe) {
    $vi = (Get-Item -LiteralPath $exe).VersionInfo
    if ($vi.ProductVersion) { return $vi.ProductVersion }
    if ($vi.FileVersion) { return $vi.FileVersion }
  }
  return $null
}

function Test-IsAdmin {
  return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Read-TextBytes {
  param([string]$Path)
  return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::GetEncoding(28591))
}

function Write-TextBytes {
  param([string]$Path, [string]$Content)
  [System.IO.File]::WriteAllBytes($Path, [System.Text.Encoding]::GetEncoding(28591).GetBytes($Content))
}

function Count-Occurrences {
  param([string]$Text, [string]$Needle)
  if ([string]::IsNullOrEmpty($Needle)) { return 0 }
  $count = 0
  $idx = 0
  while (($idx = $Text.IndexOf($Needle, $idx, [System.StringComparison]::Ordinal)) -ge 0) {
    $count++
    $idx += $Needle.Length
  }
  return $count
}