import re
import sys

file_path = r'e:\Dropbox\GitHub\SysMaster-Pro\lib\modules\memoryCleaner.dart'

def advanced_clean_garbled_text(text):
    """
    高级清理文本中的乱码。
    这个函数会尝试修复常见的字符丢失和错误合并问题。
    """
    cleaned_text = text

    # 移除Unicode替换字符 (U+FFFD)
    cleaned_text = cleaned_text.replace('', '')

    # 修复常见的字符丢失和错误合并问题
    # 注意：这里的替换顺序很重要，更具体的替换应该放在前面
    replacements = {
        # 修复LogManager.logError
        'LogManager.logEror': 'LogManager.logError',
        # 修复_cleanProcessWorkingSet
        '_cleanProcesWorkingSet': '_cleanProcessWorkingSet',
        # 修复OperationCanceledError
        'OperationCanceledEror': 'OperationCanceledError',
        # 修复常见的中文词语
        '系统服务缓存': '系统服务缓存',
        '进程工作集内存': '进程工作集内存',
        '清理理': '清理',
        '操存': '操作',
        '内存存': '内存',
        '已取消': '已取消',
        '检查是否取消操作': '检查是否取消操作',
        'Windows特定文件时发生错误': 'Windows特定文件时发生错误',
        'Linux特定文件时发生错误': 'Linux特定文件时发生错误',
        '开始清理Windows浏览器缓存': '开始清理Windows浏览器缓存',
        '成存': '成功',
        '内存存': '内存清理失败',
        '系统服务缓存': '清理系统服务缓存失败',
        '进程工作集内存存': '清理进程工作集内存',
        '开始清理进程工作集内存清理失败': '开始清理进程工作集内存',
        '是否取消操存': '检查是否取消操作',
        '进程工作集内存清理失败清理已取消': '进程工作集内存清理已取消',
        'Windows上使用多种方法尝试清理进程工作集内存清理失败，确保至少一种方法成存': 'Windows上使用多种方法尝试清理进程工作集内存，确保至少一种方法成功',
        '进程内存清理失败': '进程内存清理失败',
        'Windows内存置内存清理失败优化': 'Windows内存置内存优化',
        # 更多根据实际情况添加的替换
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
    cleaned_content = advanced_clean_garbled_text(content)

    # 确保使用 Unix 换行符
    cleaned_content = cleaned_content.replace('\r\n', '\n')

    # 写回文件
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(cleaned_content)
    print("高级乱码清理成功！")
except Exception as e:
    print(f"高级乱码清理失败: {e}", file=sys.stderr)