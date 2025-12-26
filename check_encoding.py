import chardet



# 检查 README.md 文件的编码

with open('README.md', 'rb') as f:

    content = f.read()

    encoding_info = chardet.detect(content)

    print(f"文件编码: {encoding_info['encoding']}")

    print(f"置信度: {encoding_info['confidence']:.2f}")

    print(f"语言: {encoding_info.get('language', '未知')}")

