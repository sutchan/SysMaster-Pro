/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：TranslationManager.cs
// 文件功能：翻译管理模块，负责应用程序的国际化和本地化
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

namespace SysMasterPro.Utils
{
    /// <summary>
    /// 翻译管理器，用于处理应用程序的国际化和本地化
    /// </summary>
    public class TranslationManager
    {
        private static TranslationManager? instance = null;
        private Dictionary<string, string> translations = new Dictionary<string, string>();
        private CultureInfo currentCulture = CultureInfo.CurrentUICulture;

        /// <summary>
        /// 获取翻译管理器的单例实例
        /// </summary>
        public static TranslationManager Instance
        {
            get
            {
                if (instance == null)
                {
                    instance = new TranslationManager();
                }
                return instance;
            }
        }

        /// <summary>
        /// 当前使用的文化信息
        /// </summary>
        public CultureInfo CurrentCulture
        {
            get { return currentCulture; }
            set
            {
                currentCulture = value;
                LoadTranslations();
            }
        }

        private TranslationManager()
        {
            LoadTranslations();
        }

        /// <summary>
        /// 加载指定语言的翻译文件
        /// </summary>
        public void LoadTranslations()
        {
            translations.Clear();

            string languagesDir = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "languages");
            string poFilePath = Path.Combine(languagesDir, $"strings.{currentCulture.TwoLetterISOLanguageName}.po");
            
            // 如果没有对应语言的翻译文件，使用默认翻译
            if (!File.Exists(poFilePath))
            {
                return;
            }

            try
            {
                string[] lines = File.ReadAllLines(poFilePath, Encoding.UTF8);
                string? currentMsgid = null;
                StringBuilder currentMsgstr = new StringBuilder();
                bool inMsgstr = false;

                foreach (string line in lines)
                {
                    string trimmedLine = line.Trim();

                    // 跳过注释和空行
                    if (trimmedLine.StartsWith('#') || string.IsNullOrEmpty(trimmedLine))
                    {
                        continue;
                    }

                    // 处理msgid
                    if (trimmedLine.StartsWith("msgid "))
                    {
                        if (currentMsgid != null && inMsgstr)
                        {
                            // 保存上一个翻译对
                            translations[currentMsgid] = currentMsgstr.ToString();
                            currentMsgstr.Clear();
                        }
                        currentMsgid = ExtractString(trimmedLine.Substring(6));
                        inMsgstr = false;
                    }
                    // 处理msgstr
                    else if (trimmedLine.StartsWith("msgstr "))
                    {
                        currentMsgstr.Append(ExtractString(trimmedLine.Substring(7)));
                        inMsgstr = true;
                    }
                    // 处理多行字符串
                    else if (inMsgstr && trimmedLine.StartsWith('"') && trimmedLine.EndsWith('"'))
                    {
                        currentMsgstr.Append(ExtractString(trimmedLine));
                    }
                }

                // 保存最后一个翻译对
                if (currentMsgid != null && inMsgstr)
                {
                    translations[currentMsgid] = currentMsgstr.ToString();
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("加载翻译文件时出错: " + ex.Message);
            }
        }

        /// <summary>
        /// 从带引号的字符串中提取内容
        /// </summary>
        /// <param name="quotedString">带引号的字符串</param>
        /// <returns>提取的内容</returns>
        private string ExtractString(string quotedString)
        {
            // 移除首尾引号
            if (quotedString.StartsWith('"') && quotedString.EndsWith('"'))
            {
                quotedString = quotedString.Substring(1, quotedString.Length - 2);
            }

            // 处理转义字符
            quotedString = quotedString.Replace("\\n", "\n")
                                       .Replace("\\t", "\t")
                                       .Replace("\\\"", "\"")
                                       .Replace("\\\\", "\\");

            return quotedString;
        }

        /// <summary>
        /// 获取指定键的翻译文本
        /// </summary>
        /// <param name="key">翻译键</param>
        /// <returns>翻译后的文本，如果没有找到则返回原键</returns>
        public string GetString(string key)
        {
            if (string.IsNullOrEmpty(key))
            {
                return string.Empty;
            }

            if (translations.TryGetValue(key, out string? value) && !string.IsNullOrEmpty(value))
            {
                return value!;
            }

            return key;
        }

        /// <summary>
        /// 获取带格式化参数的翻译文本
        /// </summary>
        /// <param name="key">翻译键</param>
        /// <param name="args">格式化参数</param>
        /// <returns>格式化后的翻译文本</returns>
        public string GetString(string key, params object[] args)
        {
            string format = GetString(key);
            return string.Format(format ?? key, args);
        }

        /// <summary>
        /// 切换应用程序语言
        /// </summary>
        /// <param name="languageCode">语言代码，如"en"、"zh"等</param>
        public void ChangeLanguage(string languageCode)
        {
            try
            {
                CurrentCulture = new CultureInfo(languageCode);
            }
            catch
            {
                // 如果指定的语言代码无效，使用系统默认语言
                CurrentCulture = CultureInfo.CurrentUICulture;
            }
        }
    }
}