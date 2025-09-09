using System;
using System.Drawing;
using System.Windows.Forms;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    // MainForm 的部分类，包含内存优化选项卡的初始化代码
    public partial class MainForm
    {
        private void InitializeMemoryTab(TabPage tab)
        {
            // 创建内存优化面板
            TableLayoutPanel layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 3,
                ColumnCount = 1,
                Padding = new Padding(20),
                RowStyles = {
                    new RowStyle(SizeType.Percent, 40),
                    new RowStyle(SizeType.Percent, 40),
                    new RowStyle(SizeType.Percent, 20)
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
                Text = "内存使用情况",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 10F, FontStyle.Bold)
            };

            // 在实际项目中，这里会添加内存使用情况图表
            memoryUsagePanel.Controls.Add(memoryUsageTitle);

            // 创建内存详情面板
            TableLayoutPanel memoryDetailsPanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 4,
                ColumnCount = 2,
                CellBorderStyle = TableLayoutPanelCellBorderStyle.Single
            };

            memoryDetailsPanel.Controls.Add(new Label { Text = "总物理内存:", TextAlign = ContentAlignment.MiddleLeft }, 0, 0);
            memoryDetailsPanel.Controls.Add(new Label { Text = "可用物理内存:", TextAlign = ContentAlignment.MiddleLeft }, 0, 1);
            memoryDetailsPanel.Controls.Add(new Label { Text = "内存使用率:", TextAlign = ContentAlignment.MiddleLeft }, 0, 2);
            memoryDetailsPanel.Controls.Add(new Label { Text = "页面文件大小:", TextAlign = ContentAlignment.MiddleLeft }, 0, 3);

            Label totalMemoryLabel = new Label { Text = "0 MB", TextAlign = ContentAlignment.MiddleRight };
            Label availableMemoryLabel = new Label { Text = "0 MB", TextAlign = ContentAlignment.MiddleRight };
            Label memoryUsageLabel = new Label { Text = "0%", TextAlign = ContentAlignment.MiddleRight };
            Label pageFileLabel = new Label { Text = "0 MB", TextAlign = ContentAlignment.MiddleRight };

            memoryDetailsPanel.Controls.Add(totalMemoryLabel, 1, 0);
            memoryDetailsPanel.Controls.Add(availableMemoryLabel, 1, 1);
            memoryDetailsPanel.Controls.Add(memoryUsageLabel, 1, 2);
            memoryDetailsPanel.Controls.Add(pageFileLabel, 1, 3);

            // 创建操作面板
            FlowLayoutPanel actionPanel = new FlowLayoutPanel
            {
                Dock = DockStyle.Fill,
                FlowDirection = FlowDirection.LeftToRight
            };

            Button cleanMemoryButton = new Button
            {
                Text = "释放内存",
                Width = 120,
                Height = 40,
                Font = new Font("Microsoft YaHei UI", 10F)
            };

            cleanMemoryButton.Click += (s, e) => CleanMemory(availableMemoryLabel, memoryUsageLabel);

            actionPanel.Controls.Add(cleanMemoryButton);

            // 添加控件到布局
            layout.Controls.Add(memoryUsagePanel, 0, 0);
            layout.Controls.Add(memoryDetailsPanel, 0, 1);
            layout.Controls.Add(actionPanel, 0, 2);

            tab.Controls.Add(layout);

            // 更新内存信息
            UpdateMemoryInfo(totalMemoryLabel, availableMemoryLabel, memoryUsageLabel, pageFileLabel);
        }

        private void UpdateMemoryInfo(Label totalMemoryLabel, Label availableMemoryLabel, 
            Label memoryUsageLabel, Label pageFileLabel)
        {
            try
            {
                long totalMemory = memoryCleaner.GetTotalMemory();
                long availableMemory = memoryCleaner.GetAvailableMemory();
                double usagePercentage = memoryCleaner.GetMemoryUsagePercentage();

                totalMemoryLabel.Text = $"{totalMemory:N0} MB";
                availableMemoryLabel.Text = $"{availableMemory:N0} MB";
                memoryUsageLabel.Text = $"{usagePercentage:F1}%";
                pageFileLabel.Text = "N/A"; // 页面文件大小需要额外实现
            }
            catch (Exception ex)
            {
                MessageBox.Show($"获取内存信息时出错: {ex.Message}", "错误",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void CleanMemory(Label availableMemoryLabel, Label memoryUsageLabel)
        {
            try
            {
                statusLabel.Text = "正在释放内存...";
                
                // 记录释放前的内存状态
                long beforeAvailable = memoryCleaner.GetAvailableMemory();
                
                // 执行内存释放
                bool success = memoryCleaner.CleanMemory();
                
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
                    statusLabel.Text = $"内存释放完成，已释放 {freedMemory:N0} MB";
                    MessageBox.Show($"内存释放完成\n\n已释放: {freedMemory:N0} MB\n当前可用: {afterAvailable:N0} MB", 
                        "内存优化", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                else
                {
                    statusLabel.Text = "内存释放失败";
                    MessageBox.Show("内存释放操作失败", "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"释放内存时出错: {ex.Message}", "错误",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                statusLabel.Text = "内存释放失败";
            }
        }
    }
}