---
name: solfege-video
description: "简谱视频生成：完整工作流包括从 MuseScore 网站下载乐谱（Tampermonkey + dl-librescore）、MIDI 转 MusicXML，以及自动生成手机竖版 MP4（1080×1920）或横版 MP4（1920×1080）。动态简谱高亮 + FluidSynth 钢琴音色，严格音画同步。触发场景：「把谱子做成视频」「MusicXML 转视频」「MIDI 转 MusicXML」「MuseScore 下载」「生成视唱视频」「做节奏练习视频」「横版视频」。支持 macOS 和 Windows。"
---

# Solfege Video Generator — 简谱练习视频生成

把 MuseScore 乐谱（或 MusicXML / MIDI 文件）自动生成 **竖版 / 横版 MP4 视频**。

- 🎼 LilyPond 专业简谱排版
- 🎹 FluidSynth 钢琴音色（高质量 SF2 采样）
- 🎯 动态橙色高亮光标，与音频严格同步
- 📱 竖版 1080×1920 / 横版 1920×1080，可选
- 💻 支持 macOS 和 Windows

---

## 使用场景

| 场景 | 流程 |
|---|---|
| MuseScore 网站下载 MusicXML → 生成视频 | **流程 A（推荐）** |
| 已有 MusicXML 文件 → 生成视频 | **流程 A** |
| 只有 MIDI 文件 → 先转 MusicXML → 生成视频 | **流程 D + 流程 A** |
| 手写文字简谱 → 视唱/节奏练习视频 | **流程 B** |

---

## 前置准备：从 MuseScore 下载乐谱

> 已有 MusicXML 文件则跳过此步骤。

### 安装 Tampermonkey + dl-librescore

1. **安装 Chrome 浏览器**（若未安装）
   - 下载：https://www.google.com/chrome/
   - ⚠️ 必须用 Chrome/Edge/Firefox，Safari 不支持 Tampermonkey

2. **安装 Tampermonkey 扩展**
   - Chrome：https://chromewebstore.google.com/detail/dhdgffkkebhmkfjojejmpbldmpobfkfo
   - Edge：https://microsoftedge.microsoft.com/addons/detail/tampermonkey/iikmkjmpaadaobahmlepeloendndfphd
   - Firefox：https://addons.mozilla.org/en-US/firefox/addon/tampermonkey/
   - 安装后点击 Chrome 右上角拼图图标 → 固定 Tampermonkey

3. **安装 dl-librescore 脚本**
   - 访问：https://github.com/LibreScore/dl-librescore
   - 点击页面 README 里的安装按钮（Tampermonkey 会自动弹出确认框）
   - 或直接访问：`https://github.com/LibreScore/dl-librescore/releases/latest/download/dl-librescore.user.js`
   - 点击「安装」完成

4. **下载 MusicXML**
   - 打开任意 MuseScore 曲谱页（如 https://musescore.com/scores/xxxxxx）
   - 页面上会出现 **DL** 下载按钮
   - 选择 **MusicXML** 格式下载（推荐；比 MIDI 更准确）
   - 如果只有 MIDI 格式，下载后走**流程 D**转换

---

## 依赖安装

### macOS（一键安装）

```bash
bash {baseDir}/setup.sh
```

安装内容：Homebrew（若缺失）、Python 3.11、ffmpeg、lilypond、fluidsynth、Python 依赖（numpy/Pillow/mido/music21/playwright）、Chromium。

### Windows（管理员 PowerShell）

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
& "{baseDir}\setup-windows.ps1"
```

> ⚠️ Windows 注意：
> - 需要 Windows 10 1709+ 或 Windows 11（winget 依赖）
> - LilyPond 安装后需**手动**加入 PATH：https://lilypond.org/download.html
> - FluidSynth SF2 音色库位置：`C:\soundfonts\FluidR3_GM.sf2`
>   下载：https://keymusician01.s3.amazonaws.com/FluidR3_GM.zip

---

## 流程 A：MusicXML → MP4（主流程）

### 一步生成竖版视频（推荐）

```bash
# macOS / Linux
{baseDir}/.venv/bin/python {baseDir}/scripts/generate_phone_video.py \
  --musicxml "{musicxml文件路径}" \
  --title "{曲目名称}" \
  --composer "{作曲者}" \
  --output "{输出路径}.mp4"
```

```powershell
# Windows
& "{baseDir}\.venv\Scripts\python.exe" "{baseDir}\scripts\generate_phone_video.py" `
  --musicxml "{musicxml文件路径}" `
  --title "{曲目名称}" `
  --composer "{作曲者}" `
  --output "{输出路径}.mp4"
