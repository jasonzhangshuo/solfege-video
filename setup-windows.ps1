# setup-windows.ps1 — solfege-video skill Windows 一键安装脚本
# 用法：powershell -ExecutionPolicy Bypass -File setup-windows.ps1
# 需要：Windows 10/11 + winget（默认已内置）

$ErrorActionPreference = "Stop"
$SkillDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "=== solfege-video skill Windows 安装 ===" -ForegroundColor Cyan
Write-Host "目录: $SkillDir"

# ─── 检查 winget ─────────────────────────────────────────────────────────────
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "❌ 未找到 winget，请先安装 App Installer" -ForegroundColor Red
    Write-Host "   访问：https://apps.microsoft.com/store/detail/app-installer/9NBLGGH4NNS1"
    exit 1
}
Write-Host "✅ winget 已安装" -ForegroundColor Green

# ─── 安装系统依赖 ─────────────────────────────────────────────────────────────
Write-Host "`n--- 安装系统依赖 ---" -ForegroundColor Yellow

function Install-IfMissing {
    param ($Cmd, $WingetId, $Name)
    if (-not (Get-Command $Cmd -ErrorAction SilentlyContinue)) {
        Write-Host "  安装 $Name ..."
        winget install --id $WingetId --silent --accept-package-agreements --accept-source-agreements
    } else {
        Write-Host "  ✅ $Name 已安装" -ForegroundColor Green
    }
}

Install-IfMissing "ffmpeg" "Gyan.FFmpeg" "FFmpeg"
Install-IfMissing "python3" "Python.Python.3.11" "Python 3.11"

Write-Host "`n  ⚠️  LilyPond 和 FluidSynth 需手动安装：" -ForegroundColor Yellow
Write-Host "     LilyPond:   https://lilypond.org/download.html"
Write-Host "     FluidSynth: https://github.com/FluidSynth/fluidsynth/releases"
Write-Host "     安装后请将其 bin 目录加入系统 PATH"
Write-Host ""

