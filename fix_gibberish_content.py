#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复 README.md 文件中的乱码内容
"""

def fix_gibberish_content(file_path):
    """修复文件中的乱码内容"""
    # 读取文件内容
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # 修复乱码（将 UTF-8 编码的中文从错误解码状态恢复）
    fixed_content = content.encode('latin-1').decode('utf-8')
    
    # 检查修复后的内容
    print("修复前的内容片段:")
    print(content[:500])
    print("\n修复后的内容片段:")
    print(fixed_content[:500])
    
    # 写入修复后的内容
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(fixed_content)
    
    print(f"\n文件 {file_path} 已修复")

if __name__ == "__main__":
    fix_gibberish_content('README.md')
