#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
验证乱码修复结果
"""

import os
import re

def verify_file(file_path):
    """验证文件是否还有乱码"""
    print(f"\n验证文件: {file_path}")

    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # 检测乱码模式
        gibberish_patterns = [
            r'\?{3,}',  # 连续三个以上问号
            r'\□{3,}',  # 连续三个以上方块
            r'[\ufffd]{3,}',  # 连续三个以上替换字符
        ]

        has_gibberish = False
        for pattern in gibberish_patterns:
            matches = list(re.finditer(pattern, content))
            if matches:
                has_gibberish = True
                print(f"发现乱码模式: {pattern}，出现 {len(matches)} 次")
                for match in matches[:3]:
                    start = max(0, match.start() - 20)
                    end = min(len(content), match.end() + 20)
                    print(f"  上下文: {content[start:end]}")

        if not has_gibberish:
            print("验证通过，未发现乱码")
            return True
        else:
            print("验证失败，仍存在乱码")
            return False
    except Exception as e:
        print(f"验证出错: {e}")
        return False

def main():
    """主函数"""
    files_to_verify = [
        "README.md",
        "openspec/changes/check-project-progress/specs/progress/spec.md"
    ]

    all_passed = True
    for file_path in files_to_verify:
        if os.path.exists(file_path):
            if not verify_file(file_path):
                all_passed = False
        else:
            print(f"文件不存在: {file_path}")
            all_passed = False

    if all_passed:
        print("\n🎉 所有文件验证通过，乱码问题已彻底解决！")
    else:
        print("\n❌ 部分文件验证失败，仍存在乱码问题")

if __name__ == "__main__":
    main()
