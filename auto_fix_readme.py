#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
自动修复 README.md 文件的编码问题
"""

import os
import chardet

def fix_encoding(file_path):
    """修复文件编码"""
    with open(file_path, 'rb') as f:
        raw_content = f.read()
    
    # 检测当前编码
    result = chardet.detect(raw_content)
    print(f"当前编码: {result['encoding']}, 置信度: {result['confidence']:.2f}")
    
    # 尝试用不同编码解码，找到正确的编码
    encodings_to_try = ['gbk', 'gb2312', 'big5', 'utf-8', 'latin-1', 'utf-16']
    
    for encoding in encodings_to_try:
        try:
            content = raw_content.decode(encoding)
            # 检查内容是否合理（包含中文和英文）
            has_chinese = any('\u4e00' <= c <= '\u9fff' for c in content)
            has_english = any('a' <= c.lower() <= 'z' for c in content)
            
            if has_chinese and has_english:
                print(f"找到合适的编码: {encoding}")
                # 用UTF-8重新写入文件
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"文件 {file_path} 已修复为 UTF-8 编码")
                return True
        except UnicodeDecodeError:
            continue
    
    print(f"无法修复文件 {file_path} 的编码")
    return False

if __name__ == "__main__":
    fix_encoding('README.md')
