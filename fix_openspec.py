#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复openspec目录的乱码并清理多余空行

功能：
1. 修复文件编码为UTF-8 without BOM
2. 统一行尾为CRLF
3. 清理多余空行（连续空行不超过1个）
4. 修复乱码字符
5. 递归处理openspec目录
"""

import os
import re
import chardet

def detect_encoding(file_path):
    """检测文件编码"""
    try:
        with open(file_path, 'rb') as f:
            raw_data = f.read(10000)  # 读取前10KB数据用于检测
        
        result = chardet.detect(raw_data)
        encoding = result['encoding'] or 'utf-8'
        return encoding
    except Exception as e:
        print(f"✗ 检测编码失败 {file_path}: {e}")
        return 'utf-8'

def fix_file(file_path):
    """修复单个文件的编码、行尾和格式"""
    try:
        # 1. 二进制模式读取文件
        with open(file_path, 'rb') as f:
            content_bytes = f.read()
        
        # 2. 增强的编码检测和乱码修复
        # 尝试多种编码组合来修复乱码
        content = None
        encodings_to_try = ['utf-8', 'gbk', 'gb2312', 'big5', 'latin-1']
        
        for encoding in encodings_to_try:
            try:
                # 尝试用当前编码解码
                temp_content = content_bytes.decode(encoding)
                # 检查解码结果中是否包含大量乱码特征
                if len(re.findall(r'[\ufffd]', temp_content)) / len(temp_content) < 0.1:
                    content = temp_content
                    break
            except UnicodeDecodeError:
                continue
        
        # 如果所有编码都失败，使用默认方式
        if content is None:
            encoding = detect_encoding(file_path)
            content = content_bytes.decode(encoding, errors='replace')
        
        # 3. 修复常见乱码序列
        # 修复GBK被错误解码为UTF-8的情况
        try:
            # 尝试将UTF-8编码的字符串按GBK解码，再按UTF-8编码
            gbk_encoded = content.encode('latin-1')
            content = gbk_encoded.decode('gbk')
        except (UnicodeEncodeError, UnicodeDecodeError):
            pass
        
        # 移除UTF-8替换字符
        content = re.sub(r'\ufffd', '', content)
        # 移除空字符
        content = re.sub(r'\x00', '', content)
        # 修复常见乱码序列
        content = re.sub(r'\xc3\x82', '', content)
        content = re.sub(r'\xc2\xa0', ' ', content)
        
        # 4. 处理行尾和多余空行
        # 先统一转换为LF行尾
        content = re.sub(r'\r\n', '\n', content)
        content = re.sub(r'\r', '\n', content)
        
        # 处理文件开头的空行（最多保留1个）
        content = re.sub(r'^\n{2,}', '\n', content)
        
        # 清理连续空行（最多保留1个）
        content = re.sub(r'\n{3,}', '\n\n', content)
        
        # 转换回CRLF行尾
        content = re.sub(r'\n', '\r\n', content)
        
        # 确保文件以单个换行符结尾
        content = content.rstrip('\r\n') + '\r\n'
        
        # 5. 写入修复后的内容（UTF-8 without BOM）
        with open(file_path, 'wb') as f:
            f.write(content.encode('utf-8'))
        
        print(f"✓ 已修复文件: {file_path}")
        return True
        
    except Exception as e:
        print(f"✗ 修复文件失败 {file_path}: {e}")
        return False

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
    fixed_files = 0
    
    for root, dirs, files in os.walk(directory):
        # 排除隐藏目录
        dirs[:] = [d for d in dirs if not d.startswith('.')]
        
        for file in files:
            file_path = os.path.join(root, file)
            
            if should_process_file(file_path):
                total_files += 1
                if fix_file(file_path):
                    fixed_files += 1
    
    return total_files, fixed_files

def main():
    """主函数"""
    print("开始修复openspec目录的乱码和多余空行...")
    
    # 定义要处理的目录
    openspec_dir = "e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec"
    
    # 处理指定目录
    total, fixed = process_directory(openspec_dir)
    
    # 生成报告
    print(f"\n修复完成！")
    print(f"总计文件: {total}")
    print(f"成功修复: {fixed}")
    print(f"修复率: {fixed/total*100:.1f}%")

if __name__ == "__main__":
    main()