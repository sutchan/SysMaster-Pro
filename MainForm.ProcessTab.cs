/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：MainForm.ProcessTab.cs
// 文件功能：MainForm的部分类，包含进程管理选项卡的实现
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;
using System.Threading.Tasks;
using SysMasterPro.Modules;
using SysMasterPro.Utils;
using System.Linq;
using System.ComponentModel;

namespace SysMasterPro
{
    // MainForm 的部分类，包含进程管理选项卡的初始化代码
    public partial class MainForm
    {
        private DataGridView processGridView;

        private SplitContainer splitContainer;
        private TreeView processTreeView;

        private NotifyIcon alertIcon;
        private List<string> activeAlerts = new List<string>();
        private System.Windows.Forms.Timer refreshTimer;
        private ToolStripComboBox refreshIntervalCombo;

        private void InitializeProcessTab(TabPage tab)
        {
            // 初始化告警图标
            alertIcon = new NotifyIcon
            {
                Icon = SystemIcons.Warning,
                Visible = false,
                BalloonTipTitle = "SysMaster Pro 告警",
                BalloonTipIcon = ToolTipIcon.Warning
            };

            // 创建分割容器
            splitContainer = new SplitContainer
            {
                Dock = DockStyle.Fill,
                Orientation = Orientation.Vertical,
                SplitterDistance = 200
            };

            // 订阅告警事件
            processManager.AlertService.AlertTriggered += OnAlertTriggered;

            // 创建进程树视图
            processTreeView = new TreeView
            {
                Dock = DockStyle.Fill,
                HideSelection = false,
                ShowRootLines = false,
                ShowLines = false,
                ImageList = new ImageList()
            };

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

            // 配置数据绑定列
            processGridView.AutoGenerateColumns = false;
            processGridView.ColumnHeaderMouseClick += ProcessGridView_ColumnHeaderMouseClick;
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "Id", 
                HeaderText = TranslationManager.Instance.GetString("PID"),
                ReadOnly = true,
                SortMode = DataGridViewColumnSortMode.Automatic
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "Name", 
                HeaderText = "进程名称",
                ReadOnly = true
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "CpuUsageString", 
                HeaderText = "CPU 使用率 (%)",
                ReadOnly = true
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "MemoryUsageMB", 
                HeaderText = "内存使用 (MB)",
                ReadOnly = true
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "Priority", 
                HeaderText = "优先级",
                ReadOnly = true
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "ThreadCount", 
                HeaderText = "线程数",
                ReadOnly = true
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "HandleCount", 
                HeaderText = "句柄数",
                ReadOnly = true
            });
            
            processGridView.Columns.Add(new DataGridViewTextBoxColumn 
            { 
                DataPropertyName = "StartTimeString", 
                HeaderText = "启动时间",
                ReadOnly = true
            });

            // 创建工具栏
            ToolStrip toolStrip = new ToolStrip();
            ToolStripButton refreshButton = new ToolStripButton("刷新");
            ToolStripButton endProcessButton = new ToolStripButton("结束进程");
            ToolStripButton alertConfigButton = new ToolStripButton("告警配置");
            ToolStripButton alertHistoryButton = new ToolStripButton("告警历史");
            ToolStripButton exportButton = new ToolStripButton("导出CSV");
            ToolStripTextBox searchBox = new ToolStripTextBox();
            searchBox.Width = 200;
            
            // 实现占位符文本功能（.NET 6中ToolStripTextBox没有PlaceholderText属性）
            searchBox.ForeColor = SystemColors.GrayText;
            searchBox.Text = "搜索进程...";
            searchBox.GotFocus += (object? sender, EventArgs e) =>
            {
                if (searchBox.Text == "搜索进程..." && searchBox.ForeColor == SystemColors.GrayText)
                {
                    searchBox.Text = "";
                    searchBox.ForeColor = SystemColors.ControlText;
                }
            };
            searchBox.LostFocus += (object? sender, EventArgs e) =>
            {
                if (string.IsNullOrWhiteSpace(searchBox.Text))
                {
                    searchBox.ForeColor = SystemColors.GrayText;
                    searchBox.Text = "搜索进程...";
                }
            };

            toolStrip.Items.Add(refreshButton);
            toolStrip.Items.Add(endProcessButton);
            toolStrip.Items.Add(alertConfigButton);
            toolStrip.Items.Add(alertHistoryButton);
            toolStrip.Items.Add(exportButton);
            toolStrip.Items.Add(new ToolStripSeparator());
            
