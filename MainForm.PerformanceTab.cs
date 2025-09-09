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

            // 创建图表面板（实际项目中使用 LiveCharts）
            Panel cpuPanel = CreateChartPanel("CPU 使用率 (%)");
            Panel memoryPanel = CreateChartPanel("内存使用率 (%)");
            Panel diskPanel = CreateChartPanel("磁盘活动 (MB/s)");
            Panel networkPanel = CreateChartPanel("网络流量 (KB/s)");

            layout.Controls.Add(cpuPanel, 0, 0);
            layout.Controls.Add(memoryPanel, 1, 0);
            layout.Controls.Add(diskPanel, 0, 1);
            layout.Controls.Add(networkPanel, 1, 1);

            tab.Controls.Add(layout);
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