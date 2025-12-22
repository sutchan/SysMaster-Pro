#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
精确扫描工作区中的所有文件，识别并修复乱码内容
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
    '.cmake', '.in', '.bat', '.ps1', '.sh',
    '.html', '.css', '.js', '.ts', '.xml', '.ini',
    '.properties', '.gradle', '.groovy'
}

# 定义要排除的文件（脚本文件本身）
EXCLUDE_FILES = {
    os.path.basename(__file__),
    "乱码文件清单.md",
    "乱码文件修复报告.md"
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

def detect_gibberish(content):
    """检测内容中的乱码"""
    # 定义乱码模式
    # 注意：避免将正常的代码或注释误判为乱码
    gibberish_patterns = [
        # 连续三个以上替换字符（明显的乱码特征）
        r'[\ufffd]{3,}',
        # 连续三个以上问号（可能是解码错误）
        r'\?{3,}',
        # 连续三个以上方块字符（可能是编码不支持）
        r'\□{3,}',
        # 检测明显的编码错误模式（如UTF-8被错误解码为Latin-1）
        # 这些模式表现为连续的非ASCII、非中文字符
        r'''([^\x00-\x7F\u4e00-\u9fff\s\w\!"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~]){5,}''',
    ]
    
    gibberish_positions = []
    for i, line in enumerate(content.splitlines(), 1):
        # 跳过代码注释和字符串中的正常模式
        if line.strip().startswith(('#', '//', '/*', '*/', '"')):
            continue
        for pattern in gibberish_patterns:
            matches = list(re.finditer(pattern, line))
            if matches:
                gibberish_positions.append({
                    'line': i,
                    'content': line.strip()[:50] + '...' if len(line) > 50 else line.strip(),
                    'pattern': pattern
                })
    
    return gibberish_positions
