using System;
using System.Drawing;
using System.Windows.Forms;
using System.Threading.Tasks;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    // MainForm 的部分类，包含进程管理选项卡的初始化代码
    public partial class MainForm
    {
        private DataGridView processGridView;

        private void InitializeProcessTab(TabPage tab)
        {
            // 创建进程列表视图
            processGridView = new DataGridView
            {
                Dock = DockStyle.Fill,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                ReadOnly = true,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };

            // 添加列
            processGridView.Columns.Add("PID", "PID");
            processGridView.Columns.Add("Name", "进程名称");
            processGridView.Columns.Add("CPU", "CPU 使用率 (%)");
            processGridView.Columns.Add("Memory", "内存使用 (MB)");
            processGridView.Columns.Add("Priority", "优先级");

            // 创建工具栏
            ToolStrip toolStrip = new ToolStrip();
            ToolStripButton refreshButton = new ToolStripButton("刷新");
            ToolStripButton endProcessButton = new ToolStripButton("结束进程");
            ToolStripTextBox searchBox = new ToolStripTextBox();
            searchBox.PlaceholderText = "搜索进程...";
            searchBox.Width = 200;

            toolStrip.Items.Add(refreshButton);
            toolStrip.Items.Add(endProcessButton);
            toolStrip.Items.Add(new ToolStripSeparator());
            toolStrip.Items.Add(searchBox);

            // 创建右键菜单
            ContextMenuStrip contextMenu = new ContextMenuStrip();
            contextMenu.Items.Add("结束进程", null, (s, e) => EndSelectedProcess());
            contextMenu.Items.Add("设置优先级", null);
            contextMenu.Items.Add("查看详情", null);
            processGridView.ContextMenuStrip = contextMenu;

            // 添加事件处理程序
            refreshButton.Click += (s, e) => RefreshProcessList();
            endProcessButton.Click += (s, e) => EndSelectedProcess();
            searchBox.TextChanged += (s, e) => FilterProcessList(searchBox.Text);

            // 添加控件到选项卡
            tab.Controls.Add(processGridView);
            tab.Controls.Add(toolStrip);
            processGridView.BringToFront();

            // 初始加载进程列表
            RefreshProcessList();
        }

        private void RefreshProcessList()
        {
            try
            {
                statusLabel.Text = "正在刷新进程列表...";
                processGridView.Rows.Clear();

                var processes = processManager.GetProcessList();
                foreach (var process in processes)
                {
                    processGridView.Rows.Add(
                        process.Id,
                        process.Name,
                        process.CpuUsage.ToString("F1"),
                        (process.MemoryUsage / 1024 / 1024).ToString("F1"),
                        process.Priority.ToString()
                    );
                }

                statusLabel.Text = $"已加载 {processes.Count} 个进程";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"刷新进程列表时出错: {ex.Message}", "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                statusLabel.Text = "刷新进程列表失败";
            }
        }

        private void EndSelectedProcess()
        {
            if (processGridView.SelectedRows.Count == 0)
            {
                MessageBox.Show("请先选择一个进程", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            int pid = Convert.ToInt32(processGridView.SelectedRows[0].Cells["PID"].Value);
            string processName = processGridView.SelectedRows[0].Cells["Name"].Value.ToString();

            var result = MessageBox.Show($"确定要结束进程 {processName} (PID: {pid}) 吗？", "确认",
                MessageBoxButtons.YesNo, MessageBoxIcon.Question);

            if (result == DialogResult.Yes)
            {
                try
                {
                    if (processManager.KillProcess(pid))
                    {
                        statusLabel.Text = $"已结束进程 {processName} (PID: {pid})";
                        RefreshProcessList();
                    }
                    else
                    {
                        MessageBox.Show("无法结束该进程，可能是系统进程或权限不足", "错误",
                            MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"结束进程时出错: {ex.Message}", "错误",
                        MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

        private void FilterProcessList(string filter)
        {
            if (string.IsNullOrWhiteSpace(filter))
            {
                foreach (DataGridViewRow row in processGridView.Rows)
                {
                    row.Visible = true;
                }
                return;
            }

            filter = filter.ToLower();
            foreach (DataGridViewRow row in processGridView.Rows)
            {
                string name = row.Cells["Name"].Value.ToString().ToLower();
                row.Visible = name.Contains(filter);
            }
        }
    }
}