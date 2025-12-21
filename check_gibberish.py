#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
检查文件中的乱码内容
"""

import os
import chardet
import re
import sys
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
            # 检查是否为文本文件的常见签名
            text_signatures = [
                b'<!DOCTYPE', b'<?xml', b'#!', b'{', b'[', b'<!--',
                b'package ', b'import ', b'public ', b'class ',
                b'def ', b'function ', b'var ', b'let ', b'const ',
                b'#', b';', b'//', b'/*', b'* ', b'///',
                b'---', b'==='
            ]
            for sig in text_signatures:
                if chunk.startswith(sig):
                    return False
            # 使用chardet检测编码，如果置信度低，可能是二进制文件
            result = chardet.detect(chunk)
            if result['confidence'] < 0.5:
                return True
            return False
    except Exception:
        return True

def detect_gibberish(content, encoding):
    """检测内容中的乱码"""
    gibberish_patterns = [
        # 检测连续的不可打印字符或异常字符
        r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]',  # 控制字符
        r'\?{3,}',  # 连续三个以上问号
        r'\□{3,}',  # 连续三个以上方块
        r'[\ufffd]{3,}',  # 连续三个以上替换字符
        # 检测常见的编码错误模式
        r'[\xc0-\xdf][\x80-\xbf]{0,1}',  # 不完整的UTF-8序列
        r'[\xe0-\xef][\x80-\xbf]{0,2}',  # 不完整的UTF-8序列
        r'[\xf0-\xf7][\x80-\xbf]{0,3}',  # 不完整的UTF-8序列
    ]

    gibberish_positions = []
    for i, line in enumerate(content.splitlines(), 1):
        for pattern in gibberish_patterns:
            matches = list(re.finditer(pattern, line))
            if matches:
                # 只记录包含大量乱码的行
                if len(matches) > 5 or (len(matches) > 0 and len(line) < 20):
                    gibberish_positions.append({
                        'line': i,
                        'content': line.strip()[:50] + '...' if len(line) > 50 else line.strip(),
                        'pattern': pattern
                    })
                    break

    return gibberish_positions

def check_file(file_path):
    """检查单个文件"""
    file_path = Path(file_path)
    if file_path.suffix not in CHECK_EXTENSIONS:
        return None

    try:
        file_size = file_path.stat().st_size
        if file_size == 0:
            return None

        if is_binary_file(file_path):
            return None

        # 读取文件内容
        with open(file_path, 'rb') as f:
            raw_content = f.read()

        # 检测编码
        result = chardet.detect(raw_content)
        encoding = result['encoding']
        confidence = result['confidence']

        if not encoding:
            return None

        try:
            # 尝试解码
            content = raw_content.decode(encoding)
            # 检测乱码
            gibberish = detect_gibberish(content, encoding)
            if gibberish:
                return {
                    'path': str(file_path),
                    'name': file_path.name,
                    'size': file_size,
                    'encoding': encoding,
                    'confidence': confidence,
                    'gibberish': gibberish
                }
        except UnicodeDecodeError:
            # 解码失败，可能是编码错误
            return {
                'path': str(file_path),
                'name': file_path.name,
                'size': file_size,
                'encoding': encoding,
                'confidence': confidence,
                'gibberish': [{
                    'line': 1,
                    'content': '解码失败，可能存在严重编码错误',
                    'pattern': 'UnicodeDecodeError'
                }]
            }
    except Exception as e:
        return None

    return None

def scan_directory(directory):
    """扫描目录"""
    gibberish_files = []
    total_files = 0

    for root, dirs, files in os.walk(directory):
        # 排除不需要检查的目录
        dirs[:] = [d for d in dirs if d not in EXCLUDE_DIRS]

        for file in files:
            total_files += 1
            file_path = os.path.join(root, file)
            result = check_file(file_path)
            if result:
                gibberish_files.append(result)
                print(f"发现乱码文件: {file_path}")

    print(f"扫描完成，共检查 {total_files} 个文件，发现 {len(gibberish_files)} 个乱码文件")
    return gibberish_files

def generate_report(gibberish_files, report_path, total_files):
    """生成报告"""
    with open(report_path, 'w', encoding='utf-8') as f:
        f.write("# 乱码文件检查报告\n\n")
        f.write(f"**检查时间**: {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
        f.write(f"**检查文件数**: {total_files}\n")
        f.write(f"**发现乱码文件数**: {len(gibberish_files)}\n\n")

        if not gibberish_files:
            f.write("## 检查结果\n\n未发现乱码文件。\n")
            return

        f.write("## 乱码文件清单\n\n")
        f.write("| 文件路径 | 文件名 | 文件大小 | 编码 | 置信度 | 乱码位置及描述 | 可能原因 |\n")
        f.write("|---------|--------|----------|------|--------|----------------|----------|\n")

        for file_info in gibberish_files:
            file_path = file_info['path']
            file_name = file_info['name']
            file_size = file_info['size']
            encoding = file_info['encoding']
            confidence = file_info['confidence']

            # 生成乱码位置描述
            positions = []
            for item in file_info['gibberish']:
                positions.append(f"第{item['line']}行: {item['content']}")
            position_desc = '<br>'.join(positions)

            # 初步判断可能原因
            possible_reasons = []
            if 'UnicodeDecodeError' in position_desc:
                possible_reasons.append('编码不匹配')
            if confidence < 0.7:
                possible_reasons.append('编码检测不准确')
            if any(r'\x' in pattern for pattern in [item['pattern'] for item in file_info['gibberish']]):
                possible_reasons.append('包含不可打印字符')
            if encoding and encoding.lower() != 'utf-8':
                possible_reasons.append('非UTF-8编码')
            if not possible_reasons:
                possible_reasons.append('未知原因')
            reason_desc = ', '.join(possible_reasons)

            f.write(f"| {file_path} | {file_name} | {file_size} 字节 | {encoding} | {confidence:.2f} | {position_desc} | {reason_desc} |\n")

    print(f"报告已生成: {report_path}")

if __name__ == "__main__":
    import datetime

    # 获取当前目录
    current_dir = os.getcwd()
    print(f"开始扫描目录: {current_dir}")

    # 扫描目录
    gibberish_files = scan_directory(current_dir)
    total_files = sum([len(files) for r, d, files in os.walk(current_dir) if not any(exclude in r for exclude in EXCLUDE_DIRS)])

    # 生成报告
    report_path = os.path.join(current_dir, f"gibberish_report_{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}.md")
    generate_report(gibberish_files, report_path, total_files)
