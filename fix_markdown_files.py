#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复 Markdown 文件的编码、行尾序列和乱码问题
"""

import os
import re
import glob

# 目标目录
target_dir = r"e:\Dropbox\GitHub\SysMaster-Pro\openspec"

# 获取所有 Markdown 文件
markdown_files = glob.glob(os.path.join(target_dir, "**", "*.md"), recursive=True)

print(f"开始处理 Markdown 文件...")
print(f"总文件数: {len(markdown_files)}")

processed_count = 0
fixed_count = 0

for file_path in markdown_files:
    processed_count += 1
    print(f"[{processed_count}/{len(markdown_files)}] 处理文件: {file_path}")
    
    try:
        # 尝试以 UTF-8 编码读取文件
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
        except UnicodeDecodeError:
            # 如果 UTF-8 失败，尝试以 GBK 编码读取（处理中文乱码）
            with open(file_path, 'r', encoding='gbk') as f:
                content = f.read()
        
        # 转换行尾序列为 CRLF
        fixed_content = re.sub(r'\r\n?', '\r\n', content)
        
        # 只有当内容发生变化时才写入文件
        if fixed_content != content:
            # 使用 UTF-8 无 BOM 编码写入文件
            with open(file_path, 'w', encoding='utf-8', newline='') as f:
                f.write(fixed_content)
            fixed_count += 1
            print(f"  ✅ 已修复文件编码和行尾序列")
        else:
            # 检查文件是否有 BOM
            with open(file_path, 'rb') as f:
                has_bom = f.read(3) == b'\xef\xbb\xbf'
            
            if has_bom:
                # 移除 BOM
                with open(file_path, 'w', encoding='utf-8', newline='') as f:
                    f.write(fixed_content)
                fixed_count += 1
                print(f"  ✅ 已移除 UTF-8 BOM")
            else:
                print(f"  ✅ 文件已经符合要求")
    except Exception as e:
        print(f"  ❌ 处理文件时出错: {e}")

print(f"\n处理完成!")
print(f"总文件数: {len(markdown_files)}")
print(f"已修复文件数: {fixed_count}")
print(f"未修复文件数: {len(markdown_files) - fixed_count}")
