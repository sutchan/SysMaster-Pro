/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：MainForm.MemoryTab.cs
// 文件功能：MainForm的部分类，包含内存监控和优化选项卡的实现
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Drawing;
using System.Windows.Forms;
using System.Collections.Generic;
using System.Drawing.Drawing2D;
using System.Linq;
using Microsoft.VisualBasic.Devices;
using SysMasterPro.Modules;
using SysMasterPro.Utils;

namespace SysMasterPro
{
    // MainForm 的部分类，包含内存优化选项卡的初始化代码
    public partial class MainForm
    {
        private System.Windows.Forms.Timer? memoryUpdateTimer;
        private List<long> memoryHistory = new List<long>();
        private Panel? memoryUsageChartPanel;
        private ProgressBar? memoryUsageProgressBar;
        private CheckBox? autoUpdateCheckBox;
        private RadioButton? aggressiveCleanRadio;
        private RadioButton? normalCleanRadio;
        private RadioButton? lightCleanRadio;
        private TranslationManager? translationManager;

        private void InitializeMemoryTab(TabPage? tab)
        {
            // 初始化翻译管理器
            translationManager = TranslationManager.Instance;

            // 创建内存优化面板
            TableLayoutPanel layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 4,
                ColumnCount = 1,
                Padding = new Padding(20),
                RowStyles = {
                    new RowStyle(SizeType.Percent, 35),
                    new RowStyle(SizeType.Percent, 35),
                    new RowStyle(SizeType.Absolute, 80),
                    new RowStyle(SizeType.Percent, 30)
                }
            };

            // 创建内存使用情况面板
            Panel memoryUsagePanel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };

