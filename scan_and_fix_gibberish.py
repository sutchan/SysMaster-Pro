#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
扫描工作区中的所有文件，识别并修复乱码内容
"""

import os
import chardet
import re
import datetime
from pathlib import Path

# 定义要排除的目录
EXCLUDE_DIRS = {
    '.git', 'build', 'dist', '.trae', 'test',
    '__pycache__', '.pytest_cache', '.vscode',
    'node_modules', '.npm', '.yarn',
    '.dart_tool', '.flutter-plugins'
}

# 定义要检查的文件类型
CHECK_EXTENSIONS = {
    '.dart', '.md', '.yaml', '.yml', '.json',
    '.txt', '.cpp', '.h', '.c', '.hpp', '.cxx', '.hxx',
    '.cmake', '.in', '.bat', '.ps1', '.py', '.sh',
    '.html', '.css', '.js', '.ts', '.xml', '.ini',
    '.properties', '.gradle', '.groovy'
}

def is_binary_file(file_path):
    """判断是否为二进制文件"""
    try:
        with open(file_path, 'rb') as f:
            chunk = f.read(1024)
            if b'\x00' in chunk:  # 二进制文件通常包含空字节
                return True
            return False
    except Exception:
        return True

def detect_gibberish(content, encoding):
    """检测内容中的乱码"""
    # 定义乱码模式
    gibberish_patterns = [
        r'\?{3,}',  # 连续三个以上问号
        r'\□{3,}',  # 连续三个以上方块
        r'[\ufffd]{3,}',  # 连续三个以上替换字符
        # 检测明显的编码错误模式
        r"([^\x00-\x7F\u4e00-\u9fff\s\w\!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~]){5,}",  # 连续5个以上非中文字符、非ASCII字符、非标点符号
    ]

    gibberish_positions = []
    for i, line in enumerate(content.splitlines(), 1):
        for pattern in gibberish_patterns:
            matches = list(re.finditer(pattern, line))
            if matches:
                gibberish_positions.append({
                    'line': i,
                    'content': line.strip()[:50] + '...' if len(line) > 50 else line.strip(),
                    'pattern': pattern
                })
                break

    return gibberish_positions

def scan_files(directory):
    """扫描目录中的所有文件，识别乱码文件"""
    gibberish_files = []
    total_files = 0

    for root, dirs, files in os.walk(directory):
        # 排除不需要检查的目录
        dirs[:] = [d for d in dirs if d not in EXCLUDE_DIRS]

        for file in files:
            total_files += 1
            file_path = os.path.join(root, file)
            file_ext = Path(file_path).suffix

            if file_ext in CHECK_EXTENSIONS and not is_binary_file(file_path):
                try:
                    # 读取文件内容
                    with open(file_path, 'rb') as f:
                        raw_content = f.read()

                    # 检测编码
                    result = chardet.detect(raw_content)
                    encoding = result['encoding']
                    confidence = result['confidence']

                    if encoding:
                        try:
                            # 尝试解码
                            content = raw_content.decode(encoding)
                            # 检测乱码
                            gibberish = detect_gibberish(content, encoding)
                            if gibberish:
                                gibberish_files.append({
                                    'path': file_path,
                                    'name': file,
                                    'size': len(raw_content),
                                    'encoding': encoding,
                                    'confidence': confidence,
                                    'gibberish': gibberish
                                })
                                print(f"发现乱码文件: {file_path}")
                        except UnicodeDecodeError:
                            # 解码失败，可能是编码错误
                            gibberish_files.append({
                                'path': file_path,
                                'name': file,
                                'size': len(raw_content),
                                'encoding': encoding,
                                'confidence': confidence,
                                'gibberish': [{"line": 1, "content": "解码失败，可能存在严重编码错误", "pattern": "UnicodeDecodeError"}]
                            })
                            print(f"发现乱码文件: {file_path} (解码失败)")
                except Exception as e:
                    print(f"处理文件 {file_path} 时出错: {e}")

    print(f"扫描完成，共检查 {total_files} 个文件，发现 {len(gibberish_files)} 个乱码文件")
    return gibberish_files

def generate_gibberish_list(gibberish_files, report_path):
    """生成乱码文件清单"""
    with open(report_path, 'w', encoding='utf-8') as f:
        f.write("# 乱码文件清单\n\n")
        f.write(f"**生成时间**: {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
        f.write(f"**乱码文件数量**: {len(gibberish_files)}\n\n")

        if not gibberish_files:
            f.write("## 检查结果\n\n未发现乱码文件。\n")
            return

        f.write("## 乱码文件详情\n\n")
        f.write("| 文件名 | 文件路径 | 文件大小 | 编码 | 置信度 | 乱码位置及描述 | 乱码类型 |\n")
        f.write("|------|---------|----------|------|--------|----------------|----------|\n")

        for file_info in gibberish_files:
            file_path = file_info['path']
            file_name = file_info['name']
            file_size = file_info['size']
            encoding = file_info['encoding']
            confidence = file_info['confidence']

            # 生成乱码位置描述
            positions = []
            for item in file_info['gibberish'][:5]:
                positions.append(f"第{item['line']}行: {item['content']}")
            if len(file_info['gibberish']) > 5:
                positions.append(f"... 共 {len(file_info['gibberish'])} 处乱码")
            position_desc = '<br>'.join(positions)

            # 初步判断乱码类型
            if any('UnicodeDecodeError' in item['pattern'] for item in file_info['gibberish']):
                gibberish_type = "编码不匹配"
            elif any('???' in item['pattern'] for item in file_info['gibberish']):
                gibberish_type = "替换字符"
            elif any('□' in item['pattern'] for item in file_info['gibberish']):
                gibberish_type = "方块字符"
            elif any('\ufffd' in item['pattern'] for item in file_info['gibberish']):
                gibberish_type = "未知字符"
            else:
                gibberish_type = "编码错误"

            f.write(f"| {file_name} | {file_path} | {file_size} 字节 | {encoding} | {confidence:.2f} | {position_desc} | {gibberish_type} |\n")

    print(f"乱码文件清单已生成: {report_path}")

def fix_gibberish_file(file_path):
    """修复单个乱码文件"""
    print(f"\n正在修复文件: {file_path}")

    try:
        # 读取文件内容
        with open(file_path, 'rb') as f:
            raw_content = f.read()

        # 检测编码
        result = chardet.detect(raw_content)
        encoding = result['encoding']
        confidence = result['confidence']
        print(f"当前编码: {encoding}, 置信度: {confidence:.2f}")

        # 尝试多种修复方法
        # 修复方法1: 将 UTF-8 编码的中文从错误解码状态恢复
        try:
            garbled_str = raw_content.decode('latin-1')
            raw_utf8_bytes = garbled_str.encode('latin-1')
            correct_content = raw_utf8_bytes.decode('utf-8')

            # 写入修复后的内容
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(correct_content)

            print(f"文件 {file_path} 修复成功")
            return True
        except Exception as e:
            print(f"修复方法1失败: {e}")

        # 修复方法2: 直接用 UTF-8 解码
        try:
            correct_content = raw_content.decode('utf-8')
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(correct_content)

            print(f"文件 {file_path} 修复成功")
            return True
        except Exception as e:
            print(f"修复方法2失败: {e}")

        # 修复方法3: 尝试其他编码
        encodings_to_try = ['gbk', 'gb2312', 'big5']
        for enc in encodings_to_try:
            try:
                correct_content = raw_content.decode(enc)
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(correct_content)

                print(f"文件 {file_path} 修复成功")
                return True
            except Exception as e:
                print(f"修复方法3失败 ({enc}): {e}")

        print(f"文件 {file_path} 修复失败")
        return False
    except Exception as e:
        print(f"处理文件 {file_path} 时出错: {e}")
        return False

def verify_fixed_files(fixed_files):
    """验证修复后的文件"""
    print("\n验证修复后的文件")

    for file_path in fixed_files:
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()

            # 检测是否还有乱码
            gibberish = detect_gibberish(content, 'utf-8')
            if not gibberish:
                print(f"文件 {file_path} 验证通过")
            else:
                print(f"文件 {file_path} 验证失败，仍存在乱码")
                for item in gibberish[:3]:
                    print(f"  第{item['line']}行: {item['content']}")
        except Exception as e:
            print(f"验证文件 {file_path} 时出错: {e}")

def main():
    """主函数"""
    # 1. 扫描文件，识别乱码文件
    print("扫描工作区中的所有文件，识别乱码文件")
    current_dir = os.getcwd()
    gibberish_files = scan_files(current_dir)

    # 2. 生成乱码文件清单
    report_path = os.path.join(current_dir, "乱码文件清单.md")
    generate_gibberish_list(gibberish_files, report_path)

    # 3. 修复乱码文件
    if gibberish_files:
        print("\n开始修复乱码文件")
        fixed_files = []
        for file_info in gibberish_files:
            if fix_gibberish_file(file_info['path']):
                fixed_files.append(file_info['path'])

        # 4. 验证修复结果
        if fixed_files:
            verify_fixed_files(fixed_files)

        # 5. 重新扫描，生成最终报告
        print("\n重新扫描，生成最终报告")
        final_gibberish_files = scan_files(current_dir)
        final_report_path = os.path.join(current_dir, "乱码文件修复报告.md")

        with open(final_report_path, 'w', encoding='utf-8') as f:
            f.write("# 乱码文件修复报告\n\n")
            f.write(f"**生成时间**: {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
            f.write(f"**初始乱码文件数**: {len(gibberish_files)}\n")
            f.write(f"**修复后乱码文件数**: {len(final_gibberish_files)}\n")
            f.write(f"**修复成功率**: {(len(gibberish_files) - len(final_gibberish_files)) / len(gibberish_files) * 100:.1f}%\n\n")

            if final_gibberish_files:
                f.write("## 仍存在乱码的文件\n\n")
                f.write("| 文件名 | 文件路径 |\n")
                f.write("|------|---------|\n")
                for file_info in final_gibberish_files:
                    f.write(f"| {file_info['name']} | {file_info['path']} |\n")
            else:
                f.write("## 修复结果\n\n所有乱码文件已成功修复！\n")

        print(f"修复报告已生成: {final_report_path}")

    print("\n任务完成！")

if __name__ == "__main__":
    main()
