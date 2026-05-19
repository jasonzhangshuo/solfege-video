#!/bin/bash
# setup.sh — solfege-video skill 一键安装脚本
# 支持 macOS (Homebrew) + Python 虚拟环境
# Windows 用户请运行：powershell -ExecutionPolicy Bypass -File setup-windows.ps1
# 用法：bash setup.sh

set -e
SKILL_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "=== solfege-video skill 安装 ==="
echo "目录: $SKILL_DIR"

# ─── 检测系统 ───────────────────────────────────────────────────────────────
if [[ "$OSTYPE" != "darwin"* ]]; then
  echo "⚠️  此脚本仅支持 macOS"
  echo "   Windows 用户请运行：powershell -ExecutionPolicy Bypass -File \"$SKILL_DIR/setup-windows.ps1\""
  echo "   Linux 用户请参考 README.md 手动安装"
  exit 1
fi

# ─── Homebrew ────────────────────────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  echo "❌ 未找到 Homebrew，请先安装：https://brew.sh"
  exit 1
fi
echo "✅ Homebrew 已安装"

# ─── 系统依赖 ────────────────────────────────────────────────────────────────
echo ""
echo "--- 安装系统依赖 ---"

install_if_missing() {
  local cmd="$1"
  local pkg="${2:-$1}"
  if ! command -v "$cmd" &>/dev/null; then
    echo "  安装 $pkg ..."
    brew install "$pkg"
  else
    echo "  ✅ $cmd 已安装（$(command -v "$cmd")）"
  fi
}

install_if_missing ffmpeg
install_if_missing lilypond
install_if_missing fluidsynth fluid-synth

# ─── Python 虚拟环境 ─────────────────────────────────────────────────────────
echo ""
echo "--- Python 虚拟环境 ---"

VENV_DIR="$SKILL_DIR/.venv"
if [[ ! -d "$VENV_DIR" ]]; then
  echo "  创建虚拟环境 $VENV_DIR ..."
  python3 -m venv "$VENV_DIR"
fi
echo "  激活虚拟环境 ..."
source "$VENV_DIR/bin/activate"

echo "  安装 Python 依赖 ..."
pip install --quiet --upgrade pip
pip install --quiet numpy scipy Pillow mido playwright music21

echo "  安装 Playwright Chromium ..."
playwright install chromium

echo "  ✅ Python 依赖安装完成"

# ─── SF2 音色库检测 ──────────────────────────────────────────────────────────
echo ""
echo "--- 检查 FluidSynth SF2 音色库 ---"

SF2_PATHS=(
  "/usr/share/sounds/sf2/FluidR3_GM.sf2"
  "/opt/homebrew/share/sounds/sf2/FluidR3_GM.sf2"
  "/usr/local/share/sounds/sf2/FluidR3_GM.sf2"
  "$HOME/Library/Audio/Sounds/Banks/FluidR3_GM.sf2"
)

SF2_FOUND=""
for p in "${SF2_PATHS[@]}"; do
  if [[ -f "$p" ]]; then
    SF2_FOUND="$p"
    break
  fi
done

if [[ -n "$SF2_FOUND" ]]; then
  echo "  ✅ 找到 SF2 音色库: $SF2_FOUND"
else
  echo "  ⚠️  未找到 FluidR3_GM.sf2，尝试从 fluid-synth 安装..."
  BREW_SF2=$(find /opt/homebrew /usr/local -name "*.sf2" 2>/dev/null | head -1)
  if [[ -n "$BREW_SF2" ]]; then
    echo "  ✅ 找到 Homebrew SF2: $BREW_SF2"
  else
    echo "  ℹ️  请手动下载 FluidR3_GM.sf2 并放到以下路径之一："
    for p in "${SF2_PATHS[@]}"; do echo "       $p"; done
    echo "  下载地址：https://keymusician01.s3.amazonaws.com/FluidR3_GM.zip"
  fi
fi

# ─── 冒烟测试 ────────────────────────────────────────────────────────────────
echo ""
echo "--- 冒烟测试 ---"
python3 -c "
import numpy, scipy, PIL, mido
from playwright.sync_api import sync_playwright
print('  ✅ Python 依赖全部可用')
"

# 检测 MIDI 转换能力
echo ""
echo "--- 检测 MIDI 转换能力 ---"
MSCORE=$(find /Applications -name "mscore" -type f 2>/dev/null | head -1)
if [[ -n "$MSCORE" ]]; then
  echo "  ✅ MuseScore 已安装（推荐）: $MSCORE"
else
  echo "  ℹ️  MuseScore 未安装（可选，用于 MIDI→MusicXML 高质量转换）"
  echo "     下载：https://musescore.org/download"
fi

python3 -c "import music21; print('  ✅ music21 已安装（MIDI 转换备用方案）')" 2>/dev/null || \
  echo "  ℹ️  music21 未安装（pip install music21）"

# ─── 注册 Skill 到 Cursor / Codex ───────────────────────────────────────────
echo ""
echo "--- 注册 Skill ---"

_register_to() {
  local skills_dir="$1"
  local tool_name="$2"
  local target="$skills_dir/solfege-video"

  # 如果当前目录就是目标路径，无需创建符号链接
  local real_skill
  real_skill="$(cd "$SKILL_DIR" && pwd -P 2>/dev/null || echo "$SKILL_DIR")"
  local real_target
  real_target="$(cd "$target" 2>/dev/null && pwd -P || echo "$target")"
  if [[ "$real_skill" == "$real_target" ]]; then
    echo "  ✅ $tool_name：已就位（$target）"
    return
  fi

  mkdir -p "$skills_dir" 2>/dev/null || true

  if [[ -L "$target" ]]; then
    echo "  ✅ $tool_name：符号链接已存在（$target）"
  elif [[ -d "$target" ]]; then
    echo "  ✅ $tool_name：目录已存在（$target）"
  else
    ln -s "$SKILL_DIR" "$target"
    echo "  ✅ $tool_name：注册成功 → $target"
  fi
}

_register_to "$HOME/.cursor/skills" "Cursor"
_register_to "$HOME/.codex/skills"  "Codex"

# ─── 完成 ────────────────────────────────────────────────────────────────────
echo ""
echo "================================================"
echo " ✅  安装完成！重启 Cursor / Codex 即可使用"
echo "================================================"
echo ""
echo "💬 直接在 Cursor 对话框说："
echo "   「把这个谱子做成视频」"
echo "   「把 欢乐颂.musicxml 生成 MP4」"
echo "   「生成横版 1920×1080 视频」"
echo ""
echo "📖 完整用法见 README.md"
echo "   虚拟环境：source $VENV_DIR/bin/activate"
