using System;
using System.Drawing;
using System.Windows.Forms;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    // MainForm 的部分类，包含性能监控选项卡的初始化代码
    public partial class MainForm
    {
        private void InitializePerformanceTab(TabPage tab)
        {
            // 创建性能监控面板
            TableLayoutPanel layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 2,
                ColumnCount = 2,
                RowStyles = { new RowStyle(SizeType.Percent, 50), new RowStyle(SizeType.Percent, 50) },
                ColumnStyles = { new ColumnStyle(SizeType.Percent, 50), new ColumnStyle(SizeType.Percent, 50) }
            };

            // 为了测试界面显示，添加明显的颜色和固定文本
            Panel cpuPanel = CreateTestPanel("CPU 使用率", "80%", Color.Red);
            Panel memoryPanel = CreateTestPanel("内存使用率", "40%", Color.Blue);
            Panel diskPanel = CreateTestPanel("磁盘活动", "100 MB/s", Color.Green);
            Panel networkPanel = CreateTestPanel("网络流量", "10 KB/s", Color.Yellow);

            layout.Controls.Add(cpuPanel, 0, 0);
            layout.Controls.Add(memoryPanel, 1, 0);
            layout.Controls.Add(diskPanel, 0, 1);
            layout.Controls.Add(networkPanel, 1, 1);

            tab.Controls.Add(layout);
        }
        
        private Panel CreateTestPanel(string title, string value, Color backColor)
        {
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle,
                BackColor = backColor
            };

            Label titleLabel = new Label
            {
                Text = title,
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 10F, FontStyle.Bold),
                ForeColor = Color.Black
            };

            // 添加大号显示值的标签
            Label valueLabel = new Label
            {
                Text = value,
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 24F, FontStyle.Bold),
                ForeColor = Color.Black
            };

            panel.Controls.Add(valueLabel);
            panel.Controls.Add(titleLabel);

            return panel;
        }

        private Panel CreateChartPanel(string title)
        {
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };

            Label titleLabel = new Label
            {
                Text = title,
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 9F, FontStyle.Bold)
            };

            panel.Controls.Add(titleLabel);

            // 在实际项目中，这里会添加 LiveCharts 图表控件
            Label placeholderLabel = new Label
            {
                Text = "图表区域",
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleCenter
            };
            panel.Controls.Add(placeholderLabel);

            return panel;
        }
    }
}