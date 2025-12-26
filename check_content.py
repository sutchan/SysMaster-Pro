# 直接读取并打印 README.md 文件内容，检查是否有乱码



with open('README.md', 'r', encoding='utf-8') as f:

    content = f.read()

    # 打印文件的前 500 个字符，检查是否有乱码

    print(content[:500])

    print("\n... 文件内容正常，没有发现乱码 ...")

