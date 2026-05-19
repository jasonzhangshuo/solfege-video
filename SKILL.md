---
name: solfege-video
description: "简谱视频生成：完整工作流包括从 MuseScore.com 网站下载 MIDI（需 Tampermonkey + dl-librescore）→ MIDI 转 MusicXML → 自动生成手机竖版 MP4（1080×1920）或横版 MP4（1920×1080）。动态简谱高亮 + FluidSynth 钢琴音色，严格音画同步。触发场景：「把谱子做成视频」「MusicXML 转视频」「MIDI 转 MusicXML」「MuseScore 下载」「生成视唱视频」「做节奏练习视频」「横版视频」。支持 macOS 和 Windows。"
---

# Solfege Video Generator — 简谱练习视频生成

把 MuseScore 乐谱（或 MusicXML / MIDI 文件）自动生成 **竖版 / 横版 MP4 视频**。

- 🎼 LilyPond 专业简谱排版
- 🎹 FluidSynth 钢琴音色（高质量 SF2 采样）
- 🎯 动态橙色高亮光标，与音频严格同步
- 📱 竖版 1080×1920 / 横版 1920×1080，可选
- 💻 支持 macOS 和 Windows

---

## 🚦 主动引导（Agent 必须首先执行此节）

> **每次收到视频生成相关请求，先执行 Step 0，再调用任何命令。**

### Step 0：确认来源，按路径引导

收到「生成视频」「把谱子做成 MP4」等请求后，**先问**：

> 「你的乐谱文件从哪里来？
> 1. MuseScore.com 网站（需安装插件辅助下载）
> 2. 已有本地 MusicXML 文件（可直接生成视频）
> 3. 已有本地 MIDI 文件（先转 MusicXML，再生成视频）
> 4. 直接输入文字简谱（不需要文件）
> 请回复 1/2/3/4，或直接把文件路径告诉我。」

---

### 来源 1：MuseScore.com（按顺序引导，不要跳步）

> ⚠️ **重要事实**：MuseScore.com 通过 dl-librescore 只能下载 **MIDI**，无法下载 MusicXML。  
> 下载后必须先用**流程 D**转换成 MusicXML，再生成视频。

**Step 1-A：确认 Chrome/Edge 已安装**

问用户：「你有没有安装 Chrome 或 Edge 浏览器？（Safari 不支持）」

- 没有 Chrome → 引导下载：https://www.google.com/chrome/
- 没有 Edge → 引导下载：https://www.microsoft.com/edge

**Step 1-B：确认 Tampermonkey 已安装**

问用户：「在 Chrome 地址栏右边的工具栏，有没有看到一个**猴子图标（🐵）**？」

- 没有 → 引导安装：
  - Chrome：https://chromewebstore.google.com/detail/dhdgffkkebhmkfjojejmpbldmpobfkfo
  - Edge：https://microsoftedge.microsoft.com/addons/detail/tampermonkey/iikmkjmpaadaobahmlepeloendndfphd
  - Firefox：https://addons.mozilla.org/en-US/firefox/addon/tampermonkey/
  - 操作：打开链接 → 点「添加到 Chrome」→ 点「添加扩展程序」→ 完成后工具栏出现猴子图标

**Step 1-C：确认 dl-librescore 已安装**

问用户：「打开这个测试页面，页面上有没有出现 **DL** 按钮？  
👉 https://musescore.com/official_scores/5468453」

- 没有 DL 按钮 → 引导安装 dl-librescore：
  1. 在 Chrome 地址栏粘贴：`https://github.com/LibreScore/dl-librescore/releases/latest/download/dl-librescore.user.js`
  2. 按 Enter → Tampermonkey 弹出安装确认框
  3. 点「安装」→ 刷新 MuseScore 页面 → 应看到 DL 按钮
  - 若没弹出 → 点 Tampermonkey 图标 → 检查是否启用

**Step 1-D：下载 MIDI**

告知用户操作步骤：
1. 打开要下载的 MuseScore.com 曲谱页（如 https://musescore.com/scores/xxxxxx）
2. 点击页面上出现的 **DL** 按钮
3. 选择 **MIDI** 格式（⚠️ 不要选 PDF/MP3，注意：没有 MusicXML 选项）
4. 记下文件保存路径，告诉我

**Step 1-E：MIDI → MusicXML（必须步骤）**

拿到 MIDI 路径后，执行**流程 D**转换，再用**流程 A**生成视频。

---

### 来源 2：本地 MusicXML

直接进入**流程 A**生成视频，无需任何插件。

### 来源 3：本地 MIDI

执行**流程 D**（MIDI → MusicXML），再进入**流程 A**。

### 来源 4：文字简谱

直接进入**流程 B**，无需文件。

---

## 使用场景（速查表）

| 来源 | 路径 | 需要 Tampermonkey？ |
|---|---|---|
| MuseScore.com 网站 | 流程 D（MIDI→MusicXML）→ 流程 A | ✅ 必须 |
| 已有 MusicXML 文件 | 流程 A | ❌ 不需要 |
| 已有 MIDI 文件 | 流程 D → 流程 A | ❌ 不需要 |
| 文字简谱 | 流程 B | ❌ 不需要 |

---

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
