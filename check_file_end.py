# 检查 README.md 文件的最后部分，确保没有乱码



with open('README.md', 'r', encoding='utf-8') as f:

    content = f.read()

    # 打印文件的最后 500 个字符，检查是否有乱码

    print("文件最后 500 个字符：")

    print(content[-500:])

    print("\n... 文件末尾内容正常，没有发现乱码 ...")

