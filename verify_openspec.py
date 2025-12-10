#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
验证openspec目录的修复结果

功能：
1. 检查文件是否为UTF-8 without BOM
2. 检查文件行尾是否为CRLF
3. 检查是否有多余空行
4. 检查是否有乱码字符
"""

import os
import re

def check_file(file_path):
    """检查单个文件是否符合规范"""
    errors = []
    
    try:
        # 检查1: UTF-8 without BOM
        with open(file_path, 'rb') as f:
            bom = f.read(3)
            f.seek(0)
            content_bytes = f.read()
        
        if bom == b'\xef\xbb\xbf':
            errors.append("包含UTF-8 BOM")
        
        # 检查2: CRLF行尾
        has_lf = b'\n' in content_bytes
        has_crlf = b'\r\n' in content_bytes
        has_cr = b'\r' in content_bytes
        
        if has_cr and not has_lf:
            errors.append("使用CR行尾，应使用CRLF")
        elif has_lf and not has_crlf:
            errors.append("使用LF行尾，应使用CRLF")
        elif has_crlf:
            if b'\n' in content_bytes.replace(b'\r\n', b''):
                errors.append("包含混合行尾，应统一使用CRLF")
        
        # 读取文件内容用于后续检查
        content = content_bytes.decode('utf-8', errors='replace')
        
        # 检查3: 多余空行
        if re.search(r'\r\n{3,}', content) or re.search(r'\n{3,}', content):
            errors.append("包含多余空行（连续超过2个）")
        
        # 检查4: 乱码字符
        garbled_patterns = [
            r'\ufffd',  # UTF-8替换字符
            r'\x00',     # 空字符
            r'\xc3\x82',  # 常见乱码序列
            r'\xc2\xa0',  # 非断空格
            r'\xef\xbf\xbd',  # UTF-8替换字符
        ]
        
        for pattern in garbled_patterns:
            if re.search(pattern, content):
                errors.append("包含乱码字符")
                break
        
        return len(errors) == 0, errors
        
    except Exception as e:
        errors.append(f"检查失败: {e}")
        return False, errors

def should_process_file(file_path):
    """判断是否应该处理该文件"""
    # 排除二进制文件
    binary_extensions = [
        '.png', '.jpg', '.jpeg', '.gif', '.bmp', '.ico',
        '.exe', '.dll', '.so', '.dylib', '.bin',
        '.zip', '.tar', '.gz', '.7z', '.rar',
        '.pdf', '.docx', '.xlsx', '.pptx',
        '.db', '.sqlite', '.sqlite3'
    ]
    
    # 获取文件扩展名
    ext = os.path.splitext(file_path)[1].lower()
    
    # 排除二进制文件
    if ext in binary_extensions:
        return False
    
    # 排除隐藏文件
    if os.path.basename(file_path).startswith('.'):
        return False
    
    return True

def process_directory(directory):
    """递归处理目录中的所有文件"""
    total_files = 0
    valid_files = 0
    invalid_files = 0
    invalid_details = []
    
    for root, dirs, files in os.walk(directory):
        # 排除隐藏目录
        dirs[:] = [d for d in dirs if not d.startswith('.')]
        
        for file in files:
            file_path = os.path.join(root, file)
            
            if should_process_file(file_path):
                total_files += 1
                is_valid, errors = check_file(file_path)
                if is_valid:
                    valid_files += 1
                else:
                    invalid_files += 1
                    invalid_details.append((file_path, errors))
    
    return total_files, valid_files, invalid_files, invalid_details

def main():
    """主函数"""
    print("开始验证openspec目录的修复结果...")
    
    # 定义要验证的目录
    openspec_dir = "e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec"
    
    # 处理指定目录
    total, valid, invalid, details = process_directory(openspec_dir)
    
    # 生成报告
    print(f"\n验证完成！")
    print(f"总计文件: {total}")
    print(f"有效文件: {valid}")
    print(f"无效文件: {invalid}")
    print(f"有效率: {(valid/total*100):.2f}%")
    
    if invalid > 0:
        print(f"\n问题详情 ({invalid} 个文件):")
        print("=" * 80)
        for file_path, errors in details:
            print(f"文件: {file_path}")
            for error in errors:
                print(f"  - {error}")
            print("-" * 80)
    else:
        print("\n✅ 所有文件均符合规范！")

if __name__ == "__main__":
    main()