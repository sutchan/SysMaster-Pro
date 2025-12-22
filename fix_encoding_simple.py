#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复文件编码脚本（简化版）
将指定目录下的Markdown文件转换为UTF-8编码和CRLF行尾
"""

import os


def fix_file_encoding(file_path):
    """
    修复单个文件的编码和行尾
    :param file_path: 文件路径
    """
    try:
        # 以二进制方式读取文件
        with open(file_path, 'rb') as f:
            content = f.read()
        
        # 检查是否有BOM并移除
        if content.startswith(b'\xef\xbb\xbf'):
            content = content[3:]
        
        # 解码为UTF-8
        text = content.decode('utf-8', errors='ignore')
        
        # 转换行尾为CRLF
        text = text.replace('\r\n', '\n').replace('\n', '\r\n')
        
        # 以UTF-8编码写回文件（无BOM）
        with open(file_path, 'w', encoding='utf-8', newline='') as f:
            f.write(text)
        
        print(f"✓ 已修复: {file_path}")
    except Exception as e:
        print(f"✗ 修复失败: {file_path} - {str(e)}")


def main():
    """
    主函数
    """
    # 需要处理的目录
    directories = [
        "e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\specs\\architecture",
        "e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\specs\\installation"
    ]
    
    # 遍历目录修复所有Markdown文件
    for directory in directories:
        if os.path.exists(directory):
            print(f"\n正在处理目录: {directory}")
            for file in os.listdir(directory):
                if file.endswith('.md'):
                    file_path = os.path.join(directory, file)
                    fix_file_encoding(file_path)
        else:
            print(f"✗ 目录不存在: {directory}")
    
    print("\n✅ 所有文件修复完成!")


if __name__ == "__main__":
    main()
