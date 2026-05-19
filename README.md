# 🎵 Solfege Video Skill — 简谱练习视频生成器

将 MusicXML 乐谱自动转换为 **1080×1920 手机竖版 MP4** 或 **1920×1080 横版 MP4**，支持动态简谱高亮、FluidSynth 钢琴音色伴奏。

**完整工作流：**
```
MuseScore 网站 → [Tampermonkey + dl-librescore] → MusicXML/MIDI
                                                        ↓
                                              [midi_to_musicxml.py (可选)]
                                                        ↓
                            直接在 Cursor 说「把这个谱子做成视频」→ MP4
```

---

## 📋 目录

- [⚡ 快速安装（推荐）](#-快速安装推荐)
- [第一步：获取乐谱文件](#第一步获取乐谱文件)
- [第二步：安装 Skill 环境](#第二步安装-skill-环境)
- [第三步：生成视频](#第三步生成视频)
- [🔄 版本更新（GitHub）](#-版本更新github)
- [常见问题](#常见问题)

---

## ⚡ 快速安装（推荐）

> 适用于无编程基础的同事，解压后运行一个脚本即可完成全部安装。

### 第一次安装

**1. 下载 ZIP 包**

从以下任意渠道获取 `solfege-video.zip`：
- GitHub Release 页面（推荐，可自动更新）：`https://github.com/<你的账号>/solfege-video/releases`
- 同事直接发的 ZIP 文件

**2. 解压到 Cursor skills 目录**

```
macOS：   解压到 ~/.cursor/skills/
           → 解压后路径应为 ~/.cursor/skills/solfege-video/

Windows：  解压到 %USERPROFILE%\.cursor\skills\
           → 解压后路径应为 %USERPROFILE%\.cursor\skills\solfege-video\
```

> **macOS 操作示例：**
> ```bash
> cd ~/.cursor/skills
> unzip ~/Downloads/solfege-video.zip
> ```

> **Windows 操作示例（PowerShell）：**
> ```powershell
> Expand-Archive "$env:USERPROFILE\Downloads\solfege-video.zip" "$env:USERPROFILE\.cursor\skills"
> ```

**3. 运行安装脚本**

macOS / Linux：
```bash
cd ~/.cursor/skills/solfege-video
bash setup.sh
```

Windows（以管理员身份打开 PowerShell）：
```powershell
cd $env:USERPROFILE\.cursor\skills\solfege-video
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup-windows.ps1
```

**4. 重启 Cursor，直接说话**

```
「把 欢乐颂.musicxml 做成视频」
「把这个谱子转成横版 MP4」
「MIDI 转 MusicXML」
```

---

## 第一步：获取乐谱文件

### 方法一：从 MuseScore.com 下载（推荐）

MuseScore.com 有海量免费曲谱，可用 **Tampermonkey + dl-librescore** 脚本一键下载 MusicXML 或 MIDI。

#### 1.1 安装 Chrome 浏览器

从 https://www.google.com/chrome 下载并安装。

#### 1.2 安装 Tampermonkey 扩展

前往 Chrome 应用商店搜索 **Tampermonkey** 并安装：
https://chrome.google.com/webstore/detail/tampermonkey/dhdgffkkebhmkfjojejmpbldmpobfkfo

安装后，Chrome 工具栏会出现 🐢 图标（浅色为未启用，深色为已启用）。

#### 1.3 安装 dl-librescore 脚本

打开以下链接，Tampermonkey 将自动弹出安装界面，点击「安装」：
```
https://github.com/LibreScore/dl-librescore/raw/main/dl-librescore.user.js
```

> 如果点击后没有弹出，请确认 Tampermonkey 扩展已启用，然后刷新页面重试。

#### 1.4 从 MuseScore.com 下载乐谱

1. 打开 https://musescore.com 搜索曲目（如「欢乐颂」）
2. 进入曲谱详情页，等待 3~5 秒
3. 页面底部会出现 dl-librescore 下载栏
4. 点击「MusicXML」下载（推荐），或「MIDI」

---

### 方法二：从本地 MuseScore 软件导出

在 MuseScore 4 中打开乐谱后，选择 **文件 → 导出 → MusicXML**。

---

### 方法三：只有 MIDI 文件

用以下命令将 MIDI 转为 MusicXML（需先完成第二步安装）：

```bash
# 激活虚拟环境后执行
python3 scripts/midi_to_musicxml.py 曲子.mid --output 曲子.musicxml

# 如安装了 MuseScore（效果更好）
python3 scripts/midi_to_musicxml.py 曲子.mid --method musescore
```

---

## 第二步：安装 Skill 环境

> 如果已按「快速安装」完成，可跳过此步。

### macOS（推荐）

```bash
bash setup.sh
```

脚本自动安装：ffmpeg、lilypond、fluidsynth（via Homebrew）+ Python 依赖。

### Windows

```powershell
# 以管理员身份运行 PowerShell
powershell -ExecutionPolicy Bypass -File setup-windows.ps1
```

脚本自动安装：ffmpeg、Python（via winget）+ Python 依赖。

**Windows 需手动安装**（winget 暂不支持这些包）：

| 软件 | 下载地址 | 说明 |
|------|---------|------|
| LilyPond | https://lilypond.org/download.html | 乐谱渲染，选 Windows 版 |
| FluidSynth | https://github.com/FluidSynth/fluidsynth/releases | 合成音频，下载 fluidsynth-x.x.x-win10-x64.zip |
| FluidR3_GM.sf2 | https://keymusician01.s3.amazonaws.com/FluidR3_GM.zip | 钢琴音色库 |
| MuseScore 4（可选） | https://musescore.org/download | 用于高质量 MIDI→MusicXML |

安装 LilyPond 和 FluidSynth 后，将其 `bin` 目录添加到系统 PATH。

SF2 文件建议放到：`C:\soundfonts\FluidR3_GM.sf2`

---

## 第三步：生成视频

### 激活虚拟环境

```bash
# macOS / Linux
source .venv/bin/activate

# Windows PowerShell
.venv\Scripts\Activate.ps1
```

### 从 MusicXML 生成手机竖版视频

```bash
python3 scripts/generate_phone_video.py \
  --musicxml 欢乐颂.musicxml \
  --title "欢乐颂" \
  --output 欢乐颂.mp4
```

**常用参数：**

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `--musicxml` | 输入 MusicXML 文件路径 | 必填 |
| `--title` | 视频标题（显示在视频顶部） | 文件名 |
| `--output` | 输出 MP4 路径 | `output.mp4` |
| `--tempo` | 速度（BPM） | 从乐谱读取 |
| `--sf2` | SF2 音色文件路径 | 自动检测 |
| `--landscape` | 横版 1920×1080（默认竖版 1080×1920） | 关闭 |

### 生成横版视频（16:9）

```bash
python3 scripts/generate_phone_video.py \
  --musicxml 曲子.musicxml \
  --landscape \
  --output 曲子_横版.mp4
```

### 从 notation 文本生成练习视频

```bash
# 视唱练习（do re mi 唱名）
python3 scripts/generate_solfege_video.py \
  --notation "1 2 3 4 | 5 - - - |" \
  --title "视唱练习" \
  --output 练习.mp4

# 节奏练习
python3 scripts/generate_solfege_video.py \
  --notation "♩ ♩ ♪♪ ♩ |" \
  --title "节奏练习" \
  --mode rhythm \
  --output 节奏.mp4
```

---

## 🔄 版本更新（GitHub）

本 Skill 托管在 GitHub，方便迭代更新。

### 获取最新版本

**方式 A：下载新 ZIP 包**

前往 GitHub Release 页面下载最新版：
```
https://github.com/<你的账号>/solfege-video/releases
```
解压覆盖到原安装目录，重新运行 `setup.sh` 即可。

**方式 B：git pull 更新（推荐开发者）**

如果你是通过 `git clone` 安装的：
```bash
cd ~/.cursor/skills/solfege-video
git pull
bash setup.sh   # 更新依赖（如有变化）
```

### 开发者贡献 / 本地迭代

```bash
# 克隆仓库
git clone https://github.com/<你的账号>/solfege-video.git ~/.cursor/skills/solfege-video

# 安装依赖
bash setup.sh

# 修改脚本后，直接在 Cursor 测试
# 提交更改
git add .
git commit -m "feat: 描述你的修改"
git push
```

### 打包新版 ZIP 供分发

```bash
cd ~/.cursor/skills
zip -r solfege-video.zip solfege-video \
  --exclude "solfege-video/.venv/*" \
  --exclude "solfege-video/output/*" \
  --exclude "solfege-video/.git/*"
```

---

## 常见问题

### Q: LilyPond 安装后找不到命令

**macOS**：
```bash
export PATH="/Applications/LilyPond.app/Contents/Resources/bin:$PATH"
echo 'export PATH="/Applications/LilyPond.app/Contents/Resources/bin:$PATH"' >> ~/.zshrc
```

**Windows**：将 `C:\Program Files (x86)\LilyPond\usr\bin` 加入系统 PATH。

---

### Q: FluidSynth 找不到 SF2 文件

将 `FluidR3_GM.sf2` 放到以下任意位置，或通过 `--sf2` 参数指定：

- macOS：`/usr/local/share/sounds/sf2/FluidR3_GM.sf2`
- Windows：`C:\soundfonts\FluidR3_GM.sf2`

---

### Q: MuseScore.com 页面没出现 dl-librescore 按钮

1. 确认 Tampermonkey 已启用（浏览器工具栏图标应显示绿色数字）
2. 刷新 MuseScore 页面并等待 3~5 秒
3. 确认 dl-librescore 脚本已启用（Tampermonkey 管理界面 → 脚本列表）
4. 某些曲子可能无法下载（版权保护），尝试其他版本

---

### Q: MIDI 转 MusicXML 效果不理想

优先使用 MuseScore 客户端转换（质量最高）：

```bash
python3 scripts/midi_to_musicxml.py 曲子.mid --method musescore
```

在 MuseScore 中手动调整音符，再导出 MusicXML。

---

### Q: Windows 上 LilyPond/FluidSynth 报错

确保已将软件的 `bin` 目录加入 PATH，重启终端后重试。可以用 `where lilypond` 和 `where fluidsynth` 验证是否生效。

---

## 依赖版本

| 工具/库 | 版本要求 | 用途 |
|---------|---------|------|
| Python | ≥ 3.9 | 运行脚本 |
| ffmpeg | ≥ 5.0 | 视频合成 |
| lilypond | ≥ 2.24 | 乐谱渲染 |
| fluidsynth | ≥ 2.3 | MIDI 音频合成 |
| numpy | 任意 | 数组处理 |
| scipy | 任意 | 音频处理 |
| Pillow | ≥ 9.0 | 图像处理 |
| mido | ≥ 1.3 | MIDI 解析 |
| playwright | ≥ 1.30 | Chromium 自动化 |
| music21 | ≥ 8.0 | MIDI→MusicXML 转换 |
