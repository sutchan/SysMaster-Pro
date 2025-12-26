#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
扫描所有非UTF-8编码的文件
"""

import os
from charset_normalizer import detect

def scan_file(file_path):
    """
    扫描单个文件的编码
    :param file_path: 文件路径
    :return: 编码信息
    """
    try:
        with open(file_path, 'rb') as f:
            content = f.read()

        result = detect(content)
        encoding = result.get('encoding', 'unknown')
        confidence = result.get('confidence', 0.0) or 0.0  # 处理None情况

        return {
            'file_path': file_path,
            'encoding': encoding,
            'confidence': confidence
        }

    except Exception as e:
        return {
            'file_path': file_path,
            'encoding': 'error',
            'confidence': 0.0,
            'error': str(e)
        }

def main():
    """
    主函数
    """
    project_root = r'e:\Dropbox\GitHub\SysMaster-Pro'
    non_utf8_files = []

    # 遍历所有文件
    for root, _, files in os.walk(project_root):
        # 跳过不需要检查的目录
        if any(exclude_dir in root for exclude_dir in ['build', 'dist', '.git', '.trae', 'test']):
            continue

        for file in files:
            # 只处理文本文件
            if not file.endswith(('.dart', '.md', '.py', '.yaml', '.yml', '.json', '.txt', '.toml')):
                continue

            file_path = os.path.join(root, file)
            result = scan_file(file_path)

            # 检查是否为非UTF-8编码（ASCII和UTF-8-SIG视为UTF-8的子集）
            if result['encoding'] not in ['utf-8', 'ascii', 'UTF-8-SIG'] and result['encoding'] != 'error':
                non_utf8_files.append(result)

    # 输出结果
    if non_utf8_files:
        print(f"发现 {len(non_utf8_files)} 个非UTF-8编码的文件：")
        for file in non_utf8_files:
            print(f"- {file['file_path']} (编码: {file['encoding']}, 置信度: {file['confidence']:.2f})")

        # 将结果保存到文件
        with open('non_utf8_files.txt', 'w', encoding='utf-8') as f:
            for file in non_utf8_files:
                f.write(f"{file['file_path']}|{file['encoding']}|{file['confidence']}\n")
        print("\n结果已保存到 non_utf8_files.txt")
    else:
        print("未发现非UTF-8编码的文件。")

if __name__ == "__main__":
    main()
