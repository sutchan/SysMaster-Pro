import os
import glob

def convert_to_utf8(file_path):
    """将文件转换为 UTF-8 编码"""
    encodings = ['utf-8', 'gbk', 'gb2312', 'big5', 'latin-1']

    for encoding in encodings:
        try:
            # 以二进制模式读取文件内容
            with open(file_path, 'rb') as f:
                binary_content = f.read()

            # 尝试解码
            content = binary_content.decode(encoding)

            # 以明确的 UTF-8 编码写入文件
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)

            print(f"{file_path} ({encoding}) 已转换为 UTF-8 编码")
            return True
        except UnicodeDecodeError:
            continue
        except Exception as e:
            print(f"转换 {file_path} 失败 ({encoding}): {e}")
            continue

    print(f"转换 {file_path} 失败: 无法识别编码")
    return False

def main():
    """主函数"""
    # 转换测试文档
    test_docs = glob.glob("openspec/specs/testing/*.md")

    # 转换用户指南
    user_guide = "docs/user-guide/user_guide.md"
    if os.path.exists(user_guide):
        test_docs.append(user_guide)

    print(f"找到 {len(test_docs)} 个文件需要转换")

    success_count = 0
    for file_path in test_docs:
        if convert_to_utf8(file_path):
            success_count += 1

    print(f"转换完成，成功 {success_count}/{len(test_docs)} 个文件")

if __name__ == "__main__":
    main()



