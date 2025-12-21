#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复 README.md 文件的编码问题
"""

import os
import chardet

# 读取 README.md 文件
with open('README.md', 'rb') as f:
    raw_content = f.read()

# 检测当前编码
result = chardet.detect(raw_content)
print(f"当前编码: {result['encoding']}, 置信度: {result['confidence']:.2f}")

# 尝试用不同编码解码，找到正确的编码
encodings_to_try = ['gbk', 'gb2312', 'big5', 'utf-8', 'latin-1']

for encoding in encodings_to_try:
    try:
        content = raw_content.decode(encoding)
        print(f"\n尝试编码 {encoding} 成功:")
        print(content[:500])  # 显示前500个字符
        
        # 询问用户是否正确
        user_input = input(f"\n使用 {encoding} 编码解码是否正确？(y/n): ")
        if user_input.lower() == 'y':
            # 用UTF-8重新写入文件
            with open('README.md.fixed', 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"\n文件已修复并保存为 README.md.fixed")
            
            # 替换原文件
            os.replace('README.md.fixed', 'README.md')
            print(f"已替换原 README.md 文件")
            exit(0)
    except UnicodeDecodeError:
        print(f"尝试编码 {encoding} 失败")
        continue

print("\n无法找到正确的编码，请手动检查文件")
