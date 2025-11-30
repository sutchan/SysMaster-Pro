#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
验证文件编码和行尾格式
"""

import os
from pathlib import Path

def check_file_encoding_and_line_endings(file_path):
    """
    检查文件编码和行尾格式
    返回: (是否有效, 问题描述)
    """
    try:
        # 检查BOM
        with open(file_path, 'rb') as f:
            raw_data = f.read(4)
            
            # 检查UTF-8 BOM
            if raw_data.startswith(b'\xef\xbb\xbf'):
                return False, "包含UTF-8 BOM"
            
            # 检查其他BOM
            if raw_data.startswith(b'\xff\xfe') or raw_data.startswith(b'\xfe\xff'):
                return False, "包含非UTF-8 BOM"
        
        # 检查编码是否为UTF-8
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 检查行尾格式
        if '\r\n' in content:
            return False, "包含Windows CRLF行尾"
        
        if '\r' in content:
            return False, "包含Mac CR行尾"
        
        return True, "OK"
    except UnicodeDecodeError:
        return False, "不是有效的UTF-8编码"
    except Exception as e:
        return False, f"检查时出错: {e}"

def main():
    """
    主函数
    """
    root_dir = 'e:\\Dropbox\\GitHub\\SysMaster-Pro'
    total_files = 0
    valid_files = 0
    invalid_files = []
    
    print("开始验证文件编码和行尾格式...")
    print("=" * 60)
    
    # 遍历所有文件
    for root, dirs, files in os.walk(root_dir):
        # 排除目录
        dirs[:] = [d for d in dirs if d not in {".git", "node_modules", "dist", "build", ".venv", "__pycache__"}]
        
        for file in files:
            file_path = os.path.join(root, file)
            path = Path(file_path)
            
            # 只检查文本文件
            if path.suffix.lower() in {".md", ".txt", ".dart", ".py", ".cpp", ".h", ".c", ".hpp", ".json", ".yaml", ".yml", ".xml", ".ini", ".cfg", ".toml", ".bat", ".ps1", ".sh", ".cmd"} or path.suffix == "":
                total_files += 1
                is_valid, issue = check_file_encoding_and_line_endings(file_path)
                
                if is_valid:
                    valid_files += 1
                else:
                    invalid_files.append((file_path, issue))
    
    print("=" * 60)
    print(f"验证完成！")
    print(f"总文件数: {total_files}")
    print(f"有效文件数: {valid_files}")
    print(f"无效文件数: {len(invalid_files)}")
    
    if invalid_files:
        print("\n无效文件列表:")
        for file_path, issue in invalid_files:
            print(f"  {file_path}: {issue}")
    else:
        print("\n所有文件均符合要求！")

if __name__ == "__main__":
    main()
