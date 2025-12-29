#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
检查文件内容和编码
"""

import os
import glob

# 目标文件列表
files_to_check = [
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-directory\\specs\\documentation\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-directory\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-directory\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-to-openspec\\specs\\documentation\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-to-openspec\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-to-openspec\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\specs\\progress\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\create-full-review-proposal\\specs\\review\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\create-full-review-proposal\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\create-full-review-proposal\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\embed-docs-in-openspec\\specs\\documentation\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\embed-docs-in-openspec\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\embed-docs-in-openspec\\tasks.md'
]

print("检查文件内容和编码...")
print("=" * 60)

for file_path in files_to_check:
    print(f"\n文件: {file_path}")

    # 检查文件是否存在
    if not os.path.exists(file_path):
        print(f"  ❌ 文件不存在")
        continue

    # 检查文件大小
    file_size = os.path.getsize(file_path)
    print(f"  大小: {file_size} 字节")

    # 如果文件不为空，尝试读取内容
    if file_size > 0:
        try:
            # 尝试以不同编码读取文件
            encodings = ['utf-8', 'gbk', 'utf-16-le', 'utf-16-be']
            content = None
            used_encoding = None

            for enc in encodings:
                try:
                    with open(file_path, 'r', encoding=enc) as f:
                        content = f.read()
                    used_encoding = enc
                    break
                except UnicodeDecodeError:
                    continue

            if content is not None:
                print(f"  编码: {used_encoding}")
                print(f"  内容长度: {len(content)} 字符")
                print(f"  前 100 个字符: {repr(content[:100])}")
            else:
                print(f"  ❌ 无法以任何支持的编码读取文件")

                # 以二进制模式读取文件头，检查 BOM
                with open(file_path, 'rb') as f:
                    header = f.read(4)
                print(f"  文件头 (十六进制): {header.hex()}")

        except Exception as e:
            print(f"  ❌ 读取文件时出错: {e}")
    else:
        print(f"  ✅ 文件为空")

print("\n" + "=" * 60)
print("检查完成!")