            // 添加刷新间隔设置
            refreshIntervalCombo = new ToolStripComboBox
            {
                Items = { "1秒", "3秒", "5秒", "10秒", "30秒", "手动刷新" },
                SelectedIndex = 1,
                Width = 100
            };
            refreshIntervalCombo.SelectedIndexChanged += (s, e) => UpdateRefreshInterval();
            
            toolStrip.Items.Add(new ToolStripLabel("刷新间隔:"));
            toolStrip.Items.Add(refreshIntervalCombo);
            toolStrip.Items.Add(new ToolStripSeparator());
            toolStrip.Items.Add(searchBox);

            // 创建右键菜单
            ContextMenuStrip contextMenu = new ContextMenuStrip();
            contextMenu.Items.Add("结束进程", null, (s, e) => EndSelectedProcess());
            contextMenu.Items.Add("设置优先级", null);
            contextMenu.Items.Add("查看详情", null, (s, e) => ShowProcessDetails());
            processGridView.ContextMenuStrip = contextMenu;
            processGridView.CellDoubleClick += (s, e) => ShowProcessDetails();

            // 添加事件处理程序
            refreshButton.Click += (s, e) => RefreshProcessList();
            endProcessButton.Click += (s, e) => EndSelectedProcess();
            alertConfigButton.Click += (s, e) => ShowAlertConfig();
            alertHistoryButton.Click += (s, e) => ShowAlertHistory();
            exportButton.Click += (s, e) => ExportToCsv();
            searchBox.TextChanged += (s, e) => FilterProcessList(searchBox.Text);

            // 添加控件到选项卡
            splitContainer.Panel1.Controls.Add(processTreeView);
            splitContainer.Panel2.Controls.Add(processGridView);
            tab.Controls.Add(splitContainer);
            tab.Controls.Add(toolStrip);
            splitContainer.BringToFront();
            
            // 初始化定时器
            refreshTimer = new System.Windows.Forms.Timer { Interval = 3000 };
            refreshTimer.Tick += (s, e) => RefreshProcessList();
            refreshTimer.Start();
            
            // 添加树视图事件
            processTreeView.AfterSelect += (s, e) => {
                if (e.Node.Tag is int pid) {
                    var processes = processManager.GetProcessList()
                        .Where(p => p.ParentId == pid)
                        .ToList();
                    RefreshProcessList(processes);
                }
            };

