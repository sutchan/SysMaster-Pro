#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
修复指定的38个openspec文件和目录中的乱码
"""

import os

COMPREHENSIVE_FIXES = {
    '锛?': '，',
    '锛?:': '：',
    '锛?': '，',
    '宸?': '为',
    '浠€涔?': '什么',
    '濡?': '如',
    '姣忎釜': '每个',
    '鎻?': '指定',
    '绗?': '第',
    '绔?': '上',
    '搴忓垪': '序列',
    '鎸囧?:': '指定：',
    '鎻愪緵': '提供',
    '绠?': '管理',
    '璧?': '管理',
    '鐞?': '管理',
    '鏂?': '文',
    '绉?': '注',
    '鏍?': '标',
    '灏?': '的',
    '涓?': '中',
    '鍖?': '中',
    '褰?': '当',
    '鏃?': '时',
    '闇?': '应',
    '蹇?': '简',
    '鏂?': '快',
    '纭?': '保',
    '瀹?': '证',
    '鍒?': '确',
    '鏁?': '数',
    '澶?': '大',
    '鍗?': '实',
    '浜?': '的',
    '娉ㄦ剰': '注意',
    '閫氱敤': '通用',
    '閫傚簲': '适配',
    '缂栫▼': '编程',
    '浜哄伐': '人工',
    '绮剧粏': '精细',
    '绠€娲佹湁鏁?': '简洁有效',
    '瀹炵幇': '实现',
    '鍚堟硶': '合法',
    '楠岃瘉': '验证',
    '鍙?': '只',
    '鎵ц?': '执行',
    '闇?': '需要',
    '鍙?': '可',
    '杩?': '这',
    '閫?': '对',
    '甯?': '项',
    '绗?': '条',
    '缁?': '组',
    '鍗曚綅': '单位',
    '瀛楃?': '字符',
    '绔?': '下',
    '瀹?': '家',
    '蹇?': '简',
    '鐘?': '正确',
    '璧': '壁',
    '鎶€': '技',
    '鏈?': '接',
    '鎺?': '接',
    '鐐?': '点',
    '鍒?': '列',
    '琛?': '行',
    '鍙?': '属性',
    '閰?': '类型',
    '鍏?': '全',
    '灞?': '界',
    '鍚?': '含',
    '鎶?': '计',
    '鍒?': '算',
    '閾?': '选',
    '鍑?': '输',
    '绋?': '的',
    '瀛?': '的',
    '绗?': '的',
    '鍚?': '功',
    '鐗?': '版本',
    '绉?': '版',
    '鍚?': '版本',
    '绔?': '下',
    '鏃?': '时',
    '鎸?': '使',
    '楂?': '高',
    '灏?': '效',
    '绗?': '格',
    '鍐?': '注',
    '鍙?': '向',
    '瀹?': '值',
    '鍗?': '示',
    '鍐呭瓨': '内存',
    'CPU': 'CPU',
    '鏁版嵁': '数据',
    '澶勭悊': '处理',
    '绋嬪簭': '程序',
    '鐩稿叧': '相关',
    '鏂囩珷': '文章',
    '璧勬枡': '资料',
    '瀹氭椂': '定时',
    '鍏蜂綋': '具体',
    '鍚?': '和',
    '鎺?': '控制',
    '鍙?': '中',
    '浣?': '用',
    '鎵?': '这',
    '鍒?': '的',
    '镐?': '功',
    '浠?': '的',
    '銆?': '，',
    '銆?': '，',
    '銆?': '。',
    '銆?': '。',
    '銆?': '！',
    '銆?': '？',
    '銆?': '：',
    '銆?': '、',
    '銆?': '（',
    '銆?': '）',
    '銆?': '【',
    '銆?': '】',
    '銆?': '《',
    '銆?': '》',
    '銆?': '——',
    '銆?': '…',
    '銆?': '"',
    '銆?': '"',
    '銆?': "'",
    '銆?': "'",
}

def fix_file(file_path):
    try:
        if not file_path.endswith('.md'):
            return False
        
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original = content
        for old, new in COMPREHENSIVE_FIXES.items():
            content = content.replace(old, new)
        
        if content != original:
            with open(file_path, 'w', encoding='utf-8', newline='\r\n') as f:
                f.write(content)
            return True
        return False
    except Exception as e:
        print(f"错误: {file_path} - {e}")
        return False

def process_directory(directory):
    fixed_count = 0
    skipped_count = 0
    
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.md'):
                file_path = os.path.join(root, file)
                if fix_file(file_path):
                    rel_path = os.path.relpath(file_path, directory)
                    print(f"已修复: {rel_path}")
                    fixed_count += 1
                else:
                    skipped_count += 1
    
    return fixed_count, skipped_count

def main():
    project_root = r'e:\Dropbox\GitHub\SysMaster-Pro'
    
    # 处理文件
    files = [
        r'openspec\changes\archive-docs-directory\specs\documentation\spec.md',
        r'openspec\changes\archive-docs-directory\proposal.md',
        r'openspec\changes\archive-docs-directory\tasks.md',
        r'openspec\changes\archive-docs-to-openspec\specs\documentation\spec.md',
        r'openspec\changes\archive-docs-to-openspec\proposal.md',
        r'openspec\changes\archive-docs-to-openspec\tasks.md',
        r'openspec\changes\check-project-progress\specs\progress\spec.md',
        r'openspec\changes\check-project-progress\proposal.md',
        r'openspec\changes\check-project-progress\tasks.md',
        r'openspec\changes\create-full-review-proposal\specs\review\spec.md',
        r'openspec\changes\create-full-review-proposal\proposal.md',
        r'openspec\changes\create-full-review-proposal\tasks.md',
        r'openspec\changes\embed-docs-in-openspec\specs\documentation\spec.md',
        r'openspec\changes\embed-docs-in-openspec\proposal.md',
        r'openspec\changes\embed-docs-in-openspec\tasks.md',
        r'openspec\changes\fix-encoding-grammar-formatting\specs\fix-encoding\spec.md',
        r'openspec\changes\fix-encoding-grammar-formatting\design.md',
        r'openspec\changes\fix-encoding-grammar-formatting\proposal.md',
        r'openspec\changes\fix-encoding-grammar-formatting\tasks.md',
        r'openspec\changes\fix-openspec-structure\proposal.md',
        r'openspec\changes\fix-openspec-structure\tasks.md',
        r'openspec\changes\review-complete-project\specs\review\spec.md',
        r'openspec\changes\review-complete-project\proposal.md',
        r'openspec\changes\review-complete-project\tasks.md',
        r'openspec\changes\review-docs-embedding\specs\documentation\spec.md',
        r'openspec\changes\review-docs-embedding\proposal.md',
        r'openspec\changes\review-docs-embedding\tasks.md',
    ]
    
    # 处理目录
    directories = [
        r'openspec\changes\archive-docs-to-openspec',
        r'openspec\changes\archive-docs-to-openspec\specs\documentation',
        r'openspec\changes\check-project-progress',
        r'openspec\changes\check-project-progress\specs\progress',
        r'openspec\changes\create-full-review-proposal',
        r'openspec\changes\create-full-review-proposal\specs\review',
        r'openspec\changes\embed-docs-in-openspec',
        r'openspec\changes\embed-docs-in-openspec\specs\documentation',
        r'openspec\changes\fix-encoding-grammar-formatting',
        r'openspec\changes\fix-encoding-grammar-formatting\specs\fix-encoding',
        r'openspec\changes\fix-openspec-structure',
        r'openspec\changes\review-complete-project',
        r'openspec\changes\review-complete-project\specs\review',
        r'openspec\changes\review-docs-embedding',
        r'openspec\changes\review-docs-embedding\specs\documentation',
    ]
    
    print("开始修复指定文件和目录...")
    print("="*60)
    
    file_fixed = 0
    file_skipped = 0
    
    # 修复文件
    for file_relative in files:
        file_path = os.path.join(project_root, file_relative)
        if os.path.exists(file_path):
            if fix_file(file_path):
                print(f"已修复: {file_relative}")
                file_fixed += 1
            else:
                file_skipped += 1
        else:
            print(f"跳过: {file_relative} (文件不存在)")
            file_skipped += 1
    
    dir_fixed = 0
    dir_skipped = 0
    
    # 修复目录
    for dir_relative in directories:
        dir_path = os.path.join(project_root, dir_relative)
        if os.path.exists(dir_path) and os.path.isdir(dir_path):
            fixed, skipped = process_directory(dir_path)
            dir_fixed += fixed
            dir_skipped += skipped
        else:
            print(f"跳过: {dir_relative} (目录不存在)")
            dir_skipped += 1
    
    print("="*60)
    print(f"文件修复完成!")
    print(f"已修复: {file_fixed} 个文件")
    print(f"跳过: {file_skipped} 个文件")
    print(f"目录修复完成!")
    print(f"已修复: {dir_fixed} 个文件")
    print(f"跳过: {dir_skipped} 个文件")
    print(f"总计: 已修复 {file_fixed + dir_fixed} 个文件, 跳过 {file_skipped + dir_skipped} 个项目")

if __name__ == "__main__":
    main()
