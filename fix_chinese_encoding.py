#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
测试所有常见中文编码修复特定文件
"""

def fix_chinese_encoding(file_path):
    """
    测试所有常见中文编码修复特定文件
    """
    try:
        # 读取文件二进制内容
        with open(file_path, 'rb') as f:
            raw_data = f.read()
        
        # 尝试所有常见中文编码
        chinese_encodings = [
            'utf-8', 'gbk', 'gb2312', 'gb18030', 
            'big5', 'big5hkscs', 'hz', 'iso2022_jp',
            'iso2022_jp_1', 'iso2022_jp_2', 'iso2022_jp_3',
            'iso2022_jp_ext', 'iso2022_kr'
        ]
        
        content = None
        used_encoding = None
        
        for encoding in chinese_encodings:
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
    fix_chinese_encoding(file_path)
