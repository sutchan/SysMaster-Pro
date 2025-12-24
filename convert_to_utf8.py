# 将 README.md 文件转换为明确的 UTF-8 编码



# 读取文件内容

with open('README.md', 'r', encoding='utf-8') as f:

    content = f.read()



# 以明确的 UTF-8 编码写入文件

with open('README.md', 'w', encoding='utf-8') as f:

    f.write(content)



print("README.md 文件已转换为 UTF-8 编码")