            // 初始加载进程列表
            RefreshProcessList();
        }

        private void RefreshProcessList(List<ProcessInfo> processes = null)
        {
            try
            {
                statusLabel.Text = "正在刷新进程列表...";
                processGridView?.SuspendLayout();
                processTreeView.BeginUpdate();
                
                processGridView.Rows.Clear();
                processTreeView.Nodes.Clear();

                var allProcesses = processes ?? processManager.GetProcessList();
                var rootProcesses = allProcesses.Where(p => p.ParentId == 0).ToList();

                // 使用并行处理构建进程树
                var nodes = new List<TreeNode>();
                Parallel.ForEach(rootProcesses, process =>
                {
                    var node = new TreeNode($"{process.Name} (PID: {process.Id})")
                    {
                        Tag = process.Id
                    };
                    BuildProcessTree(node, process.Id, allProcesses);
                    lock (nodes)
                    {
                        nodes.Add(node);
                    }
                });

                // 批量添加节点
                processTreeView.Nodes.AddRange(nodes.ToArray());

                // 使用数据绑定提高性能
                var bindingList = new System.ComponentModel.BindingList<ProcessInfo>(allProcesses);
                var bindingSource = new BindingSource(bindingList, null);
                processGridView.DataSource = bindingSource;

                statusLabel.Text = $"已加载 {allProcesses.Count} 个进程";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"刷新进程列表时出错: {ex.Message}", "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                statusLabel.Text = "刷新进程列表失败";
            }
            finally
            {
                processGridView.ResumeLayout();
                processTreeView.EndUpdate();
            }
        }

        private void BuildProcessTree(TreeNode parentNode, int parentId, List<ProcessInfo> allProcesses)
        {
            var children = allProcesses.Where(p => p.ParentId == parentId).ToList();
            foreach (var child in children)
            {
                var node = new TreeNode($"{child.Name} (PID: {child.Id})")
                {
                    Tag = child.Id
                };
                BuildProcessTree(node, child.Id, allProcesses);
                parentNode.Nodes.Add(node);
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
            string processName = processGridView.SelectedRows[0].Cells["Name"].Value?.ToString() ?? "未知进程";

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

        private void ShowProcessDetails()
        {
            if (processGridView.SelectedRows.Count == 0) return;
            
            int pid = Convert.ToInt32(processGridView.SelectedRows[0].Cells["PID"].Value);
            var processInfo = processManager.GetProcessDetails(pid);
            
            if (processInfo != null)
            {
                var detailsForm = new ProcessDetailsForm(processInfo);
                detailsForm.ShowDialog();
            }
        }



        private void ShowAlertConfig()
        {
            var configForm = new AlertsConfigForm(processManager.AlertService);
            configForm.ShowDialog();
        }

        private void UpdateRefreshInterval()
        {
            refreshTimer.Stop();
            
            if (refreshIntervalCombo.SelectedIndex == 5) // 手动刷新
                return;
                
            int seconds = int.Parse(refreshIntervalCombo.Text.Replace("秒", ""));
            refreshTimer.Interval = seconds * 1000;
            refreshTimer.Start();
        }

        private void ShowAlertHistory()
        {
            var historyForm = new AlertsHistoryForm(processManager.AlertService);
            historyForm.ShowDialog();
        }

        private void OnAlertTriggered(object? sender, AlertService.AlertEventArgs e)
        {
            string alertMessage = $"进程 {(e.ProcessName ?? "未知进程")} (PID: {e.ProcessId}) 的{(e.Metric ?? "指标")}使用率过高: {e.Value:F1}% (阈值: {e.Threshold:F1}%)";
            
            if (!activeAlerts.Contains(alertMessage))
            {
                activeAlerts.Add(alertMessage);
                
                this.Invoke((MethodInvoker)delegate {
                    alertIcon.BalloonTipText = alertMessage;
                    alertIcon.Visible = true;
                    alertIcon.ShowBalloonTip(5000);
                    
                    statusLabel.Text = alertMessage;
                });
            }
        }

        private void ExportToCsv()
        {
            var saveFileDialog = new SaveFileDialog
            {
                Filter = "CSV文件|*.csv",
                Title = "导出进程列表",
                FileName = $"进程列表_{DateTime.Now:yyyyMMddHHmmss}.csv"
            };

            if (saveFileDialog.ShowDialog() == DialogResult.OK)
            {
                try
                {
                    var sb = new System.Text.StringBuilder();
                    
                    // 添加列标题
                    var headers = processGridView.Columns.Cast<DataGridViewColumn>()
                        .Select(column => column.HeaderText);
                    sb.AppendLine(string.Join(",", headers));

                    // 添加数据行
                    foreach (DataGridViewRow row in processGridView.Rows)
                    {
                        var cells = row.Cells.Cast<DataGridViewCell>()
                            .Select(cell => $"\"{cell.Value?.ToString()?.Replace("\"", "\"\"")}\"");
                        sb.AppendLine(string.Join(",", cells));
                    }

                    System.IO.File.WriteAllText(saveFileDialog.FileName, sb.ToString(), System.Text.Encoding.UTF8);
                    MessageBox.Show("导出成功", "信息", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"导出失败: {ex.Message}", "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

        private void ProcessGridView_ColumnHeaderMouseClick(object? sender, DataGridViewCellMouseEventArgs e)
        {
            var column = processGridView.Columns[e.ColumnIndex];
            var bindingSource = (BindingSource)processGridView.DataSource;
            var data = bindingSource.List.Cast<ProcessInfo>().ToList();
            
            switch (column.DataPropertyName)
            {
                case "Id":
                    data = data.OrderBy(p => p.Id).ToList();
                    break;
                case "Name":
                    data = data.OrderBy(p => p.Name).ToList();
                    break;
                case "CpuUsageString":
                    data = data.OrderBy(p => p.CpuUsage).ToList();
                    break;
                case "MemoryUsageMB":
                    data = data.OrderBy(p => p.MemoryUsage).ToList();
                    break;
                case "Priority":
                    data = data.OrderBy(p => p.PriorityClass).ToList();
                    break;
                case "ThreadCount":
                    data = data.OrderBy(p => p.ThreadCount).ToList();
                    break;
                case "HandleCount":
                    data = data.OrderBy(p => p.HandleCount).ToList();
                    break;
                case "StartTimeString":
                    data = data.OrderBy(p => p.StartTime).ToList();
                    break;
            }
            
            bindingSource.DataSource = new BindingList<ProcessInfo>(data);
            processGridView.DataSource = bindingSource;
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
                string name = row.Cells["Name"].Value?.ToString()?.ToLower() ?? "";
                row.Visible = name.Contains(filter);
            }
        }
    }
}