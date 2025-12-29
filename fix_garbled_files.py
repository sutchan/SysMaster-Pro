#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复指定文件的中文乱码问题
"""

import os
import re

# 目标文件列表
files_to_fix = [
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-directory\\specs\\documentation\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-directory\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-directory\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-to-openspec\\specs\\documentation\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-to-openspec\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\archive-docs-to-openspec\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\specs\\progress\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\check-project-progress\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\create-full-review-proposal\\specs\\review\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\create-full-review-proposal\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\create-full-review-proposal\\tasks.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\embed-docs-in-openspec\\specs\\documentation\\spec.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\embed-docs-in-openspec\\proposal.md',
    'e:\\Dropbox\\GitHub\\SysMaster-Pro\\openspec\\changes\\embed-docs-in-openspec\\tasks.md'
]

# 扩展的中文乱码映射表
garbled_map = {
    # 基础乱码修复
    '瀹炴柦': '实现',
    '纭': '确认',
    '鐩綍': '目录',
    '鏂囨。': '文档',
    '鏂囦欢': '文件',
    '鏂扮殑': '新的',
    '浣嶇疆': '位置',
    '鑰冭檻': '考虑',
    '鏄惁': '是否',
    '淇濈暀': '保留',
    '鍘?': '删除',
    '鎴栨坊': '或添',
    '鍔犻噸': '加重',
    '瀹氬悜': '定向',
    '楠岃瘉': '验证',
    '妗ｄ腑': '件中',
    '宸叉洿': '已更',
    '鏂版枃': '新文',
    '缃俊': '相关信',
    '鎭?': '息',
    '鎵€鏈': '所有',
    '夋枃妗': '文件',
    'ｉ摼鎺': '链接',
    'ユ甯': '正常',
    '稿伐浣?': '工作',
    '鏍煎紡': '格式',
    '瑙勮寖': '规范',
    '槑纭': '明确',
    '瓨鍌ㄤ': '存储',
    '綅缃?': '位置',
    '鏃ュ織': '日志',
    '锛岃': '，记',
    '褰曟湰': '本次',
    '娆″彉': '次变',
    '鏇?': '更',
    '鍜?': '和',
    '鐨勬枃': '的文',
    '妗ｅ唴': '件内',
    '瀹瑰畬': '容完',
    '鍏ㄤ竴': '全一',
    '鑷?': '致',
    '锛屾寚': '，指',
    '瀹氭枃': '定文',
    '妗ｇ粺': '件统',
    '涓€瀛': '一存',
    '樺偍鍦': '储在',
    
    # 新发现的乱码
    '瀛樻。': '存储',
    '褰`': '当`',
    '妗ｅ凡': '件已',
    '缁忓畬': '经完',
    '鍏ㄥ祵': '全移',
    '鍙樻洿': '变更',
    '鍘熷洜': '原因',
    '鏍规嵁': '根据',
    '涔嬪墠鐨勬': '之前的检',
    '鏌ワ紝': '查，',
    '宸茬粡': '已经',
    '鍖呭惈': '包含',
    '浜嗕笌': '了与',
    '瀹屽叏': '完全',
    '鐩稿悓的': '一致的',
    '宓屽叆': '嵌入',
    '瀹屾垚': '完成',
    '鍐嶆': '再次',
    '妫€鏌ユ': '检查是',
    '槸鍚堟': '否有',
    '閬楁': '格',
    '紡的': '式的',
    '妗ｆ': '件文',
    '浠跺': '件',
    '瀛樻': '存储',
    '鍒?': '到',
    '鐨?': '的',
    'docs': 'docs',
    '鐩稿悓': '一致',
    '闇€姹傛': '需要进',
    '杩?': '行',
    '灏嗛」': '将项',
    '鐩`': '目`',
    '鐨勬': '的',
    '墍有关': '所有',
    '浠跺瓨': '件存',
    '涓嬬殑': '下的',
    '鍚堥€備': '合适',
    '綅缃': '位置',
    '繚': '保',
    '鐨勭粺': '的统',
    '绠＄悊': '管理',
    '鍜岀淮': '和维',
    '鎶ゃ€?': '护。',
    '鍔熻兘闇€姹?': '功能需求：',
    '1. **瀛': '1. **存',
    '鍑嗗': '准',
    '備綅': '位置',
    '妞ゅ湱': '项目',
    '娲版潻': '进展',
    '娑樺': '情况',
    '閺屻儴': '方面',
    '顫夐懠': '进行',
    '1. 鐟欏': '1. 项',
    '嫯瀵': '目进',
    '栭崺': '度',
    '鐑樻': '情',
    '拱娣': '况',
    '団剝': '分',
    '浼?': '析',
    '鐎涙': '项目',
    '閸愬': '进展',
    '懎顔': '情况',
    '閹绘': '项目',
    '劖顢': '进度',
    '嶉崺': '分析',
    '浠诲姟': '任务',
    '鍩烘湰': '基本',
    '淇℃': '信息',
    '瀛楁': '字段',
    '娓呭崟': '清单',
    '鏍囬': '标识',
    '妗?|': '案 |',
    '瀹屾暣': '完整',
    '瀹℃煡': '审查',
    '缂栧彿': '编号',
    'SPEC-000': 'SPEC-000',
    '鎻愭': '建议',
    '蹇呴』': '必须',
    '绠＄悊': '管理',
    '骞舵': '并',
    '涓€鑷存': '一致',
    '€с€': '性。',
    '骞舵洿': '并更',
    '鏂伴」': '新项目',
    '鍒?': '规',
    '褰撳': '当',
    '墠项目': '前项目',
    '鐩稿': '完',
    
    # 特殊字符修复
    '\ue5c5': '',
    '\ue0bc': '',
    '\ue6e7': '',
    '\ue1c6': '',
    '\ue1bb': '',
    '\ue18a': '',
    '\ue09f': '',
    '\ue6fc': '',
    '\ue686': '',
    '\ue18c': '',
    '\ue190': '',
    '\ue57d': '',
    '\ue50d': '',
    '\ue62c': '',
    
    # 常见短语修复
    '瀛樻。规范': '存储规范',
    '褰`docs`': '当`docs`',
    '妗ｅ凡缁忓畬鍏ㄥ祵鍏?': '件已经完全移',
    '鍏ㄥ祵鍏ュ埌': '完全移入到',
    '鍙樻洿锛氬瓨妗ｅ凡宓屽叆鍒?': '变更：文件已嵌入到',
    '鏍规嵁涔嬪墠鐨勬鏌ワ紝': '根据之前的检查，',
    '宸茬粡鍖呭惈浜嗕笌': '已经包含了与',
    '瀹屽叏鐩稿悓的': '完全一致的',
    '1. 确认文档宓屽叆瀹屾垚': '1. 确认文档嵌入完成',
    '鍐嶆确认': '再次确认',
    '妗ｄ腑': '件中',
    '妫€鏌ユ槸鍚堟鏍镐綅缃?': '检查是否有合适位置',
    '闇€姹傛杩?': '需要进行',
    '灏嗛」鐩`docs`': '将项目`docs`',
    '鐨勬墍有关浠跺瓨妗?': '的所有文件存',
    '鍚堥€備綅缃?': '合适位置',
    '纭繚文档鐨勭粺涓€绠＄悊': '确保文档的统一管理',
    '鍑嗗瀛樻。目录': '准备存储目录',
    '鍦`openspec`': '在`openspec`',
    '目录涓嬪垱寤': '目录下创建',
    '瀛愮洰褰?': '子目录',
    '浠诲姟鍩烘湰淇℃伅': '任务基本信息',
    '瀛楁鍐呭': '字段内容',
    '浠诲姟娓呭崟鏍囬': '任务清单标识',
    '瀹屾暣项目瀹℃煡规范': '完整项目审查规范',
    '规范缂栧彿': '规范编号',
    '鎻愭鍩烘湰淇℃伅': '建议基本信息',
    '鎻愭缂栧彿': '建议编号',
    '蹇呴』明确指定文档统一存储在': '必须明确指定文档统一存储在',
    '纭繚规范涓庢文档的涓€鑷存€с': '确保规范与文档的一致性',
    '鍙樻洿锛氱‘璁?': '变更：确认',
    '骞舵洿鏂伴」项目鍒?': '并更新项目规',
    '褰撳墠项目': '当前项目',
    '鐩稿悓': '一致',
    
    # 修复重复字符
    '本次次': '本次',
    '次变更': '变更',
}

print("开始修复指定文件的中文乱码...")
print("=" * 60)

fixed_count = 0

for file_path in files_to_fix:
    print(f"\n处理文件: {file_path}")
    
    try:
        # 读取文件内容
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 修复乱码
        fixed_content = content
        for garbled, correct in garbled_map.items():
            fixed_content = fixed_content.replace(garbled, correct)
        
        # 额外的清理：移除不可见字符
        # 移除所有控制字符，除了换行和制表符
        fixed_content = re.sub(r'[\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f]', '', fixed_content)
        
        # 只有当内容发生变化时才写入文件
        if fixed_content != content:
            with open(file_path, 'w', encoding='utf-8', newline='') as f:
                f.write(fixed_content)
            fixed_count += 1
            print(f"  ✅ 已修复中文乱码")
        else:
            print(f"  ✅ 文件已经符合要求")
    except Exception as e:
        print(f"  ❌ 处理文件时出错: {e}")

print(f"\n" + "=" * 60)
print(f"修复完成!")
print(f"总文件数: {len(files_to_fix)}")
print(f"已修复文件数: {fixed_count}")
print(f"未修复文件数: {len(files_to_fix) - fixed_count}")
