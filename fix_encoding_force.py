#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
强大的文件编码修复工具
专门处理中文乱码问题
"""

import os
import re

def force_fix_encoding(file_path):
    """强制修复文件编码"""
    try:
        print(f"\n=== 开始修复文件: {file_path} ===")
        
        # 1. 读取文件二进制内容
        with open(file_path, 'rb') as f:
            binary_content = f.read()
        
        # 2. 尝试多种编码修复策略
        strategies = [
            ("UTF-8 with replace", lambda: binary_content.decode('utf-8', errors='replace')),
            ("GBK", lambda: binary_content.decode('gbk')),
            ("GB2312", lambda: binary_content.decode('gb2312')),
            ("Big5", lambda: binary_content.decode('big5')),
            ("Latin-1", lambda: binary_content.decode('latin-1')),
            ("UTF-16", lambda: binary_content.decode('utf-16')),
            ("UTF-16LE", lambda: binary_content.decode('utf-16le')),
            ("UTF-16BE", lambda: binary_content.decode('utf-16be')),
        ]
        
        results = []
        
        for name, strategy in strategies:
            try:
                result = strategy()
                # 统计中文字符比例
                chinese_chars = len(re.findall(r'[\u4e00-\u9fff]', result))
                total_chars = len(result)
                chinese_ratio = chinese_chars / total_chars if total_chars > 0 else 0
                
                # 统计乱码字符比例
                garbled_chars = len(re.findall(r'[\ufffd]', result))
                garbled_ratio = garbled_chars / total_chars if total_chars > 0 else 0
                
                results.append((name, result, chinese_ratio, garbled_ratio))
                print(f"✓ 策略 '{name}' 执行成功 - 中文比例: {chinese_ratio:.2%}, 乱码比例: {garbled_ratio:.2%}")
            except Exception as e:
                print(f"✗ 策略 '{name}' 执行失败: {e}")
        
        # 3. 选择最佳结果
        # 优先选择中文比例高且乱码比例低的结果
        best_result = None
        best_score = -1
        
        for name, result, chinese_ratio, garbled_ratio in results:
            # 计算得分：中文比例高，乱码比例低
            score = chinese_ratio - garbled_ratio
            if score > best_score:
                best_score = score
                best_result = (name, result)
        
        if best_result:
            best_name, fixed_content = best_result
            print(f"\n✓ 选择最佳策略: {best_name} (得分: {best_score:.2f})")
            
            # 4. 清理内容
            # 移除UTF-8替换字符
            fixed_content = re.sub(r'\ufffd', '', fixed_content)
            # 移除空字符
            fixed_content = re.sub(r'\x00', '', fixed_content)
            # 修复常见乱码序列
            fixed_content = re.sub(r'\xc3\x82', '', fixed_content)
            fixed_content = re.sub(r'\xc2\xa0', ' ', fixed_content)
            
            # 5. 处理行尾和多余空行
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
            
            # 6. 写入修复后的内容
            with open(file_path, 'wb') as f:
                f.write(fixed_content.encode('utf-8'))
            
            print(f"✓ 文件修复完成并保存")
            return True
        else:
            print(f"✗ 所有修复策略都失败了")
            return False
            
    except Exception as e:
        print(f"✗ 修复过程中发生错误: {e}")
        return False

def main():
    """主函数"""
    # 指定要修复的文件
    file_path = "e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\tasks.md"
    
    if os.path.exists(file_path):
        force_fix_encoding(file_path)
        
        # 验证修复结果
        print(f"\n=== 验证修复结果 ===")
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 显示文件开头内容
        print("\n文件开头内容:")
        print("-" * 50)
        print(content[:500])
        print("-" * 50)
        
        # 统计中文字符比例
        chinese_chars = len(re.findall(r'[\u4e00-\u9fff]', content))
        total_chars = len(content)
        chinese_ratio = chinese_chars / total_chars if total_chars > 0 else 0
        print(f"\n修复后中文比例: {chinese_ratio:.2%}")
        
        # 检查是否还有乱码
        garbled_chars = len(re.findall(r'[\ufffd]', content))
        print(f"修复后乱码字符数: {garbled_chars}")
        
        if garbled_chars == 0 and chinese_ratio > 0.5:
            print("\n✅ 修复成功！")
        else:
            print("\n⚠️  修复可能不完整，请检查文件内容")
    else:
        print(f"❌ 文件不存在: {file_path}")

if __name__ == "__main__":
    main()