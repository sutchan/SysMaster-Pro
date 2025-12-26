#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
将项目中的所有文本文件转换为UTF-8编码和CRLF行结尾
"""

import os
import re

def convert_file(file_path):
    """
    转换单个文件为UTF-8编码和CRLF行结尾
    :param file_path: 文件路径
    :return: 布尔值，表示是否成功转换
    """
    try:
        # 跳过二进制文件
        if file_path.endswith(('.exe', '.dll', '.so', '.pyc', '.ico', '.otf', '.dat', '.z', '.zip')):
            return False
        
        # 使用二进制模式读取文件
        with open(file_path, 'rb') as f:
            content = f.read()
        
        # 检测编码
        from charset_normalizer import detect
        result = detect(content)
        encoding = result.get('encoding', 'utf-8')
        
        # 解码文件内容
        try:
            text = content.decode(encoding)
        except UnicodeDecodeError:
            # 尝试使用utf-8忽略错误
            text = content.decode('utf-8', errors='ignore')
        
        # 统一转换为CRLF行结尾
        text = re.sub(r'\r?\n', '\r\n', text)
        
        # 写回文件，使用UTF-8编码和CRLF行结尾
        with open(file_path, 'w', encoding='utf-8', newline='\r\n') as f:
            f.write(text)
        
        return True
        
    except Exception as e:
        print(f"转换文件时出错 {file_path}: {str(e)}")
        return False


def main():
    """
    主函数
    """
    project_root = r'e:\Dropbox\GitHub\SysMaster-Pro'
    converted_count = 0
    
    # 遍历所有文件
    for root, _, files in os.walk(project_root):
        # 跳过不需要处理的目录
        if any(exclude_dir in root for exclude_dir in ['build', 'dist', '.git', '.trae']):
            continue
        
        for file in files:
            # 只处理文本文件
            if file.endswith(('.dart', '.md', '.py', '.yaml', '.yml', '.json', '.txt', '.toml')):
                file_path = os.path.join(root, file)
                if convert_file(file_path):
                    converted_count += 1
    
    print(f"已转换 {converted_count} 个文件为UTF-8编码和CRLF行结尾")


if __name__ == "__main__":
    main()
