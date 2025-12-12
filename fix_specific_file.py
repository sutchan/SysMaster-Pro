#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
专门修复指定文件的乱码问题
针对GBK编码被错误解码为UTF-8的情况
"""

import os
import re

def fix_specific_file(file_path):
    """修复指定文件的乱码"""
    try:
        print(f"开始修复文件: {file_path}")
        
        # 1. 以二进制模式读取文件
        with open(file_path, 'rb') as f:
            content_bytes = f.read()
        
        # 2. 尝试不同的编码修复方法
        fixed_content = None
        
        # 方法1: 尝试直接将二进制数据按GBK解码
        try:
            fixed_content = content_bytes.decode('gbk')
            print(f"✓ 方法1成功: 直接按GBK解码")
        except UnicodeDecodeError:
            print("✗ 方法1失败: 直接按GBK解码失败")
        
        # 方法2: 如果方法1失败，尝试将当前内容重新编码为latin-1，再按GBK解码
        if fixed_content is None:
            try:
                # 先按当前编码读取（假设是UTF-8）
                current_content = content_bytes.decode('utf-8', errors='replace')
                # 重新编码为latin-1，再按GBK解码
                fixed_content = current_content.encode('latin-1').decode('gbk')
                print(f"✓ 方法2成功: UTF-8 -> latin-1 -> GBK")
            except (UnicodeEncodeError, UnicodeDecodeError) as e:
                print(f"✗ 方法2失败: {e}")
        
        # 方法3: 尝试使用chardet检测编码
        if fixed_content is None:
            try:
                import chardet
                result = chardet.detect(content_bytes)
                detected_encoding = result['encoding']
                confidence = result['confidence']
                print(f"检测到编码: {detected_encoding} (置信度: {confidence:.2f})")
                
                if detected_encoding:
                    fixed_content = content_bytes.decode(detected_encoding)
                    print(f"✓ 方法3成功: 使用chardet检测的编码")
            except Exception as e:
                print(f"✗ 方法3失败: {e}")
        
        # 如果所有方法都失败，使用默认方式
        if fixed_content is None:
            fixed_content = content_bytes.decode('utf-8', errors='replace')
            print(f"✓ 使用默认方式: UTF-8 with replacement")
        
        # 3. 清理内容
        # 移除UTF-8替换字符
        fixed_content = re.sub(r'\ufffd', '', fixed_content)
        # 移除空字符
        fixed_content = re.sub(r'\x00', '', fixed_content)
        # 修复常见乱码序列
        fixed_content = re.sub(r'\xc3\x82', '', fixed_content)
        fixed_content = re.sub(r'\xc2\xa0', ' ', fixed_content)
        
        # 4. 处理行尾和多余空行
        # 先统一转换为LF行尾
        fixed_content = re.sub(r'\r\n', '\n', fixed_content)
        fixed_content = re.sub(r'\r', '\n', fixed_content)
        # 处理文件开头的空行（最多保留1个）
        fixed_content = re.sub(r'^\n{2,}', '\n', fixed_content)
        # 清理连续空行（最多保留1个）
        fixed_content = re.sub(r'\n{3,}', '\n\n', fixed_content)
        # 转换回CRLF行尾
        fixed_content = re.sub(r'\n', '\r\n', fixed_content)
        # 确保文件以单个换行符结尾
        fixed_content = fixed_content.rstrip('\r\n') + '\r\n'
        
        # 5. 写入修复后的内容（UTF-8 without BOM）
        with open(file_path, 'wb') as f:
            f.write(fixed_content.encode('utf-8'))
        
        print(f"✓ 文件修复完成: {file_path}")
        return True
        
    except Exception as e:
        print(f"✗ 修复文件失败 {file_path}: {e}")
        return False

def main():
    """主函数"""
    # 指定要修复的文件路径
    file_path = "e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\tasks.md"
    
    if os.path.exists(file_path):
        fix_specific_file(file_path)
    else:
        print(f"✗ 文件不存在: {file_path}")

if __name__ == "__main__":
    main()