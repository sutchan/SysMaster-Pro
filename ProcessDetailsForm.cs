/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：ProcessDetailsForm.cs
// 文件功能：进程详情显示表单，展示进程的详细信息
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Windows.Forms;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    public partial class ProcessDetailsForm : Form
    {
        public ProcessDetailsForm(ProcessInfo processInfo)
        {
            InitializeComponent();
            InitializeData(processInfo);
        }

        private void InitializeData(ProcessInfo processInfo)
        {
            Text = $"进程详情 - {processInfo.Name} (PID: {processInfo.Id})";
            
            // 基本信息
            lblPid.Text = processInfo.Id.ToString();
            lblName.Text = processInfo.Name;
            lblStatus.Text = processInfo.Status;
            lblPriority.Text = processInfo.Priority.ToString();
            lblParentPid.Text = processInfo.ParentId.ToString();
            lblStartTime.Text = processInfo.StartTime.ToString("yyyy-MM-dd HH:mm:ss");
            lblThreads.Text = processInfo.ThreadCount.ToString();
            lblHandles.Text = processInfo.HandleCount.ToString();
            
            // 资源使用
            lblCpuUsage.Text = $"{processInfo.CpuUsage:F1}%";
            lblMemoryUsage.Text = $"{(processInfo.MemoryUsage / 1024 / 1024):F1} MB";
            
            // 命令行
            txtCommandLine.Text = processInfo.CommandLine;
            
            // 子进程
            lstChildren.Items.Clear();
            foreach (var childId in processInfo.ChildrenIds)
            {
                lstChildren.Items.Add($"PID: {childId}");
            }
        }

        private void InitializeComponent()
        {
            // 窗体设置
            Width = 600;
            Height = 500;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            
            // 创建控件
            var tabControl = new TabControl { Dock = DockStyle.Fill };
            
            // 基本信息标签页
            var tabBasic = new TabPage("基本信息");
            AddBasicInfoControls(tabBasic);
            
            // 资源标签页
            var tabResources = new TabPage("资源");
            AddResourceControls(tabResources);
            
            // 添加标签页
            tabControl.TabPages.Add(tabBasic);
            tabControl.TabPages.Add(tabResources);
            
            Controls.Add(tabControl);
        }

        private void AddBasicInfoControls(TabPage tab)
        {
            int y = 20;
            
            AddLabel(tab, "进程ID:", 20, y);
            lblPid = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "进程名称:", 20, y);
            lblName = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "状态:", 20, y);
            lblStatus = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "优先级:", 20, y);
            lblPriority = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "父进程ID:", 20, y);
            lblParentPid = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "启动时间:", 20, y);
            lblStartTime = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "线程数:", 20, y);
            lblThreads = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "句柄数:", 20, y);
            lblHandles = AddValueLabel(tab, 120, y);
            y += 30;
            
            AddLabel(tab, "命令行:", 20, y);
            txtCommandLine = new TextBox
            {
                Multiline = true,
                ReadOnly = true,
                ScrollBars = ScrollBars.Vertical,
                Location = new System.Drawing.Point(20, y + 20),
                Size = new System.Drawing.Size(520, 80)
            };
            tab.Controls.Add(txtCommandLine);
            y += 110;
            
            AddLabel(tab, "子进程:", 20, y);
            lstChildren = new ListBox
            {
                Location = new System.Drawing.Point(20, y + 20),
                Size = new System.Drawing.Size(520, 100)
            };
            tab.Controls.Add(lstChildren);
        }

        private void AddResourceControls(TabPage tab)
        {
            int y = 20;
            
            AddLabel(tab, "CPU使用率:", 20, y);
            lblCpuUsage = AddValueLabel(tab, 120, y);
            y += 25;
            
            AddLabel(tab, "内存使用:", 20, y);
            lblMemoryUsage = AddValueLabel(tab, 120, y);
        }

        private void AddLabel(Control parent, string text, int x, int y)
        {
            var label = new Label
            {
                Text = text,
                Location = new System.Drawing.Point(x, y),
                AutoSize = true
            };
            parent.Controls.Add(label);
        }

        private Label AddValueLabel(Control parent, int x, int y)
        {
            var label = new Label
            {
                Location = new System.Drawing.Point(x, y),
                AutoSize = true
            };
            parent.Controls.Add(label);
            return label;
        }

        // 控件声明
        private Label lblPid;
        private Label lblName;
        private Label lblStatus;
        private Label lblPriority;
        private Label lblParentPid;
        private Label lblStartTime;
        private Label lblThreads;
        private Label lblHandles;
        private Label lblCpuUsage;
        private Label lblMemoryUsage;
        private TextBox txtCommandLine;
        private ListBox lstChildren;
    }
}