```

### 生成横版视频（1920×1080）

在命令末尾加 `--landscape`：

```bash
# macOS / Linux
{baseDir}/.venv/bin/python {baseDir}/scripts/generate_phone_video.py \
  --musicxml "{musicxml文件路径}" \
  --title "{曲目名称}" \
  --landscape \
  --output "{输出路径}_横版.mp4"
```

```powershell
# Windows
& "{baseDir}\.venv\Scripts\python.exe" "{baseDir}\scripts\generate_phone_video.py" `
  --musicxml "{musicxml文件路径}" `
  --title "{曲目名称}" `
  --landscape `
  --output "{输出路径}_横版.mp4"
```

### 参数说明

| 参数 | 默认值 | 说明 |
|---|---|---|
| `--musicxml` | 必填 | MusicXML 文件路径 |
| `--title` | 练习曲 | 视频标题 |
| `--composer` | （空） | 作曲者名 |
| `--bpm` | 0（自动） | 覆盖 BPM |
| `--landscape` | 关 | 加上此参数切换为横版 1920×1080 |
| `--scroll-frames` | 3 | 音符间过渡帧数（越大越平滑） |
| `--output` | output.mp4 | 输出文件路径 |

### 内部流程

脚本自动完成以下步骤：
1. 解析 MusicXML → 提取主旋律、调号、BPM
2. LilyPond 排版 → 专业简谱 SVG
3. FluidSynth 渲染每个音符 → base64 嵌入 HTML
4. Playwright 无头浏览器逐音符截图（竖版 1080×1920 / 横版 1920×1080）
5. 音频采样按时序混合 → WAV
6. ffmpeg 合成截图序列 + 音频 → MP4

---

## 流程 D：MIDI → MusicXML（仅当只有 MIDI 时）

```bash
# macOS / Linux（自动选最佳方式）
{baseDir}/.venv/bin/python {baseDir}/scripts/midi_to_musicxml.py \
  "{midi文件路径}" \
  --output "{输出路径}.musicxml"
```

```powershell
# Windows
& "{baseDir}\.venv\Scripts\python.exe" "{baseDir}\scripts\midi_to_musicxml.py" `
  "{midi文件路径}" --output "{输出路径}.musicxml"
```

转换成功后，用**流程 A** 生成视频。

---

## 流程 B：notation 文本 → 视唱/节奏练习视频

直接用文字简谱生成练习视频，不需要 MusicXML。

### 简谱格式

```
时值：1（四分）  1=（二分）  1==（全音符）  /1（八分）  //1（十六分）  1.（附点）  0（休止）
八度：^1（高八度）  ,1（低八度）
升号：#4（升fa）
小节线：|（仅视觉分隔）
```

### 生成命令

```bash
# 音高练习（macOS / Linux）
{baseDir}/.venv/bin/python {baseDir}/scripts/generate_solfege_video.py \
  --notation "1 2 3 4 | 5 4 3 2 | 1=" \
  --bpm 60 --key C --repeat 1 \
  --title "今日视唱第1条" \
  --output /tmp/practice_01.mp4

# 节奏练习
{baseDir}/.venv/bin/python {baseDir}/scripts/generate_solfege_video.py \
  --notation "1 /1 /1 1 | 1 /1 /1 1=" \
  --bpm 80 --mode rhythm \
  --title "节奏练习" \
  --output /tmp/rhythm_01.mp4
```

---

## 错误处理

| 错误现象 | 原因 | 处理方式 |
|---|---|---|
| `LilyPond 未生成 SVG` | lilypond 未安装 | macOS: `brew install lilypond`；Windows: 安装后加入 PATH |
| `FluidSynth 采样失败` | fluidsynth 未安装或缺 SF2 | macOS: `brew install fluid-synth`；Windows: 手动下载 SF2 |
| Playwright 截图全黑 | chromium 未安装 | `{baseDir}/.venv/bin/playwright install chromium` |
| `ffmpeg 合成失败` | ffmpeg 未安装 | macOS: `brew install ffmpeg`；Windows: `winget install Gyan.FFmpeg` |
| `import numpy/PIL` 报错 | Python 依赖缺失 | 重新运行 `setup.sh`（macOS）或 `setup-windows.ps1`（Windows） |
| MIDI 转换失败 | MuseScore + music21 均未安装 | 安装 MuseScore 或 `pip install music21` |
| Windows 路径含中文乱码 | ffmpeg/LilyPond 路径问题 | 把 skill 放在纯英文路径下（如 `C:\skills\solfege-video`） |
| 视频宽高比不对 | 未加 `--landscape` | 竖版默认 1080×1920；横版加 `--landscape` 切换 1920×1080 |
