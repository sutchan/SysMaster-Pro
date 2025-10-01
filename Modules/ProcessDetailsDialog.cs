using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Diagnostics;
using System.Management;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 进程详情对话框，用于显示进程的详细信息
    /// </summary>
    public partial class ProcessDetailsDialog : Form
    {
        private ProcessInfo processInfo;

        /// <summary>
        /// 构造函数
        /// </summary>
        /// <param name="processInfo">要显示的进程信息</param>
        public ProcessDetailsDialog(ProcessInfo processInfo)
        {
            InitializeComponent();
            this.processInfo = processInfo;
            InitializeUI();
        }

        /// <summary>
        /// 初始化用户界面
        /// </summary>
        private void InitializeUI()
        {
            this.Text = "进程详情 - " + processInfo.Name;
            this.StartPosition = FormStartPosition.CenterParent;
            this.Width = 800;
            this.Height = 600;

            // 创建标签页控件
            TabControl tabControl = new TabControl();
            tabControl.Dock = DockStyle.Fill;
            this.Controls.Add(tabControl);

            // 创建基本信息标签页
            TabPage basicInfoTab = new TabPage("基本信息");
            basicInfoTab.Padding = new Padding(10);
            tabControl.TabPages.Add(basicInfoTab);
            InitializeBasicInfoTab(basicInfoTab);

            // 创建资源使用标签页
            TabPage resourceTab = new TabPage("资源使用");
            resourceTab.Padding = new Padding(10);
            tabControl.TabPages.Add(resourceTab);
            InitializeResourceTab(resourceTab);

            // 创建线程标签页
            TabPage threadsTab = new TabPage("线程");
            threadsTab.Padding = new Padding(10);
            tabControl.TabPages.Add(threadsTab);
            InitializeThreadsTab(threadsTab);

            // 创建模块标签页
            TabPage modulesTab = new TabPage("模块");
            modulesTab.Padding = new Padding(10);
            tabControl.TabPages.Add(modulesTab);
            InitializeModulesTab(modulesTab);

            // 创建子进程标签页
            TabPage childrenTab = new TabPage("子进程");
            childrenTab.Padding = new Padding(10);
            tabControl.TabPages.Add(childrenTab);
            InitializeChildrenTab(childrenTab);

            // 创建关闭按钮
            Button closeButton = new Button();
            closeButton.Text = "关闭";
            closeButton.Dock = DockStyle.Bottom;
            closeButton.Height = 30;
            closeButton.Margin = new Padding(10);
            closeButton.Click += (sender, e) => this.Close();
            this.Controls.Add(closeButton);
        }

        /// <summary>
        /// 初始化基本信息标签页
        /// </summary>
        private void InitializeBasicInfoTab(TabPage tabPage)
        {
            TableLayoutPanel panel = new TableLayoutPanel();
            panel.Dock = DockStyle.Fill;
            panel.AutoScroll = true;
            panel.ColumnCount = 2;
            panel.RowCount = 0;
            panel.GrowStyle = TableLayoutPanelGrowStyle.AddRows;
            panel.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 120));
            panel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            panel.Padding = new Padding(5);
            tabPage.Controls.Add(panel);

            AddInfoRow(panel, "进程名称:", processInfo.Name);
            AddInfoRow(panel, "进程ID:", processInfo.Id.ToString());
            AddInfoRow(panel, "父进程ID:", processInfo.ParentId.ToString());
            AddInfoRow(panel, "描述:", processInfo.Description);
            AddInfoRow(panel, "文件路径:", processInfo.FilePath);
            AddInfoRow(panel, "命令行:", processInfo.CommandLine);
            AddInfoRow(panel, "优先级:", processInfo.Priority.ToString());
            AddInfoRow(panel, "启动时间:", processInfo.StartTime?.ToString("yyyy-MM-dd HH:mm:ss") ?? "未知");
        }

        /// <summary>
        /// 初始化资源使用标签页
        /// </summary>
        private void InitializeResourceTab(TabPage tabPage)
        {
            TableLayoutPanel panel = new TableLayoutPanel();
            panel.Dock = DockStyle.Fill;
            panel.AutoScroll = true;
            panel.ColumnCount = 2;
            panel.RowCount = 0;
            panel.GrowStyle = TableLayoutPanelGrowStyle.AddRows;
            panel.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 120));
            panel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            panel.Padding = new Padding(5);
            tabPage.Controls.Add(panel);

            AddInfoRow(panel, "CPU使用率:", $"{processInfo.CpuUsage:F2}%");
            AddInfoRow(panel, "内存使用:", $"{processInfo.MemoryUsage:F2} MB");
            AddInfoRow(panel, "线程数:", processInfo.ThreadCount.ToString());
            AddInfoRow(panel, "句柄数:", processInfo.HandleCount.ToString());
        }

        /// <summary>
        /// 初始化线程标签页
        /// </summary>
        private void InitializeThreadsTab(TabPage tabPage)
        {
            try
            {
                DataGridView dataGridView = new DataGridView();
                dataGridView.Dock = DockStyle.Fill;
                dataGridView.AutoGenerateColumns = true;
                dataGridView.ReadOnly = true;
                dataGridView.AllowUserToAddRows = false;
                dataGridView.AllowUserToDeleteRows = false;
                
                // 创建线程信息列表
                List<ThreadInfo> threadList = new List<ThreadInfo>();
                
                try
                {
                    Process process = Process.GetProcessById(processInfo.Id);
                    foreach (ProcessThread thread in process.Threads)
                    {
                        threadList.Add(new ThreadInfo
                        {
                            Id = thread.Id,
                            PriorityLevel = thread.PriorityLevel.ToString(),
                            BasePriority = thread.BasePriority,
                            CurrentPriority = thread.CurrentPriority,
                            ThreadState = thread.ThreadState.ToString()
                        });
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError("获取线程信息失败: " + ex.Message);
                }

                dataGridView.DataSource = threadList;
                tabPage.Controls.Add(dataGridView);
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化线程标签页失败: " + ex.Message);
                ShowErrorMessage(tabPage, "无法加载线程信息。");
            }
        }

        /// <summary>
        /// 初始化模块标签页
        /// </summary>
        private void InitializeModulesTab(TabPage tabPage)
        {
            try
            {
                DataGridView dataGridView = new DataGridView();
                dataGridView.Dock = DockStyle.Fill;
                dataGridView.AutoGenerateColumns = true;
                dataGridView.ReadOnly = true;
                dataGridView.AllowUserToAddRows = false;
                dataGridView.AllowUserToDeleteRows = false;

                // 创建模块信息列表
                List<ModuleInfo> moduleList = new List<ModuleInfo>();

                try
                {
                    Process process = Process.GetProcessById(processInfo.Id);
                    foreach (ProcessModule module in process.Modules)
                    {
                        var versionInfo = module.FileVersionInfo;
                        
                        moduleList.Add(new ModuleInfo
                        {
                            Name = module.ModuleName ?? string.Empty,
                            FilePath = module.FileName ?? string.Empty,
                            FileVersion = versionInfo?.FileVersion ?? string.Empty,
                            Description = versionInfo?.FileDescription ?? string.Empty
                        });
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError("获取模块信息失败: " + ex.Message);
                }

                dataGridView.DataSource = moduleList;
                tabPage.Controls.Add(dataGridView);
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化模块标签页失败: " + ex.Message);
                ShowErrorMessage(tabPage, "无法加载模块信息。");
            }
        }

        /// <summary>
        /// 初始化子进程标签页
        /// </summary>
        private void InitializeChildrenTab(TabPage tabPage)
        {
            if (processInfo.Children != null && processInfo.Children.Count > 0)
            {
                DataGridView dataGridView = new DataGridView();
                dataGridView.Dock = DockStyle.Fill;
                dataGridView.AutoGenerateColumns = false;
                dataGridView.ReadOnly = true;
                dataGridView.AllowUserToAddRows = false;
                dataGridView.AllowUserToDeleteRows = false;

                // 添加列
                dataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Id", HeaderText = "进程ID", Width = 80 });
                dataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Name", HeaderText = "进程名称", Width = 150 });
                dataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "MemoryUsage", HeaderText = "内存使用(MB)", Width = 120 });
                dataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "CpuUsage", HeaderText = "CPU使用率(%)", Width = 120 });

                dataGridView.DataSource = processInfo.Children;
                tabPage.Controls.Add(dataGridView);
            }
            else
            {
                ShowErrorMessage(tabPage, "此进程没有子进程。");
            }
        }

        /// <summary>
        /// 添加信息行到面板
        /// </summary>
        private void AddInfoRow(TableLayoutPanel panel, string labelText, string valueText)
        {
            Label label = new Label();
            label.Text = labelText;
            label.AutoSize = true;
            label.Dock = DockStyle.Left;
            label.Padding = new Padding(0, 5, 0, 0);

            Label value = new Label();
            value.Text = valueText;
            value.AutoSize = false;
            value.Dock = DockStyle.Fill;
            value.TextAlign = ContentAlignment.TopLeft;
            value.Padding = new Padding(0, 5, 0, 0);
            value.AutoSize = true;

            panel.RowCount++;
            panel.Controls.Add(label, 0, panel.RowCount - 1);
            panel.Controls.Add(value, 1, panel.RowCount - 1);
        }

        /// <summary>
        /// 显示错误消息
        /// </summary>
        private void ShowErrorMessage(TabPage tabPage, string message)
        {
            Label errorLabel = new Label();
            errorLabel.Text = message;
            errorLabel.Dock = DockStyle.Fill;
            errorLabel.TextAlign = ContentAlignment.MiddleCenter;
            errorLabel.ForeColor = Color.Red;
            tabPage.Controls.Add(errorLabel);
        }

        /// <summary>
        /// 线程信息类
        /// </summary>
        private class ThreadInfo
        {
            /// <summary>
            /// 构造函数，初始化所有属性
            /// </summary>
            public ThreadInfo()
            {
                PriorityLevel = string.Empty;
                ThreadState = string.Empty;
            }
            
            public int Id { get; set; }
            public string PriorityLevel { get; set; }
            public int BasePriority { get; set; }
            public int CurrentPriority { get; set; }
            public string ThreadState { get; set; }
        }

        /// <summary>
        /// 模块信息类
        /// </summary>
        private class ModuleInfo
        {
            /// <summary>
            /// 构造函数，初始化所有属性
            /// </summary>
            public ModuleInfo()
            {
                Name = string.Empty;
                FilePath = string.Empty;
                FileVersion = string.Empty;
                Description = string.Empty;
            }
            
            public string Name { get; set; }
            public string FilePath { get; set; }
            public string FileVersion { get; set; }
            public string Description { get; set; }
        }
    }
}