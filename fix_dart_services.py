#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复Dart服务文件中的乱码问题
确保所有文件使用UTF-8无BOM格式和Unix LF换行符
"""

import os
import chardet

# 要修复的文件列表
FILES_TO_FIX = [
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\file_operation_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\maintenance_task.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\memory_cleanup_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\network_diagnostic_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\port_monitor_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\process_analyzer_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\process_manager_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\settings_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\startup_manager_service.dart',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\lib\\services\\system_optimizer_service.dart'
]

def detect_encoding(file_path):
    """
    检测文件编码
    """
    with open(file_path, 'rb') as f:
        raw_data = f.read()
    
    # 检测编码
    result = chardet.detect(raw_data)
    encoding = result['encoding']
    confidence = result['confidence']
    
    # 对于低置信度的结果，尝试使用常见编码
    if confidence < 0.7:
        print(f"警告: {file_path} 编码检测置信度低 ({confidence:.2f})，尝试使用常见编码")
        for enc in ['utf-8', 'gbk', 'gb2312', 'gb18030', 'big5']:
            try:
                raw_data.decode(enc)
                print(f"  尝试成功: {enc}")
                return enc
            except UnicodeDecodeError:
                continue
        return 'utf-8'  # 最后尝试UTF-8
    
    return encoding

def fix_file_encoding(file_path):
    """
    修复文件编码，确保UTF-8无BOM格式和Unix LF换行符
    """
    print(f"处理文件: {file_path}")
    
    # 检测文件编码
    encoding = detect_encoding(file_path)
    print(f"  检测到编码: {encoding}")
    
    # 读取文件内容
    with open(file_path, 'r', encoding=encoding, errors='replace') as f:
        content = f.read()
    
    # 修复换行符（将CRLF转换为LF）
    content = content.replace('\r\n', '\n')
    
    # 移除BOM（如果存在）
    if content.startswith('\ufeff'):
        content = content[1:]
    
    # 写入文件（UTF-8无BOM格式，LF换行符）
    with open(file_path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(content)
    
    print(f"  修复完成: UTF-8无BOM, LF换行符")
    return True

def main():
    """
    主函数
    """
    print("开始修复Dart服务文件乱码...")
    print("=" * 60)
    
    success_count = 0
    total_files = len(FILES_TO_FIX)
    
    for file_path in FILES_TO_FIX:
        if os.path.exists(file_path):
            if fix_file_encoding(file_path):
                success_count += 1
        else:
            print(f"警告: 文件不存在: {file_path}")
    
    print("=" * 60)
    print(f"修复完成! 成功: {success_count}/{total_files}")

if __name__ == "__main__":
    main()
