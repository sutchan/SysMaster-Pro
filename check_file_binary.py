#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
查看文件的二进制内容，分析乱码原因
"""

def check_file_binary(file_path):
    """查看文件的二进制内容"""
    with open(file_path, 'rb') as f:
        raw_bytes = f.read()
    
    print("文件的前 500 个字节:")
    print(raw_bytes[:500])
    
    # 尝试用不同编码解码
    encodings = ['utf-8', 'gbk', 'gb2312', 'big5', 'latin-1', 'utf-16', 'utf-16le', 'utf-16be']
    
    for encoding in encodings:
        try:
            content = raw_bytes.decode(encoding)
            print(f"\n用 {encoding} 解码的内容片段:")
            print(content[:200])
        except UnicodeDecodeError:
            print(f"\n用 {encoding} 解码失败")

if __name__ == "__main__":
    file_path = "openspec/changes/check-project-progress/specs/progress/spec.md"
    check_file_binary(file_path)
