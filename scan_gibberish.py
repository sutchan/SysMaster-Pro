#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
全面扫描工作区中的乱码文件

此脚本会遍历工作区中的所有文件，检测文件编码，并识别包含乱码内容的文件，
最终生成一份详细的乱码报告。
"""

import os
import re
import chardet
import datetime
from typing import List, Dict, Any

# 排除的目录和文件类型
EXCLUDE_DIRS = [
    '.git', '.trae', 'build', 'dist', 'test', 'node_modules',
    '.vscode', '.idea', '__pycache__', '.dart_tool', 'coverage'
]

EXCLUDE_EXTENSIONS = [
    '.exe', '.dll', '.so', '.dylib', '.o', '.a',  # 可执行文件和库文件
    '.png', '.jpg', '.jpeg', '.gif', '.bmp', '.ico', '.svg',  # 图片文件
    '.pdf', '.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx',  # 文档文件
    '.zip', '.tar', '.gz', '.rar', '.7z', '.tar.gz',  # 压缩文件
    '.db', '.sqlite', '.sqlite3',  # 数据库文件
    '.log', '.tmp', '.temp',  # 日志和临时文件
    '.bin', '.dat', '.cfg', '.ini',  # 二进制和配置文件
    '.pyc', '.pyo', '.pyd',  # Python编译文件
    '.class', '.jar', '.war', '.ear',  # Java相关文件
    '.swf', '.fla',  # Flash文件
    '.psd', '.ai', '.sketch',  # 设计文件
    '.mp3', '.mp4', '.avi', '.mov', '.wmv',  # 音视频文件
    '.iso', '.img',  # 镜像文件
    '.msi', '.msp',  # Windows安装文件
    '.cer', '.pem', '.key', '.crt',  # 证书文件
]

# 乱码检测的正则表达式模式
GIBBERISH_PATTERNS = [
    r'\?{3,}',  # 连续三个或更多问号
    r'�{3,}',  # 连续三个或更多替代字符
    r'[\x80-\xFF]{5,}',  # 连续5个或更多扩展ASCII字符（可能是乱码）
]

# 正常文本模式
NORMAL_PATTERN = r'[\u4e00-\u9fa5\w\s,.!?;:\"\'\[\](){}<>\-_+=~`@#$%^&*|\\/]+'


def is_text_file(file_path: str) -> bool:
    """
    判断文件是否为文本文件

    Args:
        file_path: 文件路径

    Returns:
        bool: 如果是文本文件返回True，否则返回False
    """
    # 检查文件扩展名
    ext = os.path.splitext(file_path)[1].lower()
    if ext in EXCLUDE_EXTENSIONS:
        return False

    # 检查文件内容（前1024字节）
    try:
        with open(file_path, 'rb') as f:
            content = f.read(1024)

        # 如果包含空字节，可能是二进制文件
        if b'\x00' in content:
            return False

        # 尝试解码为UTF-8，如果成功则为文本文件
        content.decode('utf-8', errors='ignore')
        return True
    except Exception:
        return False


def detect_encoding(file_path: str) -> Dict[str, Any]:
    """
    检测文件编码

    Args:
        file_path: 文件路径

    Returns:
        Dict[str, Any]: 包含编码信息的字典
    """
    try:
        with open(file_path, 'rb') as f:
            raw_data = f.read()

        if not raw_data:
            return {'encoding': 'empty', 'confidence': 0.0}

        result = chardet.detect(raw_data)
        return result
    except Exception as e:
        return {'encoding': 'error', 'confidence': 0.0, 'error': str(e)}


def has_gibberish(content: str) -> bool:
    """
    检查内容是否包含乱码

    Args:
        content: 要检查的内容

    Returns:
        bool: 如果包含乱码返回True，否则返回False
    """
    # 查找乱码模式
    for pattern in GIBBERISH_PATTERNS:
        if re.search(pattern, content):
            return True
    return False


def find_gibberish_lines(content: str) -> List[int]:
    """
    查找包含乱码的行号

    Args:
        content: 要检查的内容

    Returns:
        List[int]: 包含乱码的行号列表
    """
    gibberish_lines = []
    lines = content.split('\n')

    for i, line in enumerate(lines, 1):
        if has_gibberish(line):
            gibberish_lines.append(i)

    return gibberish_lines


def get_gibberish_examples(content: str) -> List[str]:
    """
    获取乱码示例

    Args:
        content: 要检查的内容

    Returns:
        List[str]: 乱码示例列表
    """
    examples = []
    for pattern in GIBBERISH_PATTERNS:
        matches = re.findall(pattern, content)
        examples.extend(matches[:3])  # 每个模式取前3个示例
    return examples[:5]  # 总共最多取5个示例


def scan_workspace(root_dir: str) -> List[Dict[str, Any]]:
    """
    扫描整个工作区，查找乱码文件

    Args:
        root_dir: 工作区根目录

    Returns:
        List[Dict[str, Any]]: 乱码文件列表
    """
    gibberish_files = []
    total_files = 0

    print(f"开始扫描工作区: {root_dir}")

    for dirpath, dirnames, filenames in os.walk(root_dir):
        # 排除不需要扫描的目录
        dirnames[:] = [d for d in dirnames if d not in EXCLUDE_DIRS]

        for filename in filenames:
            file_path = os.path.join(dirpath, filename)
            total_files += 1

            # 跳过非文本文件
            if not is_text_file(file_path):
                continue

            try:
                # 检测文件编码
                encoding_info = detect_encoding(file_path)
                encoding = encoding_info['encoding']
                confidence = encoding_info['confidence']

                # 读取文件内容
                with open(file_path, 'r', encoding=encoding, errors='ignore') as f:
                    content = f.read()

                # 检查是否包含乱码
                if has_gibberish(content):
                    # 查找包含乱码的行
                    gibberish_lines = find_gibberish_lines(content)
                    
                    # 获取乱码示例
                    gibberish_examples = get_gibberish_examples(content)

                    # 构建乱码文件信息
                    gibberish_file = {
                        'file_path': file_path,
                        'filename': filename,
                        'encoding': encoding,
                        'confidence': confidence,
                        'gibberish_lines': gibberish_lines,
                        'gibberish_examples': gibberish_examples,
                        'file_size': os.path.getsize(file_path)
                    }

                    gibberish_files.append(gibberish_file)
                    print(f"发现乱码文件: {file_path}")

            except Exception as e:
                print(f"处理文件时出错: {file_path}, 错误: {str(e)}")
                continue

    print(f"扫描完成。总共扫描了 {total_files} 个文件，发现 {len(gibberish_files)} 个乱码文件。")
    return gibberish_files


def generate_gibberish_report(gibberish_files: List[Dict[str, Any]], report_path: str):
    """
    生成乱码报告

    Args:
        gibberish_files: 乱码文件列表
        report_path: 报告保存路径
    """
    total_files = len(gibberish_files)

    # 生成报告内容
    report_content = f"# 工作区乱码文件报告\n\n"
    report_content += f"## 概览\n\n"
    report_content += f"- 扫描日期: {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
    report_content += f"- 乱码文件总数: {total_files}\n\n"

    if total_files > 0:
        report_content += f"## 乱码文件详细信息\n\n"

        for i, gibberish_file in enumerate(gibberish_files, 1):
            report_content += f"### {i}. {gibberish_file['filename']}\n\n"
            report_content += f"- 文件路径: {gibberish_file['file_path']}\n"
            report_content += f"- 文件大小: {gibberish_file['file_size']} 字节\n"
            report_content += f"- 检测编码: {gibberish_file['encoding']} (置信度: {gibberish_file['confidence']:.2f})\n"

            if gibberish_file['gibberish_lines']:
                report_content += f"- 乱码行号: {', '.join(map(str, gibberish_file['gibberish_lines']))}\n"
            else:
                report_content += f"- 乱码行号: 未检测到具体行号\n"

            if gibberish_file['gibberish_examples']:
                report_content += f"- 乱码示例: {', '.join(gibberish_file['gibberish_examples'][:3])}\n\n"
            else:
                report_content += f"- 乱码示例: 无\n\n"

    # 保存报告
    with open(report_path, 'w', encoding='utf-8') as f:
        f.write(report_content)

    print(f"乱码报告已生成: {report_path}")


if __name__ == "__main__":
    # 工作区根目录
    root_dir = os.getcwd()

    # 扫描乱码文件
    gibberish_files = scan_workspace(root_dir)

    # 生成报告路径
    report_filename = f"gibberish_report_{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}.md"
    report_path = os.path.join(root_dir, report_filename)

    # 生成报告
    generate_gibberish_report(gibberish_files, report_path)

    print(f"\n扫描完成！")
    print(f"乱码文件总数: {len(gibberish_files)}")
    print(f"报告已保存至: {report_path}")
