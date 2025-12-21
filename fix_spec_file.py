#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复 spec.md 文件的乱码问题
"""

def fix_spec_file(file_path):
    """修复 spec.md 文件"""
    # 以二进制方式读取文件
    with open(file_path, 'rb') as f:
        raw_bytes = f.read()
    
    # 尝试修复乱码：UTF-8 编码被错误地用 Latin-1 解码
    try:
        # 先按 Latin-1 解码（这是错误的解码方式，得到乱码字符串）
        garbled_str = raw_bytes.decode('latin-1')
        # 然后将乱码字符串按 Latin-1 编码回原始字节（恢复原始的 UTF-8 字节）
        raw_utf8_bytes = garbled_str.encode('latin-1')
        # 最后用 UTF-8 正确解码
        correct_str = raw_utf8_bytes.decode('utf-8')
        
        print("修复成功！")
        print("修复前的内容片段:")
        print(garbled_str[:300])
        print("\n修复后的内容片段:")
        print(correct_str[:300])
        
        # 写入修复后的内容
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(correct_str)
        
        print(f"\n{file_path} 文件已修复")
        return True
    except Exception as e:
        print(f"修复失败: {e}")
        return False

if __name__ == "__main__":
    file_path = "openspec/changes/check-project-progress/specs/progress/spec.md"
    fix_spec_file(file_path)
