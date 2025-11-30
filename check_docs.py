import os
import chardet

def check_file(file_path):
    """检查文件的编码和换行符"""
    with open(file_path, 'rb') as f:
        content = f.read()
    
    # 检测编码
    encoding = chardet.detect(content)['encoding']
    
    # 检查是否有BOM
    has_bom = content.startswith(b'\xef\xbb\xbf')
    
    # 检查换行符
    has_crlf = b'\r\n' in content
    has_lf = b'\n' in content
    
    return {
        'file': file_path,
        'encoding': encoding,
        'has_bom': has_bom,
        'line_endings': 'CRLF' if has_crlf else 'LF' if has_lf else 'Unknown'
    }

def main():
    """主函数，检查所有文档文件"""
    docs_dir = 'e:\\Dropbox\\GitHub\\SysMaster-Pro\\docs'
    issues = []
    
    for root, dirs, files in os.walk(docs_dir):
        for file in files:
            if file.endswith('.md'):
                file_path = os.path.join(root, file)
                result = check_file(file_path)
                
                # 检查是否符合要求：UTF-8无BOM，Unix LF
                if (result['encoding'] != 'utf-8' or 
                    result['has_bom'] or 
                    result['line_endings'] != 'LF'):
                    issues.append(result)
    
    # 输出结果
    print('Found issues with encoding/line endings:')
    for issue in issues:
        print(f"File: {issue['file']}, Encoding: {issue['encoding']}, BOM: {issue['has_bom']}, Line endings: {issue['line_endings']}")
    
    print(f'Total issues: {len(issues)}')
    return len(issues)

if __name__ == '__main__':
    main()
