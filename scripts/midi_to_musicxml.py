#!/usr/bin/env python3
"""
midi_to_musicxml.py — MIDI 转 MusicXML 转换工具

优先级：
  1. MuseScore CLI（mscore / MuseScore4 / musescore3）— 转换质量最高
  2. music21 库 — 纯 Python，无需额外软件

用法：
  python midi_to_musicxml.py input.mid --output output.musicxml
  python midi_to_musicxml.py input.mid --method musescore
  python midi_to_musicxml.py input.mid --method music21
  python midi_to_musicxml.py input.mid  # 自动选择最佳方式
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


def find_musescore_bin() -> str | None:
    """查找系统中的 MuseScore 命令行工具"""
    candidates = [
        "mscore",
        "musescore",
        "MuseScore4",
        "MuseScore3",
        "musescore4",
        "musescore3",
    ]

    if sys.platform == "darwin":
        mac_paths = [
            "/Applications/MuseScore 4.app/Contents/MacOS/mscore",
            "/Applications/MuseScore 3.app/Contents/MacOS/mscore",
            "/Applications/MuseScore4.app/Contents/MacOS/mscore",
            "/Applications/MuseScore3.app/Contents/MacOS/mscore",
        ]
        candidates = mac_paths + candidates
    elif sys.platform == "win32":
        win_paths = [
            r"C:\Program Files\MuseScore 4\bin\MuseScore4.exe",
            r"C:\Program Files\MuseScore 3\bin\MuseScore3.exe",
            r"C:\Program Files (x86)\MuseScore 4\bin\MuseScore4.exe",
            r"C:\Program Files (x86)\MuseScore 3\bin\MuseScore3.exe",
        ]
        candidates = win_paths + candidates

    for candidate in candidates:
        if os.path.isabs(candidate):
            if os.path.exists(candidate):
                return candidate
        else:
            found = shutil.which(candidate)
            if found:
                return found

    return None


def convert_with_musescore(midi_path: str, output_path: str) -> bool:
    """使用 MuseScore CLI 转换 MIDI → MusicXML"""
    mscore_bin = find_musescore_bin()
    if not mscore_bin:
        print("⚠️  未找到 MuseScore 命令行工具，跳过此方式", file=sys.stderr)
        return False

    print(f"🎼 使用 MuseScore: {mscore_bin}")

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_output = os.path.join(tmpdir, "output.musicxml")
        cmd = [mscore_bin, "-o", tmp_output, midi_path]

        try:
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=60,
            )
            if result.returncode == 0 and os.path.exists(tmp_output):
                shutil.copy(tmp_output, output_path)
                print(f"✅ MuseScore 转换成功: {output_path}")
                return True
            else:
                print(f"❌ MuseScore 转换失败: {result.stderr[:300]}", file=sys.stderr)
                return False
        except subprocess.TimeoutExpired:
            print("❌ MuseScore 超时（60s）", file=sys.stderr)
            return False
        except Exception as e:
            print(f"❌ MuseScore 异常: {e}", file=sys.stderr)
            return False


def convert_with_music21(midi_path: str, output_path: str) -> bool:
    """使用 music21 库转换 MIDI → MusicXML"""
    try:
        import music21
    except ImportError:
        print("⚠️  music21 未安装，请运行: pip install music21", file=sys.stderr)
        return False

    print("🎼 使用 music21 库转换...")

    try:
        from music21 import converter

        score = converter.parse(midi_path)
        score.write("musicxml", fp=output_path)

        if os.path.exists(output_path):
            print(f"✅ music21 转换成功: {output_path}")
            return True
        else:
            print("❌ music21 转换失败：输出文件不存在", file=sys.stderr)
            return False

    except Exception as e:
        print(f"❌ music21 转换异常: {e}", file=sys.stderr)
        return False


def main():
    parser = argparse.ArgumentParser(
        description="MIDI → MusicXML 转换工具",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
示例：
  python midi_to_musicxml.py 欢乐颂.mid
  python midi_to_musicxml.py 欢乐颂.mid --output 欢乐颂.musicxml
  python midi_to_musicxml.py 欢乐颂.mid --method musescore
  python midi_to_musicxml.py 欢乐颂.mid --method music21
        """,
    )
    parser.add_argument("midi_file", help="输入 MIDI 文件路径")
    parser.add_argument(
        "--output",
        "-o",
        default=None,
        help="输出 MusicXML 文件路径（默认：同名 .musicxml）",
    )
    parser.add_argument(
        "--method",
        choices=["auto", "musescore", "music21"],
        default="auto",
        help="转换方式（默认：auto，优先 musescore）",
    )
    args = parser.parse_args()

    midi_path = os.path.abspath(args.midi_file)
    if not os.path.exists(midi_path):
        print(f"❌ 文件不存在: {midi_path}", file=sys.stderr)
        sys.exit(1)

    if args.output:
        output_path = os.path.abspath(args.output)
    else:
        stem = Path(midi_path).stem
        output_path = os.path.join(os.path.dirname(midi_path), stem + ".musicxml")

    os.makedirs(os.path.dirname(output_path) or ".", exist_ok=True)

    print(f"📂 输入: {midi_path}")
    print(f"📂 输出: {output_path}")
    print(f"🔧 方式: {args.method}")
    print()

    success = False

    if args.method == "musescore":
        success = convert_with_musescore(midi_path, output_path)
        if not success:
            print("\n💡 提示：安装 MuseScore 后重试，或改用 --method music21", file=sys.stderr)

    elif args.method == "music21":
        success = convert_with_music21(midi_path, output_path)
        if not success:
            print("\n💡 提示：pip install music21", file=sys.stderr)

    else:  # auto
        print("🔍 自动选择最佳转换方式...")
        print()

        # 先尝试 MuseScore（质量最高）
        success = convert_with_musescore(midi_path, output_path)

        # 降级到 music21
        if not success:
            print("\n⬇️  降级到 music21...")
            success = convert_with_music21(midi_path, output_path)

        if not success:
            print("\n❌ 所有方式均失败", file=sys.stderr)
            print("💡 解决方案：", file=sys.stderr)
            print("  1. 安装 MuseScore：https://musescore.org/download", file=sys.stderr)
            print("  2. 或安装 music21：pip install music21", file=sys.stderr)

    if success:
        size_kb = os.path.getsize(output_path) / 1024
        print(f"\n✅ 转换完成！文件大小: {size_kb:.1f} KB")
        print(f"📁 路径: {output_path}")
        print("\n下一步：运行以下命令生成视频：")
        print(f"  python generate_phone_video.py --musicxml \"{output_path}\"")
        sys.exit(0)
    else:
        sys.exit(1)


if __name__ == "__main__":
    main()
