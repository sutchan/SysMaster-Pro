#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
强制使用GBK编码修复特定文件
"""

def fix_gbk_file(file_path):
    """
    强制使用GBK编码修复特定文件
    """
    try:
        # 读取文件二进制内容
        with open(file_path, 'rb') as f:
            raw_data = f.read()
        
        # 强制使用GBK解码
        content = raw_data.decode('gbk')
        print(f"成功使用 GBK 解码文件")
        
        # 统一行尾为LF
        content = content.replace('\r\n', '\n').replace('\r', '\n')
        
        # 写入UTF-8无BOM
        with open(file_path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(content)
        
        print(f"已修复: {file_path} (强制使用GBK编码)")
        return True
    except Exception as e:
        print(f"修复文件 {file_path} 时出错: {e}")
        return False

if __name__ == "__main__":
    file_path = '.trae/rules/project_rules.md'
    fix_gbk_file(file_path)
