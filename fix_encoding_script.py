#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件编码修复脚本
用于检测和修复文件编码，确保使用UTF-8无BOM编码和Unix LF行尾
"""

import os
import chardet
import shutil
from pathlib import Path

# 需要检查的文本文件扩展名
TEXT_EXTENSIONS = {
    '.md', '.txt', '.dart', '.py', '.cpp', '.h', '.c', '.hpp',
    '.json', '.yaml', '.yml', '.xml', '.ini', '.cfg', '.toml',
    '.bat', '.ps1', '.sh', '.cmd'
}

# 需要排除的二进制文件扩展名
BINARY_EXTENSIONS = {
    '.exe', '.dll', '.lib', '.pdb', '.ico', '.ttf', '.pyc', '.dat',
    '.exp', '.ilk', '.obj', '.o', '.a', '.so', '.dylib', '.jar',
    '.zip', '.rar', '.tar', '.gz', '.7z', '.png', '.jpg', '.jpeg',
    '.gif', '.bmp', '.svg', '.pdf', '.docx', '.xlsx', '.pptx'
}

# 需要排除的目录
EXCLUDE_DIRS = {
    '.git', 'node_modules', 'dist', 'build', '.venv', '__pycache__',
    'flutter\ephemeral'
}

def should_process_file(file_path):
    """
    判断是否应该处理该文件
    """
    path = Path(file_path)
    
    # 检查是否在排除目录中
    for exclude_dir in EXCLUDE_DIRS:
        if exclude_dir in str(path).replace('/', '\\'):
            return False
    
    # 检查扩展名
    ext = path.suffix.lower()
    if ext in BINARY_EXTENSIONS:
        return False
    
    # 处理文本文件或没有扩展名的文本文件
    return ext in TEXT_EXTENSIONS or ext == ''

def detect_file_encoding(file_path):
    """
    检测文件编码
    """
    try:
        with open(file_path, 'rb') as f:
            raw_data = f.read()
            if not raw_data:
                return 'utf-8'  # 空文件默认UTF-8
            
            result = chardet.detect(raw_data)
            encoding = result['encoding']
            confidence = result['confidence']
            
            # 如果置信度较低，尝试其他方法
            if confidence < 0.7:
                # 检查BOM
                if raw_data.startswith(b'\xef\xbb\xbf'):
                    return 'utf-8-sig'
                elif raw_data.startswith(b'\xff\xfe'):
                    return 'utf-16-le'
                elif raw_data.startswith(b'\xfe\xff'):
                    return 'utf-16-be'
                else:
                    return 'utf-8'  # 默认UTF-8
            
            return encoding
    except Exception as e:
        print(f"检测文件 {file_path} 编码时出错: {e}")
        return None

def fix_file_encoding(file_path):
    """
    修复文件编码和行尾
    """
    try:
        # 检测编码
        encoding = detect_file_encoding(file_path)
        if not encoding:
            return False
        
        # 读取文件内容
        with open(file_path, 'r', encoding=encoding, errors='replace') as f:
            content = f.read()
        
        # 统一行尾为LF
        content = content.replace('\r\n', '\n').replace('\r', '\n')
        
        # 写入UTF-8无BOM
        with open(file_path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(content)
        
        print(f"已修复: {file_path} (原编码: {encoding})")
        return True
    except Exception as e:
        print(f"修复文件 {file_path} 时出错: {e}")
        return False

def main():
    """
    主函数
    """
    root_dir = 'e:\\Dropbox\\GitHub\\SysMaster-Pro'
    total_files = 0
    fixed_files = 0
    
    print("开始检查和修复文件编码...")
    print("=" * 60)
    
    # 遍历所有文件
    for root, dirs, files in os.walk(root_dir):
        # 过滤目录
        dirs[:] = [d for d in dirs if d not in EXCLUDE_DIRS]
        
        for file in files:
            file_path = os.path.join(root, file)
            
            if should_process_file(file_path):
                total_files += 1
                if fix_file_encoding(file_path):
                    fixed_files += 1
    
    print("=" * 60)
    print(f"检查完成！")
    print(f"总文件数: {total_files}")
    print(f"修复文件数: {fixed_files}")

if __name__ == "__main__":
    main()
