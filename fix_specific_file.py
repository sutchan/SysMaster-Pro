#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
特定文件编码修复脚本
用于修复单个文件的编码问题，尝试多种编码
"""

import chardet

def fix_specific_file(file_path):
    """
    修复特定文件的编码问题
    """
    try:
        # 读取文件二进制内容
        with open(file_path, 'rb') as f:
            raw_data = f.read()
        
        # 尝试多种编码
        encodings_to_try = ['gbk', 'big5', 'utf-16', 'utf-8', 'ascii']
        
        # 首先使用chardet检测
        chardet_result = chardet.detect(raw_data)
        encodings_to_try.insert(0, chardet_result['encoding'])
        
        # 去重
        encodings_to_try = list(dict.fromkeys(encodings_to_try))
        
        content = None
        used_encoding = None
        
        # 尝试每种编码
        for encoding in encodings_to_try:
            if not encoding:
                continue
                
            try:
                content = raw_data.decode(encoding)
                used_encoding = encoding
                print(f"成功使用 {encoding} 解码文件")
                break
            except UnicodeDecodeError:
                print(f"尝试 {encoding} 解码失败")
        
        if content is None:
            # 最后尝试使用replace错误处理
            content = raw_data.decode('utf-8', errors='replace')
            used_encoding = 'utf-8 (with replace)'
            print(f"最后尝试使用 {used_encoding} 解码文件")
        
        # 统一行尾为LF
        content = content.replace('\r\n', '\n').replace('\r', '\n')
        
        # 写入UTF-8无BOM
        with open(file_path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(content)
        
        print(f"已修复: {file_path} (使用编码: {used_encoding})")
        return True
    except Exception as e:
        print(f"修复文件 {file_path} 时出错: {e}")
        return False

if __name__ == "__main__":
    file_path = '.trae/rules/project_rules.md'
    fix_specific_file(file_path)