# ─── 刷新 PATH ───────────────────────────────────────────────────────────────
$env:PATH = [System.Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" +
            [System.Environment]::GetEnvironmentVariable("PATH", "User")

# ─── Python 虚拟环境 ─────────────────────────────────────────────────────────
Write-Host "`n--- Python 虚拟环境 ---" -ForegroundColor Yellow

$VenvDir = Join-Path $SkillDir ".venv"
if (-not (Test-Path $VenvDir)) {
    Write-Host "  创建虚拟环境 $VenvDir ..."
    python -m venv $VenvDir
}
Write-Host "  激活虚拟环境 ..."
$ActivateScript = Join-Path $VenvDir "Scripts\Activate.ps1"
& $ActivateScript

Write-Host "  安装 Python 依赖 ..."
pip install --quiet --upgrade pip
pip install --quiet numpy scipy Pillow mido playwright music21

Write-Host "  安装 Playwright Chromium ..."
playwright install chromium

Write-Host "  ✅ Python 依赖安装完成" -ForegroundColor Green

# ─── SF2 音色库检测 ──────────────────────────────────────────────────────────
Write-Host "`n--- 检查 SF2 音色库 ---" -ForegroundColor Yellow

$SF2Paths = @(
    "C:\soundfonts\FluidR3_GM.sf2",
    "$env:ProgramFiles\FluidSynth\share\sounds\sf2\FluidR3_GM.sf2",
    "$env:LOCALAPPDATA\FluidSynth\FluidR3_GM.sf2"
)

$Sf2Found = $null
foreach ($p in $SF2Paths) {
    if (Test-Path $p) { $Sf2Found = $p; break }
}

if ($Sf2Found) {
    Write-Host "  ✅ 找到 SF2 音色库: $Sf2Found" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  未找到 FluidR3_GM.sf2，请手动下载并放到以下路径之一：" -ForegroundColor Yellow
    foreach ($p in $SF2Paths) { Write-Host "       $p" }
    Write-Host "  下载地址：https://keymusician01.s3.amazonaws.com/FluidR3_GM.zip"
}

# ─── MuseScore 检测 ──────────────────────────────────────────────────────────
Write-Host "`n--- 检测 MuseScore (可选，用于 MIDI→MusicXML) ---" -ForegroundColor Yellow

$MsCorePaths = @(
    "${env:ProgramFiles}\MuseScore 4\bin\MuseScore4.exe",
    "${env:ProgramFiles(x86)}\MuseScore 4\bin\MuseScore4.exe",
    "${env:ProgramFiles}\MuseScore 3\bin\MuseScore3.exe",
    "${env:ProgramFiles(x86)}\MuseScore 3\bin\MuseScore3.exe"
)

$MsFound = $null
foreach ($p in $MsCorePaths) {
    if (Test-Path $p) { $MsFound = $p; break }
}

if ($MsFound) {
    Write-Host "  ✅ MuseScore 已安装（推荐）: $MsFound" -ForegroundColor Green
} else {
    Write-Host "  ℹ️  MuseScore 未安装（可选，用于高质量 MIDI→MusicXML 转换）"
    Write-Host "     下载：https://musescore.org/download"
    Write-Host "  ℹ️  music21（已安装）将作为备用转换方案"
}

# ─── 冒烟测试 ────────────────────────────────────────────────────────────────
Write-Host "`n--- 冒烟测试 ---" -ForegroundColor Yellow
python -c @"
import numpy, scipy, PIL, mido
from playwright.sync_api import sync_playwright
print('  [OK] Python 依赖全部可用')
"@

# ─── 注册 Skill 到 Cursor / Codex ────────────────────────────────────────────
Write-Host "`n--- 注册 Skill ---" -ForegroundColor Yellow

function Register-SkillTo {
    param (
        [string]$ToolName,
        [string]$SkillsDir
    )
    $Target = Join-Path $SkillsDir "solfege-video"

    # 如果当前目录就是目标路径，无需创建符号链接
    $RealSkill = (Resolve-Path $SkillDir -ErrorAction SilentlyContinue)?.Path
    $RealTarget = (Resolve-Path $Target -ErrorAction SilentlyContinue)?.Path
    if ($RealSkill -and $RealTarget -and ($RealSkill -eq $RealTarget)) {
        Write-Host "  ✅ ${ToolName}：已就位 ($Target)" -ForegroundColor Green
        return
    }

    if (-not (Test-Path $SkillsDir)) {
        New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
    }

    if (Test-Path $Target) {
        Write-Host "  ✅ ${ToolName}：目录已存在 ($Target)" -ForegroundColor Green
    } else {
        try {
            # 需要管理员权限才能创建目录符号链接；若失败则改用 Junction
            cmd /c mklink /J "$Target" "$SkillDir" | Out-Null
            Write-Host "  ✅ ${ToolName}：注册成功 → $Target" -ForegroundColor Green
        } catch {
            # 降级：直接复制目录（无需管理员权限）
            Copy-Item -Path $SkillDir -Destination $Target -Recurse -Force
            Write-Host "  ✅ ${ToolName}：已复制到 $Target（建议以管理员身份运行以使用符号链接）" -ForegroundColor Green
        }
    }
}

Register-SkillTo "Cursor" "$env:USERPROFILE\.cursor\skills"
Register-SkillTo "Codex"  "$env:USERPROFILE\.codex\skills"

# ─── 完成 ────────────────────────────────────────────────────────────────────
Write-Host "`n================================================" -ForegroundColor Cyan
Write-Host " ✅  安装完成！重启 Cursor / Codex 即可使用" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "💬 直接在 Cursor 对话框说："
Write-Host "   「把这个谱子做成视频」"
Write-Host "   「把 欢乐颂.musicxml 生成 MP4」"
Write-Host "   「生成横版 1920×1080 视频」"
Write-Host ""
Write-Host "📖 完整用法见 README.md"
Write-Host "   虚拟环境：$VenvDir\Scripts\Activate.ps1"
Write-Host ""
Write-Host "⚠️  还需手动完成的步骤：" -ForegroundColor Yellow
Write-Host "   - LilyPond 安装：https://lilypond.org/download.html"
Write-Host "   - FluidSynth 安装：https://github.com/FluidSynth/fluidsynth/releases"
Write-Host "   - SF2 音色库下载（见上方提示）"
Write-Host "   - Chrome 浏览器 + Tampermonkey + dl-librescore（见 README.md）"
