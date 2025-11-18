import re
import sys

file_path = r'e:\Dropbox\GitHub\SysMaster-Pro\lib\modules\memoryCleaner.dart'

def clean_garbled_text(text):
    """
    尝试清理文本中的乱码。
    这个函数会移除Unicode替换字符，并尝试恢复原始的英文字符和中文字符。
    """
    # 移除Unicode替换字符 (U+FFFD)
    cleaned_text = text.replace('', '')

    # 替换常见的乱码模式为正确的中文
    replacements = {
        '系统服务缓存': '系统服务缓存',
        '进程工作集内存': '进程工作集内存',
        '清理理': '清理',
        '操存': '操作',
        '内存存': '内存',
        '内存存': '内存',
        '已取消': '已取消',
        '检查是否取消操作': '检查是否取消操作',
        'Windows特定文件时发生错误': 'Windows特定文件时发生错误',
        'Linux特定文件时发生错误': 'Linux特定文件时发生错误',
        '开始清理Windows浏览器缓存': '开始清理Windows浏览器缓存',
        '成存': '成功',
        '内存存': '内存清理失败',
        # 可以根据需要添加更多替换规则
    }

    for old, new in replacements.items():
        cleaned_text = cleaned_text.replace(old, new)

    # 移除连续重复的字符，例如 '清理理' 变为 '清理'
    cleaned_text = re.sub(r'(.)\1+', r'\1', cleaned_text)

    return cleaned_text

try:
    # 读取文件内容
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # 对整个文件内容进行清理
    cleaned_content = clean_garbled_text(content)

    # 确保使用 Unix 换行符
    cleaned_content = cleaned_content.replace('\r\n', '\n')

    # 写回文件
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(cleaned_content)
    print("乱码清理成功！")
except Exception as e:
    print(f"乱码清理失败: {e}", file=sys.stderr)