            Label memoryUsageTitle = new Label
            {
                Text = translationManager.GetString("内存使用情况"),
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 10F, FontStyle.Bold)
            };

            // 创建内存图表面板
            memoryUsageChartPanel = new Panel
            {
                Dock = DockStyle.Fill,
                BackColor = Color.White
            };
            memoryUsageChartPanel.Paint += MemoryUsageChartPanel_Paint;

            memoryUsagePanel.Controls.Add(memoryUsageChartPanel);
            memoryUsagePanel.Controls.Add(memoryUsageTitle);

            // 创建内存详情面板
            TableLayoutPanel memoryDetailsPanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 5,
                ColumnCount = 2,
                CellBorderStyle = TableLayoutPanelCellBorderStyle.Single
            };

            memoryDetailsPanel.Controls.Add(new Label { Text = translationManager.GetString("总物理内存:"), TextAlign = ContentAlignment.MiddleLeft }, 0, 0);
            memoryDetailsPanel.Controls.Add(new Label { Text = translationManager.GetString("可用物理内存:"), TextAlign = ContentAlignment.MiddleLeft }, 0, 1);
            memoryDetailsPanel.Controls.Add(new Label { Text = translationManager.GetString("内存使用率:"), TextAlign = ContentAlignment.MiddleLeft }, 0, 2);
            memoryDetailsPanel.Controls.Add(new Label { Text = translationManager.GetString("页面文件大小:"), TextAlign = ContentAlignment.MiddleLeft }, 0, 3);
            memoryDetailsPanel.Controls.Add(new Label { Text = translationManager.GetString("自动更新:"), TextAlign = ContentAlignment.MiddleLeft }, 0, 4);

            Label totalMemoryLabel = new Label { Text = "0 MB", TextAlign = ContentAlignment.MiddleRight };
            Label availableMemoryLabel = new Label { Text = "0 MB", TextAlign = ContentAlignment.MiddleRight };
            Label memoryUsageLabel = new Label { Text = "0%", TextAlign = ContentAlignment.MiddleRight };
            Label pageFileLabel = new Label { Text = "0 MB", TextAlign = ContentAlignment.MiddleRight };

            // 创建内存使用率进度条
            memoryUsageProgressBar = new ProgressBar
            {
                Dock = DockStyle.Bottom,
                Height = 20,
                Maximum = 100,
                Minimum = 0,
                Value = 0,
                Margin = new Padding(0, 5, 0, 0)
            };
            memoryDetailsPanel.Controls.Add(memoryUsageProgressBar, 1, 2);

            // 创建自动更新复选框
            autoUpdateCheckBox = new CheckBox
            {
                Text = translationManager.GetString("每秒更新数据"),
                Checked = true,
                Dock = DockStyle.Left
            };
            autoUpdateCheckBox.CheckedChanged += AutoUpdateCheckBox_CheckedChanged;
            memoryDetailsPanel.Controls.Add(autoUpdateCheckBox, 1, 4);

            memoryDetailsPanel.Controls.Add(totalMemoryLabel, 1, 0);
            memoryDetailsPanel.Controls.Add(availableMemoryLabel, 1, 1);
            memoryDetailsPanel.Controls.Add(memoryUsageLabel, 1, 2);
            memoryDetailsPanel.Controls.Add(pageFileLabel, 1, 3);

            // 创建操作面板
            TableLayoutPanel actionPanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 2,
                ColumnCount = 2,
                Padding = new Padding(10)
            };

            Button cleanMemoryButton = new Button
            {
                Text = translationManager.GetString("释放内存"),
                Dock = DockStyle.Fill,
                Height = 40,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            cleanMemoryButton.Click += (s, e) => CleanMemory(availableMemoryLabel, memoryUsageLabel);

            // 创建高级清理选项
            GroupBox cleanOptionsGroup = new GroupBox
            {
                Text = translationManager.GetString("清理强度"),
                Dock = DockStyle.Fill
            };

            FlowLayoutPanel cleanOptionsPanel = new FlowLayoutPanel
            {
                Dock = DockStyle.Fill,
                FlowDirection = FlowDirection.TopDown
            };

            normalCleanRadio = new RadioButton { Text = translationManager.GetString("标准清理"), Checked = true };
            aggressiveCleanRadio = new RadioButton { Text = translationManager.GetString("深度清理") };
            lightCleanRadio = new RadioButton { Text = translationManager.GetString("轻度清理") };

            cleanOptionsPanel.Controls.Add(normalCleanRadio);
            cleanOptionsPanel.Controls.Add(aggressiveCleanRadio);
            cleanOptionsPanel.Controls.Add(lightCleanRadio);
            cleanOptionsGroup.Controls.Add(cleanOptionsPanel);

            // 创建刷新按钮
            Button refreshButton = new Button
            {
                Text = translationManager.GetString("刷新"),
                Dock = DockStyle.Fill,
                Height = 30,
                Font = new Font("Microsoft YaHei UI", 9F)
            };
            refreshButton.Click += (s, e) => UpdateMemoryInfo(totalMemoryLabel, availableMemoryLabel, memoryUsageLabel, pageFileLabel);

            actionPanel.Controls.Add(cleanMemoryButton, 0, 0);
            actionPanel.Controls.Add(cleanOptionsGroup, 1, 0);
            actionPanel.Controls.Add(refreshButton, 0, 1);
            actionPanel.SetColumnSpan(refreshButton, 2);

            // 添加控件到布局
            layout.Controls.Add(memoryUsagePanel, 0, 0);
            layout.Controls.Add(memoryDetailsPanel, 0, 1);
            layout.Controls.Add(actionPanel, 0, 2);

            tab.Controls.Add(layout);

            // 初始化内存更新定时器
            memoryUpdateTimer = new System.Windows.Forms.Timer
            {
                Interval = 1000 // 每秒更新一次
            };
            memoryUpdateTimer.Tick += (s, e) => UpdateMemoryInfo(totalMemoryLabel, availableMemoryLabel, memoryUsageLabel, pageFileLabel);
            memoryUpdateTimer.Start();

            // 更新内存信息
            UpdateMemoryInfo(totalMemoryLabel, availableMemoryLabel, memoryUsageLabel, pageFileLabel);
        }

        private void AutoUpdateCheckBox_CheckedChanged(object sender, EventArgs e)
        {
            if (autoUpdateCheckBox.Checked)
            {
                memoryUpdateTimer.Start();
            }
            else
            {
                memoryUpdateTimer.Stop();
            }
        }

        private void UpdateMemoryInfo(Label totalMemoryLabel, Label availableMemoryLabel, 
            Label memoryUsageLabel, Label pageFileLabel)
        {
            try
            {
                if (memoryCleaner != null)
                {
                    long totalMemory = memoryCleaner.GetTotalMemory();
                    long availableMemory = memoryCleaner.GetAvailableMemory();
                    double usagePercentage = memoryCleaner.GetMemoryUsagePercentage();

                    // 记录内存使用历史
                    memoryHistory.Add(availableMemory);
                    if (memoryHistory.Count > 60) // 保留60个数据点
                    {
                        memoryHistory.RemoveAt(0);
                    }

                    totalMemoryLabel.Text = $"{totalMemory:N0} MB";
                    availableMemoryLabel.Text = $"{availableMemory:N0} MB";
                    memoryUsageLabel.Text = $"{usagePercentage:F1}%";
                    
                    // 更新进度条
                    memoryUsageProgressBar.Value = (int)Math.Round(usagePercentage);
                    
                    // 根据使用率更改进度条颜色
                    if (usagePercentage > 80)
                    {
                        memoryUsageProgressBar.ForeColor = Color.Red;
                    }
                    else if (usagePercentage > 60)
                    {
                        memoryUsageProgressBar.ForeColor = Color.Orange;
                    }
                    else
                    {
                        memoryUsageProgressBar.ForeColor = Color.Green;
                    }

                    // 获取页面文件信息
                    string pageFileInfo = GetPageFileInfo();
                    pageFileLabel.Text = pageFileInfo;

                    // 重绘图表
                    memoryUsageChartPanel.Invalidate();
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError(translationManager.GetString("获取内存信息时出错: {0}", ex.Message));
                MessageBox.Show(translationManager.GetString("获取内存信息时出错: {0}", ex.Message), translationManager.GetString("错误"),
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private string GetPageFileInfo()
        {
            try
            {
                // 使用Microsoft.VisualBasic获取页面文件信息
                var computerInfo = new ComputerInfo();
                long totalPageFile = (long)(computerInfo.TotalVirtualMemory / 1024 / 1024);
                long availablePageFile = (long)(computerInfo.AvailableVirtualMemory / 1024 / 1024);
                long usedPageFile = totalPageFile - availablePageFile;
                
                return $"{usedPageFile:N0} MB / {totalPageFile:N0} MB";
            }
            catch (Exception ex)
            {
                LogManager.LogError("获取页面文件信息时出错: " + ex.Message);
                return "N/A";
            }
        }

        private void MemoryUsageChartPanel_Paint(object sender, PaintEventArgs e)
        {
            if (memoryHistory.Count < 2)
                return;

            Panel panel = sender as Panel;
            if (panel == null)
                return;

            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;

            // 设置图表区域
            int padding = 20;
            int chartWidth = panel.Width - 2 * padding;
            int chartHeight = panel.Height - 2 * padding;

            // 找到最大值和最小值
            long maxMemory = memoryHistory.Max();
            long minMemory = memoryHistory.Min();
            long range = maxMemory - minMemory;
            if (range == 0) range = 1; // 避免除以零

            // 绘制网格线
            using (Pen gridPen = new Pen(Color.LightGray, 1))
            {
                for (int i = 0; i <= 5; i++)
                {
                    int y = padding + (chartHeight * i) / 5;
                    g.DrawLine(gridPen, padding, y, panel.Width - padding, y);
                }
            }

            // 绘制内存使用曲线
            using (Pen memoryPen = new Pen(Color.Blue, 2))
            {
                for (int i = 1; i < memoryHistory.Count; i++)
                {
                    int x1 = padding + (chartWidth * (i - 1)) / (memoryHistory.Count - 1);
                    int y1 = padding + chartHeight - (int)((memoryHistory[i - 1] - minMemory) * chartHeight / range);
                    
                    int x2 = padding + (chartWidth * i) / (memoryHistory.Count - 1);
                    int y2 = padding + chartHeight - (int)((memoryHistory[i] - minMemory) * chartHeight / range);
                    
                    g.DrawLine(memoryPen, x1, y1, x2, y2);
                }
            }

            // 绘制区域填充
            if (memoryHistory.Count >= 2)
            {
                List<Point> points = new List<Point>();
                points.Add(new Point(padding, panel.Height - padding));
                
                for (int i = 0; i < memoryHistory.Count; i++)
                {
                    int x = padding + (chartWidth * i) / (memoryHistory.Count - 1);
                    int y = padding + chartHeight - (int)((memoryHistory[i] - minMemory) * chartHeight / range);
                    points.Add(new Point(x, y));
                }
                
                points.Add(new Point(panel.Width - padding, panel.Height - padding));
                
                using (LinearGradientBrush brush = new LinearGradientBrush(
                    new Point(padding, padding),
                    new Point(padding, panel.Height - padding),
                    Color.FromArgb(100, 0, 0, 255),
                    Color.FromArgb(10, 0, 0, 255)))
                {
                    g.FillPolygon(brush, points.ToArray());
                }
            }
        }

        private void CleanMemory(Label availableMemoryLabel, Label memoryUsageLabel)
        {
            try
            {
                statusLabel.Text = translationManager.GetString("正在释放内存...");
                
                if (memoryCleaner != null)
                {
                    // 记录释放前的内存状态
                    long beforeAvailable = memoryCleaner.GetAvailableMemory();
                    
                    // 根据选择的清理强度执行不同级别的内存释放
                    bool success = false;
                    
                    if (aggressiveCleanRadio.Checked)
                    {
                        // 深度清理 - 多执行几次清理操作
                        success = true;
                        for (int i = 0; i < 3; i++)
                        {
                            if (!memoryCleaner.CleanMemory())
                            {
                                success = false;
                                break;
                            }
                            System.Threading.Thread.Sleep(200);
                        }
                    }
                    else if (lightCleanRadio.Checked)
                    {
                        // 轻度清理 - 只执行基本的垃圾回收
                        GC.Collect();
                        GC.WaitForPendingFinalizers();
                        success = true;
                    }
                    else
                    {
                        // 标准清理
                        success = memoryCleaner.CleanMemory();
                    }
                    
                    // 获取释放后的内存状态
                    long afterAvailable = memoryCleaner.GetAvailableMemory();
                    double afterUsage = memoryCleaner.GetMemoryUsagePercentage();
                    
                    // 更新显示
                    availableMemoryLabel.Text = $"{afterAvailable:N0} MB";
                    memoryUsageLabel.Text = $"{afterUsage:F1}%";
                    
                    // 计算释放的内存量
                    long freedMemory = afterAvailable - beforeAvailable;
                    
                    if (success)
                    {
                        statusLabel.Text = translationManager.GetString("内存释放完成，已释放 {0} MB", freedMemory);
                        
                        string message = translationManager.GetString("内存释放完成") + "\n\n";
                        message += translationManager.GetString("释放前可用: {0} MB", beforeAvailable) + "\n";
                        message += translationManager.GetString("释放后可用: {0} MB", afterAvailable) + "\n";
                        message += translationManager.GetString("已释放: {0} MB", freedMemory) + "\n";
                        message += translationManager.GetString("当前使用率: {0:F1}%", afterUsage) + "\n";
                        
                        if (freedMemory < 0)
                        {
                            message += "\n" + translationManager.GetString("注意: 由于系统动态变化，可用内存可能没有明显增加。请稍后再检查。");
                        }
                        
                        MessageBox.Show(message, translationManager.GetString("内存优化"), MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                    else
                    {
                        statusLabel.Text = translationManager.GetString("内存释放失败");
                        MessageBox.Show(translationManager.GetString("内存释放操作失败"), translationManager.GetString("错误"), MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }
                else
                {
                    statusLabel.Text = translationManager.GetString("内存清理器未初始化");
                    MessageBox.Show(translationManager.GetString("内存清理器未初始化"), translationManager.GetString("错误"), MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError(translationManager.GetString("释放内存时出错: {0}", ex.Message));
                MessageBox.Show(translationManager.GetString("释放内存时出错: {0}", ex.Message), translationManager.GetString("错误"),
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                statusLabel.Text = translationManager.GetString("内存释放失败");
            }
        }
    }
}