import re
import sys

file_path = r'e:\Dropbox\GitHub\SysMaster-Pro\lib\modules\memoryCleaner.dart'

try:
    # 读取文件内容
    with open(file_path, 'rb') as f:
        content_bytes = f.read()

    content = content_bytes.decode('utf-8')

    # 定义替换对
    replacements = [
        (r"throw OperationCanceledError('进程工作集内存清理已ȡ');", r"throw OperationCanceledError('进程工作集内存清理已取消');"),
        (r"LogManager.logInfo('开始清理Windows浏览器缓?, 'MemoryCleaner');", r"LogManager.logInfo('开始清理Windows浏览器缓存', 'MemoryCleaner');"),
        (r"LogManager.logError('Windows特定文件时发生错? $e', 'MemoryCleaner');", r"LogManager.logError('清理Windows特定文件时发生错误: $e', 'MemoryCleaner');"),
        (r"LogManager.logError('Linux特定文件时发生错? $e', 'MemoryCleaner');", r"LogManager.logError('清理Linux特定文件时发生错误: $e', 'MemoryCleaner');"),
        (r"// 是否取消操?", r"// 检查是否取消操作"),
        (r"throw OperationCanceledError('操作已取消');", r"throw OperationCanceledError('操作已取消');"), # 确保这一行没有乱码
    ]

    # 执行替换
    for old, new in replacements:
        content = content.replace(old, new)

    # 确保使用 Unix 换行符
    content = content.replace('\r\n', '\n')

    # 写回文件
    with open(file_path, 'wb') as f:
        f.write(content.encode('utf-8'))
    print("文件处理成功！")
except Exception as e:
    print(f"文件处理失败: {e}", file=sys.stderr)