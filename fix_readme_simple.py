#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
简单修复 README.md 文件的编码问题
"""

def fix_readme(file_path):
    """修复 README.md 文件"""
    # 以二进制方式读取文件
    with open(file_path, 'rb') as f:
        raw_content = f.read()
    
    # 尝试直接用 UTF-8 解码
    try:
        content = raw_content.decode('utf-8')
        print("直接 UTF-8 解码成功")
        print(content[:500])
    except UnicodeDecodeError:
        # 尝试用 gbk 解码
        try:
            content = raw_content.decode('gbk')
            print("GBK 解码成功")
            print(content[:500])
        except UnicodeDecodeError:
            # 尝试其他编码
            encodings = ['gb2312', 'big5', 'utf-16', 'latin-1']
            for encoding in encodings:
                try:
                    content = raw_content.decode(encoding)
                    print(f"{encoding} 解码成功")
                    print(content[:500])
                    break
                except UnicodeDecodeError:
                    continue
            else:
                print("所有编码尝试失败")
                return False
    
    # 写入修复后的内容
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"\n文件 {file_path} 已修复")
    return True

if __name__ == "__main__":
    fix_readme('README.md')
