#!/usr/bin/env python3
# 迁移 lib/ 下所有相对导入为 package:sysmaster_pro/... 导入。
# 仅改写以 ./ ../ 或同级相对（无 scheme）开头的 import/export URI。
# 跳过 package:/dart:/http(s): 等绝对导入。
import os, re

LIB = r'E:\Github\SysMaster-Pro\lib'
PKG = 'sysmaster_pro'

imp_re = re.compile(
    r'^(\s*(?:import|export)\s+)([\'"])([^\'"]+)([\'"])(.*)$'
)

total_files = 0
changed_files = 0
changed_lines = 0
skipped_escape = 0

for root, dirs, files in os.walk(LIB):
    for f in files:
        if not f.endswith('.dart'):
            continue
        total_files += 1
        p = os.path.join(root, f)
        rel_file = os.path.relpath(p, LIB)
        out = []
        file_changed = False
        with open(p, encoding='utf-8') as fh:
            for line in fh:
                m = imp_re.match(line)
                if not m:
                    out.append(line)
                    continue
                uri = m.group(3)
                if uri.startswith(('package:', 'dart:', 'http:', '//')):
                    out.append(line)
                    continue
                base = os.path.dirname(rel_file)
                norm_uri = uri.replace('/', os.sep)
                abs_uri = os.path.normpath(os.path.join(base, norm_uri))
                if abs_uri.startswith('..'):
                    # 超出 lib 边界，不安全，保留原样
                    skipped_escape += 1
                    out.append(line)
                    continue
                new_uri = 'package:' + PKG + '/' + abs_uri.replace(os.sep, '/')
                out.append(f"{m.group(1)}{m.group(2)}{new_uri}{m.group(4)}{m.group(5)}\n")
                file_changed = True
                changed_lines += 1
        if file_changed:
            changed_files += 1
            with open(p, 'w', encoding='utf-8') as fh:
                fh.writelines(out)

print(f'total dart files scanned: {total_files}')
print(f'files changed: {changed_files}')
print(f'import/export lines rewritten: {changed_lines}')
print(f'skipped (escaped lib): {skipped_escape}')
