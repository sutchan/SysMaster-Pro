#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
最终乱码修复脚本
"""

import os
import chardet

def fix_file(file_path):
    """修复单个文件的乱码"""
    print(f"\n修复文件: {file_path}")
    
    try:
        # 读取文件内容
        with open(file_path, 'rb') as f:
            content = f.read()
        
        # 检测编码
        result = chardet.detect(content)
        encoding = result['encoding']
        confidence = result['confidence']
        print(f"当前编码: {encoding}, 置信度: {confidence:.2f}")
        
        # 修复逻辑：将乱码字符串用 Latin-1 编码回原始字节，再用 UTF-8 正确解码
        fixed_content = content.decode('latin-1').encode('latin-1').decode('utf-8')
        
        # 写入修复后的文件
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(fixed_content)
        
        print(f"修复成功，文件大小: {len(fixed_content)} 字节")
        return True
    except Exception as e:
        print(f"修复失败: {e}")
        return False

def main():
    """主函数"""
    # 修复 README.md
    readme_path = "README.md"
    if os.path.exists(readme_path):
        fix_file(readme_path)
    
    # 修复 spec.md
    spec_path = "openspec/changes/check-project-progress/specs/progress/spec.md"
    if os.path.exists(spec_path):
        fix_file(spec_path)
    
    print("\n修复完成！")

if __name__ == "__main__":
    main()
