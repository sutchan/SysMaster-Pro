/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：MainForm.cs
// 文件功能：应用程序主窗口界面及主要功能实现
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.IO;
using System.Reflection;
using System.Threading;
using System.Net;
using System.Net.Sockets;
using System.Net.NetworkInformation;
using Microsoft.Win32;
using SysMasterPro.Modules;
using SysMasterPro.Utils;

namespace SysMasterPro
{
    // 简化版MainForm，只保留必要功能用于测试
    public partial class MainForm : Form
    {
        // 声明必要的字段
        private IContainer? components;
        private TabControl? tabControl;
        private TabPage? tabDashboard;
        private TabPage? tabProcesses;
        private TabPage? tabNetwork;
        private TabPage? tabSettings;
        private TabPage? tabHelp;
        private TabPage? tabProxy;
        private TabPage? tabMemory;
        private StatusStrip? statusStrip;
        private ToolStripStatusLabel? statusLabel;
        private ToolStripStatusLabel? cpuLabel;
        private ToolStripStatusLabel? memoryLabel;
        private ToolStripStatusLabel? toolStripStatusLabel1;
        private System.Windows.Forms.Timer? timerStatusUpdate;
        private NotifyIcon? trayIcon;
        private bool closeToTray = false;
        private CancellationTokenSource? statusBarUpdateCancellationTokenSource;
        private PerformanceMonitor? _performanceMonitor;
        private PerformanceMonitor? performanceMonitor;
        private ProcessManager? processManager;
        private ProxyManager? proxyManager;
        private MemoryCleaner? memoryCleaner;
        
        // 配置选项
        private int updateInterval = 1000; // 默认更新间隔1秒

        public MainForm()
        {
            InitializeComponent();
            
            // 确保窗口可见
            this.Visible = true;
            this.WindowState = FormWindowState.Normal;
            
            // 初始化管理器类
            _performanceMonitor = new PerformanceMonitor();
            performanceMonitor = _performanceMonitor; // 同时初始化两个变量，指向同一个实例
            processManager = new ProcessManager();
            proxyManager = new ProxyManager();
            memoryCleaner = new MemoryCleaner();
            
            // 简化初始化，直接设置基本控件
            SetupBasicUI();
            
            // 加载应用程序设置
            LoadSettings();
            
            // 初始化托盘图标
            InitializeTrayIcon();
        }

        /// <summary>
        /// 析构函数
        /// </summary>
        ~MainForm()
        {
            Dispose(false);
        }
        
        /// <summary>
        /// 释放资源
        /// </summary>
        /// <param name="disposing">是否释放托管资源</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            
            // 释放其他资源
            if (disposing)
            {
                // 释放托盘图标
                if (trayIcon != null)
                {
                    trayIcon.Dispose();
                    trayIcon = null;
                }
            }
            
            base.Dispose(disposing);
        }
        
        /// <summary>
        /// 初始化组件（由设计器自动生成）
        /// </summary>
        private void InitializeComponent()
        {
            components = new System.ComponentModel.Container();
            tabControl = new TabControl();
            tabDashboard = new TabPage();
            tabProcesses = new TabPage();
            tabNetwork = new TabPage();
            tabSettings = new TabPage();
            tabHelp = new TabPage();
            tabProxy = new TabPage();
            tabMemory = new TabPage();
            statusStrip = new StatusStrip();
            toolStripStatusLabel1 = new ToolStripStatusLabel();
            statusLabel = new ToolStripStatusLabel();
            cpuLabel = new ToolStripStatusLabel();
            memoryLabel = new ToolStripStatusLabel();
            timerStatusUpdate = new System.Windows.Forms.Timer(components);
            tabControl.SuspendLayout();
            statusStrip.SuspendLayout();
            SuspendLayout();
            // 
            // tabControl
            // 
            tabControl.Controls.Add(tabDashboard);
            tabControl.Controls.Add(tabProcesses);
            tabControl.Controls.Add(tabNetwork);
            tabControl.Controls.Add(tabSettings);
            tabControl.Controls.Add(tabHelp);
            tabControl.Controls.Add(tabProxy);
            tabControl.Controls.Add(tabMemory);
            tabControl.Dock = DockStyle.Fill;
            tabControl.Location = new Point(0, 0);
            tabControl.Name = "tabControl";
            tabControl.SelectedIndex = 0;
            tabControl.Size = new Size(1084, 725);
            tabControl.TabIndex = 0;
            // 
            // tabDashboard
            // 
            tabDashboard.Location = new Point(4, 29);
            tabDashboard.Name = "tabDashboard";
            tabDashboard.Padding = new Padding(3);
            tabDashboard.Size = new Size(1076, 692);
            tabDashboard.TabIndex = 0;
            tabDashboard.Text = TranslationManager.Instance.GetString("dashboard");
            tabDashboard.UseVisualStyleBackColor = true;
            // 
            // tabProcesses
            // 
            tabProcesses.Location = new Point(4, 29);
            tabProcesses.Name = "tabProcesses";
            tabProcesses.Padding = new Padding(3);
            tabProcesses.Size = new Size(1076, 692);
            tabProcesses.TabIndex = 1;
            tabProcesses.Text = TranslationManager.Instance.GetString("processes");
            tabProcesses.UseVisualStyleBackColor = true;
            // 
            // tabNetwork
            // 
            tabNetwork.Location = new Point(4, 29);
            tabNetwork.Name = "tabNetwork";
            tabNetwork.Padding = new Padding(3);
            tabNetwork.Size = new Size(1076, 692);
            tabNetwork.TabIndex = 2;
            tabNetwork.Text = TranslationManager.Instance.GetString("network");
            tabNetwork.UseVisualStyleBackColor = true;
            // 
            // tabSettings
            // 
            tabSettings.Location = new Point(4, 29);
            tabSettings.Name = "tabSettings";
            tabSettings.Padding = new Padding(3);
            tabSettings.Size = new Size(1076, 692);
            tabSettings.TabIndex = 3;
            tabSettings.Text = TranslationManager.Instance.GetString("settings");
            tabSettings.UseVisualStyleBackColor = true;
            // 
            // tabHelp
            // 
            tabHelp.Location = new Point(4, 29);
            tabHelp.Name = "tabHelp";
            tabHelp.Padding = new Padding(3);
            tabHelp.Size = new Size(1076, 692);
            tabHelp.TabIndex = 4;
            tabHelp.Text = TranslationManager.Instance.GetString("help");
            tabHelp.UseVisualStyleBackColor = true;
            // 
            // tabProxy
            // 
            tabProxy.Location = new Point(4, 29);
            tabProxy.Name = "tabProxy";
            tabProxy.Padding = new Padding(3);
            tabProxy.Size = new Size(1076, 692);
            tabProxy.TabIndex = 5;
            tabProxy.Text = TranslationManager.Instance.GetString("proxy");
            tabProxy.UseVisualStyleBackColor = true;
            // 
            // tabMemory
            // 
            tabMemory.Location = new Point(4, 29);
            tabMemory.Name = "tabMemory";
            tabMemory.Padding = new Padding(3);
            tabMemory.Size = new Size(1076, 692);
            tabMemory.TabIndex = 6;
            tabMemory.Text = TranslationManager.Instance.GetString("memory");
            tabMemory.UseVisualStyleBackColor = true;
            // 
            // statusStrip
            // 
            statusStrip.ImageScalingSize = new Size(20, 20);
            statusStrip.Items.AddRange(new ToolStripItem[] { toolStripStatusLabel1, statusLabel, cpuLabel, memoryLabel });
            statusStrip.Location = new Point(0, 725);
            statusStrip.Name = "statusStrip";
            statusStrip.Size = new Size(1084, 22);
            statusStrip.TabIndex = 1;
            statusStrip.Text = TranslationManager.Instance.GetString("statusStrip");
            // 
            // toolStripStatusLabel1
            // 
            toolStripStatusLabel1.Name = "toolStripStatusLabel1";
            toolStripStatusLabel1.Size = new Size(142, 17);
            toolStripStatusLabel1.Text = "工具条状态标签1";
            // 
            // statusLabel
            // 
            statusLabel.Name = "statusLabel";
            statusLabel.Size = new Size(41, 17);
            statusLabel.Text = "就绪";
            // 
            // cpuLabel
            // 
            cpuLabel.Name = "cpuLabel";
            cpuLabel.Size = new Size(115, 17);
            cpuLabel.Text = "CPU使用率: 0%";
            // 
            // memoryLabel
            // 
            memoryLabel.Name = "memoryLabel";
            memoryLabel.Size = new Size(123, 17);
            memoryLabel.Text = "内存使用率: 0%";
            // 
            // timerStatusUpdate
            // 
            timerStatusUpdate.Interval = 1000;
            // 
            // MainForm
            // 
            AutoScaleDimensions = new SizeF(9F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(1084, 747);
            Controls.Add(tabControl);
            Controls.Add(statusStrip);
            Name = "MainForm";
            Text = "SysMaster Pro";
            Load += MainForm_Load;
            tabControl.ResumeLayout(false);
            statusStrip.ResumeLayout(false);
            statusStrip.PerformLayout();
            ResumeLayout(false);
            PerformLayout();
        }

        /// <summary>
        /// 获取翻译后的字符串（简化版）
        /// </summary>
        /// <param name="key">翻译键</param>
        /// <returns>翻译后的字符串</returns>
        private string T(string key)
        {
            // 简化版：直接返回key
            return key;
        }
        
        /// <summary>
        /// 初始化托盘图标（简化版）
        /// </summary>
        private void InitializeTrayIcon()
        {
            try
            {
                trayIcon = new NotifyIcon
                {
                    Icon = Icon, 
                    Text = Text,
                    Visible = true
                };
                
                // 创建上下文菜单
                ContextMenuStrip contextMenu = new ContextMenuStrip();
                contextMenu.Items.Add("显示", null, (s, e) => ShowForm());
                contextMenu.Items.Add("退出", null, (s, e) => ExitApplication());
                
                trayIcon.ContextMenuStrip = contextMenu;
                trayIcon.DoubleClick += (s, e) => ShowForm();
            }
            catch (Exception ex)
            {
                MessageBox.Show("初始化托盘图标时出错: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        /// <summary>
        /// 显示主窗口
        /// </summary>
        private void ShowForm()
        {
            Show();
            WindowState = FormWindowState.Normal;
            Activate();
        }
        
        /// <summary>
        /// 从托盘显示主窗口
        /// </summary>
        private void ShowFromTray()
        {
            this.Show();
            this.WindowState = FormWindowState.Normal;
            this.BringToFront();
        }
        
        /// <summary>
        /// 启动状态栏更新
        /// </summary>
        private void StartStatusBarUpdate()
        {
            try
            {
                // 确保取消之前的任务
                if (statusBarUpdateCancellationTokenSource != null)
                {
                    statusBarUpdateCancellationTokenSource.Cancel();
                    statusBarUpdateCancellationTokenSource.Dispose();
                }
                
                statusBarUpdateCancellationTokenSource = new CancellationTokenSource();
                
                // 启动性能监控
                if (performanceMonitor != null)
                {
                    performanceMonitor.StartMonitoring(updateInterval);
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("启动状态栏更新时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        /// <summary>
        /// 退出应用程序
        /// </summary>
        private void ExitApplication()
        {
            if (trayIcon != null)
            {
                trayIcon.Visible = false;
            }
            Application.Exit();
        }
        
        /// <summary>
        /// 加载设置（简化版）
        /// </summary>
        private void LoadSettings()
        {
            // 简化版：使用默认设置
            try
            {
                closeToTray = false; // 默认不最小化到托盘
                
                // 性能监控设置
                updateInterval = 1000; // 默认更新间隔为1秒
                
                // 加载语言设置
                LoadLanguageSetting();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"加载配置文件时出错: {ex.Message}", "配置错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }
        
        /// <summary>
        /// 初始化模块
        /// </summary>
        /// <summary>
        /// 设置基本UI界面
        /// </summary>
        private void SetupBasicUI()
        {
            try
            {
                // 简化的标签页初始化
                InitializeSimpleDashboard(tabDashboard);
                InitializeSimpleProcessTab(tabProcesses);
                InitializeSimpleNetworkTab(tabNetwork);
                InitializeSimpleSettingsTab(tabSettings);
                InitializeSimpleHelpTab(tabHelp);
                InitializeMemoryTab(tabMemory);
                
                // 强制刷新界面
                this.Refresh();
                Application.DoEvents();
                
                // 启动状态栏更新
                StartStatusBarUpdate();
            }
            catch (Exception ex)
            {
                Utils.LogManager.LogError("设置UI时出错: " + ex.Message);
                MessageBox.Show("设置UI时出错: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        // 用于存储性能仪表板面板的字典
        private Dictionary<string, Label> performanceLabels = new Dictionary<string, Label>();
        private Dictionary<string, Panel> performancePanels = new Dictionary<string, Panel>();
        
        /// <summary>
        /// 初始化Dashboard标签页
        /// </summary>
        private void InitializeSimpleDashboard(TabPage? tab)
        {
            TableLayoutPanel layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 2,
                ColumnCount = 2,
                RowStyles = { new RowStyle(SizeType.Percent, 50), new RowStyle(SizeType.Percent, 50) },
                ColumnStyles = { new ColumnStyle(SizeType.Percent, 50), new ColumnStyle(SizeType.Percent, 50) }
            };
            
            // 创建CPU面板
            Panel cpuPanel = CreateStatusPanel("CPU使用率", "0%", Color.Green);
            var cpuLabel = GetValueLabelFromPanel(cpuPanel);
            if (cpuLabel != null)
            {
                performanceLabels["cpu"] = cpuLabel;
            }
            performancePanels["cpu"] = cpuPanel;
            layout.Controls.Add(cpuPanel, 0, 0);
            
            // 创建内存面板
            Panel memoryPanel = CreateStatusPanel("内存使用率", "0%", Color.Blue);
            var memoryLabel = GetValueLabelFromPanel(memoryPanel);
            if (memoryLabel != null)
            {
                performanceLabels["memory"] = memoryLabel;
            }
            performancePanels["memory"] = memoryPanel;
            layout.Controls.Add(memoryPanel, 1, 0);
            
            // 创建磁盘面板
            Panel diskPanel = CreateStatusPanel("磁盘活动", "0 MB/s", Color.Green);
            var diskLabel = GetValueLabelFromPanel(diskPanel);
            if (diskLabel != null)
            {
                performanceLabels["disk"] = diskLabel;
            }
            performancePanels["disk"] = diskPanel;
            layout.Controls.Add(diskPanel, 0, 1);
            
            // 创建网络面板
            Panel networkPanel = CreateStatusPanel("网络流量", "0 KB/s", Color.Yellow);
            var networkLabel = GetValueLabelFromPanel(networkPanel);
            if (networkLabel != null)
            {
                performanceLabels["network"] = networkLabel;
            }
            performancePanels["network"] = networkPanel;
            layout.Controls.Add(networkPanel, 1, 1);
            
            tab.Controls.Add(layout);
        }
        
        /// <summary>
        /// 从面板中获取值标签控件
        /// </summary>
        private Label? GetValueLabelFromPanel(Panel panel)
        {
            foreach (Control control in panel.Controls)
            {
                if (control is Label && control.Dock == DockStyle.Fill)
                {
                    return (Label)control;
                }
            }
            return null;
        }
        
        /// <summary>
        /// 根据CPU使用率获取对应的颜色
        /// </summary>
        private Color GetCpuColor(double cpuUsage)
        {
            if (cpuUsage > 90) return Color.Red;
            if (cpuUsage > 70) return Color.Orange;
            if (cpuUsage > 50) return Color.Yellow;
            return Color.Green;
        }
        
        /// <summary>
        /// 根据内存使用率获取对应的颜色
        /// </summary>
        private Color GetMemoryColor(double memoryUsage)
        {
            if (memoryUsage > 90) return Color.Red;
            if (memoryUsage > 70) return Color.Orange;
            if (memoryUsage > 50) return Color.Yellow;
            return Color.Green;
        }
        
        /// <summary>
        /// 创建带颜色和文本的状态面板
        /// </summary>
        private Panel CreateStatusPanel(string title, string value, Color color)
        {
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle,
                BackColor = color
            };
            
            Label titleLabel = new Label
            {
                Text = title,
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 10F, FontStyle.Bold),
                ForeColor = Color.Black
            };
            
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
        
        // 进程列表更新定时器
        private System.Windows.Forms.Timer? processUpdateTimer;
        private DataGridView? processDataGridView;
        
        /// <summary>
        /// 初始化进程标签页
        /// </summary>
        private void InitializeSimpleProcessTab(TabPage? tab)
        {
            // 创建主面板
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };
            
            // 创建标题标签
            Label titleLabel = new Label
            {
                Text = "进程管理",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 12F, FontStyle.Bold),
                Height = 40
            };
            
            // 创建工具栏
            ToolStrip toolStrip = new ToolStrip
            {
                Dock = DockStyle.Top
            };
            
            Button refreshButton = new Button
            {
                Text = "刷新进程",
                Width = 100,
                Height = 30
            };
            refreshButton.Click += RefreshProcessList;
            
            toolStrip.Items.Add(new ToolStripControlHost(refreshButton));
            toolStrip.Items.Add(new ToolStripSeparator());
            
            // 创建进程数据网格视图
            processDataGridView = new DataGridView
            {
                Dock = DockStyle.Fill,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                ReadOnly = true,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize
            };
            
            // 添加列
            processDataGridView.Columns.AddRange(new DataGridViewTextBoxColumn[]
            {
                new DataGridViewTextBoxColumn { Name = "Name", HeaderText = "进程名称", DataPropertyName = "Name" },
                new DataGridViewTextBoxColumn { Name = "ProcessId", HeaderText = "PID", DataPropertyName = "ProcessId" },
                new DataGridViewTextBoxColumn { Name = "CpuUsage", HeaderText = "CPU使用率(%)", DataPropertyName = "CpuUsage" },
                new DataGridViewTextBoxColumn { Name = "MemoryUsage", HeaderText = "内存使用(MB)", DataPropertyName = "MemoryUsage" },
                new DataGridViewTextBoxColumn { Name = "StartTime", HeaderText = "启动时间", DataPropertyName = "StartTime" }
            });
            
            // 配置列格式
            processDataGridView.Columns["CpuUsage"].DefaultCellStyle.Format = "0.00";
            processDataGridView.Columns["MemoryUsage"].DefaultCellStyle.Format = "0.0";
            
            // 创建上下文菜单
            ContextMenuStrip contextMenu = new ContextMenuStrip();
            ToolStripMenuItem killProcessMenuItem = new ToolStripMenuItem("结束进程");
            killProcessMenuItem.Click += KillSelectedProcess;
            contextMenu.Items.Add(killProcessMenuItem);
            processDataGridView.ContextMenuStrip = contextMenu;
            
            // 添加控件到面板
            panel.Controls.Add(processDataGridView);
            panel.Controls.Add(toolStrip);
            panel.Controls.Add(titleLabel);
            tab.Controls.Add(panel);
            
            // 初始化进程更新定时器
            processUpdateTimer = new System.Windows.Forms.Timer();
            processUpdateTimer.Interval = 5000; // 5秒更新一次
            processUpdateTimer.Tick += (s, e) => RefreshProcessList(null, null);
            processUpdateTimer.Start();
            
            // 初始加载进程列表
            RefreshProcessList(null, null);
        }
        
        /// <summary>
        /// 刷新进程列表
        /// </summary>
        private void RefreshProcessList(object sender, EventArgs e)
        {
            try
            {
                // 获取所有进程
            List<ProcessInfo> processes = processManager.GetProcessList();
            
            // 转换为DataTable以便绑定到DataGridView
            DataTable dataTable = new DataTable();
            dataTable.Columns.Add("Name", typeof(string));
            dataTable.Columns.Add("ProcessId", typeof(int));
            dataTable.Columns.Add("CpuUsage", typeof(double));
            dataTable.Columns.Add("MemoryUsage", typeof(double));
            dataTable.Columns.Add("StartTime", typeof(string));
            
            // 填充数据
            foreach (ProcessInfo process in processes)
            {
                DataRow row = dataTable.NewRow();
                row["Name"] = process.Name;
                row["ProcessId"] = process.Id;
                row["CpuUsage"] = process.CpuUsage;
                row["MemoryUsage"] = process.MemoryUsage / 1024 / 1024; // 转换为MB
                row["StartTime"] = process.StartTime.ToString("HH:mm:ss");
                    dataTable.Rows.Add(row);
                }
                
                // 绑定数据到DataGridView
                processDataGridView.DataSource = dataTable;
            }
            catch (Exception ex)
            {
                LogManager.LogError("刷新进程列表时出错: " + ex.Message);
                MessageBox.Show("刷新进程列表时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        /// <summary>
        /// 结束选中的进程
        /// </summary>
        private void KillSelectedProcess(object sender, EventArgs e)
        {
            if (processDataGridView.SelectedRows.Count > 0)
            {
                DataGridViewRow selectedRow = processDataGridView.SelectedRows[0];
                int processId = Convert.ToInt32(selectedRow.Cells["ProcessId"].Value);
                string processName = selectedRow.Cells["Name"].Value.ToString();
                
                DialogResult result = MessageBox.Show(
                    $"确定要结束进程 '{processName}' (PID: {processId}) 吗？", 
                    "确认结束进程", 
                    MessageBoxButtons.YesNo, 
                    MessageBoxIcon.Warning);
                
                if (result == DialogResult.Yes)
                {
                    try
                    {
                        if (processManager != null)
                        {
                            processManager.KillProcess(processId);
                            RefreshProcessList(null, null); // 刷新列表
                        }
                    }
                    catch (Exception ex)
                    {
                        LogManager.LogError("结束进程时出错: " + ex.Message);
                        MessageBox.Show("结束进程时出错: " + ex.Message, "错误", 
                            MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }
            }
        }
        
        // 网络流量更新定时器
        private System.Windows.Forms.Timer? networkUpdateTimer;
        private Dictionary<string, NetworkInterfaceInfo> networkInterfaces = new Dictionary<string, NetworkInterfaceInfo>();
        
        /// <summary>
        /// 网络接口信息类
        /// </summary>
        private class NetworkInterfaceInfo
        {
            public string Name { get; set; }
            public string Description { get; set; }
            public string MacAddress { get; set; }
            public List<IPAddress> IPAddresses { get; set; }
            public long BytesReceived { get; set; }
            public long BytesSent { get; set; }
            public double DownloadSpeed { get; set; }
            public double UploadSpeed { get; set; }
            
            public NetworkInterfaceInfo()
            {
                IPAddresses = new List<IPAddress>();
            }
        }
        
        /// <summary>
        /// 初始化网络标签页
        /// </summary>
        private void InitializeSimpleNetworkTab(TabPage? tab)
        {
            // 创建主面板
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };
            
            // 创建标题标签
            Label titleLabel = new Label
            {
                Text = "网络监控",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 12F, FontStyle.Bold),
                Height = 40
            };
            
            // 创建拆分容器
            SplitContainer splitContainer = new SplitContainer
            {
                Dock = DockStyle.Fill,
                Orientation = Orientation.Horizontal
            };
            
            // 创建网络接口列表
            ListView interfaceListView = new ListView
            {
                Dock = DockStyle.Fill,
                View = View.Details,
                FullRowSelect = true,
                GridLines = true
            };
            interfaceListView.Columns.AddRange(new ColumnHeader[]
            {
                new ColumnHeader { Text = "名称", Width = 150 },
                new ColumnHeader { Text = "描述", Width = 250 },
                new ColumnHeader { Text = "MAC地址", Width = 180 }
            });
            
            // 创建网络流量监控面板
            TableLayoutPanel trafficPanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 2,
                ColumnCount = 2,
                RowStyles = { new RowStyle(SizeType.Percent, 50), new RowStyle(SizeType.Percent, 50) },
                ColumnStyles = { new ColumnStyle(SizeType.Percent, 50), new ColumnStyle(SizeType.Percent, 50) }
            };
            
            // 创建流量统计面板
            Panel downloadPanel = CreateStatusPanel("下载速度", "0 KB/s", Color.Green);
            Panel uploadPanel = CreateStatusPanel("上传速度", "0 KB/s", Color.Blue);
            Panel totalDownloadPanel = CreateStatusPanel("总下载量", "0 MB", Color.Yellow);
            Panel totalUploadPanel = CreateStatusPanel("总上传量", "0 MB", Color.Orange);
            
            // 存储流量面板引用
            performanceLabels["download"] = GetValueLabelFromPanel(downloadPanel);
            performanceLabels["upload"] = GetValueLabelFromPanel(uploadPanel);
            performanceLabels["totalDownload"] = GetValueLabelFromPanel(totalDownloadPanel);
            performanceLabels["totalUpload"] = GetValueLabelFromPanel(totalUploadPanel);
            
            trafficPanel.Controls.Add(downloadPanel, 0, 0);
            trafficPanel.Controls.Add(uploadPanel, 1, 0);
            trafficPanel.Controls.Add(totalDownloadPanel, 0, 1);
            trafficPanel.Controls.Add(totalUploadPanel, 1, 1);
            
            // 添加到拆分容器
            splitContainer.Panel1.Controls.Add(interfaceListView);
            splitContainer.Panel2.Controls.Add(trafficPanel);
            
            // 添加到主面板
            panel.Controls.Add(splitContainer);
            panel.Controls.Add(titleLabel);
            tab.Controls.Add(panel);
            
            // 初始化网络接口数据
            RefreshNetworkInterfaces();
            foreach (var iface in networkInterfaces.Values)
            {
                ListViewItem item = new ListViewItem(iface.Name);
                item.SubItems.Add(iface.Description);
                item.SubItems.Add(iface.MacAddress);
                interfaceListView.Items.Add(item);
            }
            
            // 初始化网络更新定时器
            networkUpdateTimer = new System.Windows.Forms.Timer();
            networkUpdateTimer.Interval = 1000; // 1秒更新一次
            networkUpdateTimer.Tick += (s, e) => UpdateNetworkStatistics();
            networkUpdateTimer.Start();
        }
        
        /// <summary>
        /// 刷新网络接口信息
        /// </summary>
        private void RefreshNetworkInterfaces()
        {
            try
            {
                networkInterfaces.Clear();
                
                // 获取所有网络接口
                foreach (NetworkInterface iface in NetworkInterface.GetAllNetworkInterfaces())
                {
                    // 跳过环回接口和未启用的接口
                    if (iface.NetworkInterfaceType == NetworkInterfaceType.Loopback || 
                        iface.OperationalStatus != OperationalStatus.Up)
                        continue;
                    
                    NetworkInterfaceInfo info = new NetworkInterfaceInfo
                    {
                        Name = iface.Name,
                        Description = iface.Description,
                        MacAddress = iface.GetPhysicalAddress().ToString()
                    };
                    
                    // 获取IP地址
                    IPInterfaceProperties properties = iface.GetIPProperties();
                    foreach (UnicastIPAddressInformation ipInfo in properties.UnicastAddresses)
                    {
                        if (ipInfo.Address.AddressFamily == AddressFamily.InterNetwork)
                        {
                            info.IPAddresses.Add(ipInfo.Address);
                        }
                    }
                    
                    // 获取初始流量统计
                    IPv4InterfaceStatistics stats = iface.GetIPv4Statistics();
                    info.BytesReceived = stats.BytesReceived;
                    info.BytesSent = stats.BytesSent;
                    
                    networkInterfaces[iface.Id] = info;
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("刷新网络接口信息时出错: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 更新网络流量统计
        /// </summary>
        private void UpdateNetworkStatistics()
        {
            try
            {
                long totalBytesReceived = 0;
                long totalBytesSent = 0;
                double totalDownloadSpeed = 0;
                double totalUploadSpeed = 0;
                
                // 计算所有接口的总流量
                foreach (NetworkInterface iface in NetworkInterface.GetAllNetworkInterfaces())
                {
                    if (networkInterfaces.ContainsKey(iface.Id))
                    {
                        IPv4InterfaceStatistics stats = iface.GetIPv4Statistics();
                        NetworkInterfaceInfo info = networkInterfaces[iface.Id];
                        
                        // 计算速度（字节/秒）
                        double downloadSpeed = (stats.BytesReceived - info.BytesReceived);
                        double uploadSpeed = (stats.BytesSent - info.BytesSent);
                        
                        // 更新存储的值
                        info.DownloadSpeed = downloadSpeed;
                        info.UploadSpeed = uploadSpeed;
                        info.BytesReceived = stats.BytesReceived;
                        info.BytesSent = stats.BytesSent;
                        
                        // 累加总流量
                        totalDownloadSpeed += downloadSpeed;
                        totalUploadSpeed += uploadSpeed;
                        totalBytesReceived += stats.BytesReceived;
                        totalBytesSent += stats.BytesSent;
                    }
                }
                
                // 更新UI显示
                if (performanceLabels.ContainsKey("download"))
                {
                    string downloadText = GetFormattedSize(totalDownloadSpeed) + "/s";
                    performanceLabels["download"].Text = downloadText;
                }
                
                if (performanceLabels.ContainsKey("upload"))
                {
                    string uploadText = GetFormattedSize(totalUploadSpeed) + "/s";
                    performanceLabels["upload"].Text = uploadText;
                }
                
                if (performanceLabels.ContainsKey("totalDownload"))
                {
                    performanceLabels["totalDownload"].Text = GetFormattedSize(totalBytesReceived);
                }
                
                if (performanceLabels.ContainsKey("totalUpload"))
                {
                    performanceLabels["totalUpload"].Text = GetFormattedSize(totalBytesSent);
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新网络统计时出错: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 将字节大小格式化为易读的单位
        /// </summary>
        private string GetFormattedSize(double bytes)
        {
            string[] sizes = { "B", "KB", "MB", "GB", "TB" };
            int order = 0;
            while (bytes >= 1024 && order < sizes.Length - 1)
            {
                order++;
                bytes = bytes / 1024;
            }
            
            // 四舍五入到小数点后2位
            return $"{bytes:0.00} {sizes[order]}";
        }
        
        /// <summary>
        /// 初始化设置标签页
        /// </summary>
        private void InitializeSimpleSettingsTab(TabPage? tab)
        {
            // 创建主面板
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };
            
            // 创建标题标签
            Label titleLabel = new Label
            {
                Text = "设置",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 12F, FontStyle.Bold),
                Height = 40
            };
            
            // 创建选项卡控件
            TabControl settingsTabControl = new TabControl
            {
                Dock = DockStyle.Fill
            };
            
            // 创建基本设置标签页
            TabPage generalSettingsTab = new TabPage("基本设置");
            InitializeGeneralSettingsTab(generalSettingsTab);
            
            // 创建语言设置标签页
            TabPage languageSettingsTab = new TabPage("语言设置");
            InitializeLanguageSettingsTab(languageSettingsTab);
            
            // 创建关于标签页
            TabPage aboutTab = new TabPage("关于");
            InitializeAboutTab(aboutTab);
            
            // 添加标签页到控件
            settingsTabControl.TabPages.Add(generalSettingsTab);
            settingsTabControl.TabPages.Add(languageSettingsTab);
            settingsTabControl.TabPages.Add(aboutTab);
            
            // 添加控件到主面板
            panel.Controls.Add(settingsTabControl);
            panel.Controls.Add(titleLabel);
            tab.Controls.Add(panel);
        }
        
        /// <summary>
        /// 初始化基本设置标签页
        /// </summary>
        private void InitializeGeneralSettingsTab(TabPage tab)
        {
            // 创建设置面板
            TableLayoutPanel settingsPanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                Padding = new Padding(20),
                ColumnCount = 2,
                RowCount = 5,
                ColumnStyles = { new ColumnStyle(SizeType.Absolute, 150), new ColumnStyle(SizeType.Percent, 100) },
                RowStyles = { 
                    new RowStyle(SizeType.Absolute, 40), 
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Percent, 100),
                    new RowStyle(SizeType.Absolute, 60)
                }
            };
            
            // 更新间隔设置
            settingsPanel.Controls.Add(new Label { Text = "更新间隔(毫秒):", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 0);
            NumericUpDown updateIntervalNumeric = new NumericUpDown
            {
                Dock = DockStyle.Fill,
                Minimum = 500,
                Maximum = 10000,
                Value = updateInterval, // 使用当前设置的值
                Increment = 500
            };
            settingsPanel.Controls.Add(updateIntervalNumeric, 1, 0);
            
            // 最小化到托盘设置
            settingsPanel.Controls.Add(new Label { Text = "关闭时最小化到托盘:", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 1);
            CheckBox closeToTrayCheckBox = new CheckBox
            {
                Dock = DockStyle.Left,
                Checked = closeToTray
            };
            settingsPanel.Controls.Add(closeToTrayCheckBox, 1, 1);
            
            // 开机自启动设置
            settingsPanel.Controls.Add(new Label { Text = "开机自启动:", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 2);
            CheckBox autoStartCheckBox = new CheckBox
            {
                Dock = DockStyle.Left,
                Checked = IsAutoStartEnabled()
            };
            settingsPanel.Controls.Add(autoStartCheckBox, 1, 2);
            
            // 保存按钮
            Button saveButton = new Button
            {
                Text = "保存设置",
                Width = 150,
                Height = 40
            };
            saveButton.Click += (s, e) =>
            {
                try
                {
                    // 获取配置
                    AppConfig config = ConfigManager.GetConfig();
                    
                    // 更新配置
                    config.General.MinimizeToTray = closeToTrayCheckBox.Checked;
                    config.Performance.UpdateIntervalMs = (int)updateIntervalNumeric.Value;
                    
                    // 保存配置
                    ConfigManager.SaveConfig(config);
                    
                    // 应用设置
                    closeToTray = closeToTrayCheckBox.Checked;
                    updateInterval = (int)updateIntervalNumeric.Value;
                    
                    // 更新自动启动设置
                    SetAutoStart(autoStartCheckBox.Checked);
                    
                    // 重启性能监控以应用新的更新间隔
                    _performanceMonitor.StopMonitoring();
                    _performanceMonitor.StartMonitoring(updateInterval);
                    
                    MessageBox.Show("设置已保存！", "成功", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                catch (Exception ex)
                {
                    LogManager.LogError("保存设置时出错: " + ex.Message);
                    MessageBox.Show("保存设置时出错: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            };
            
            Panel buttonPanel = new Panel { Dock = DockStyle.Fill };
            buttonPanel.Controls.Add(saveButton);
            saveButton.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
            settingsPanel.Controls.Add(new Panel(), 0, 4); // 占位
            settingsPanel.Controls.Add(buttonPanel, 1, 4);
            
            tab.Controls.Add(settingsPanel);
        }
        
        /// <summary>
        /// 初始化语言设置标签页
        /// </summary>
        private void InitializeLanguageSettingsTab(TabPage tab)
        {
            // 创建语言设置面板
            TableLayoutPanel languagePanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                Padding = new Padding(20),
                ColumnCount = 1,
                RowCount = 3,
                RowStyles = { 
                    new RowStyle(SizeType.Absolute, 40), 
                    new RowStyle(SizeType.Percent, 100),
                    new RowStyle(SizeType.Absolute, 60)
                }
            };
            
            // 当前语言信息
            string currentLanguage = TranslationManager.Instance.CurrentCulture.DisplayName ?? "中文";
            languagePanel.Controls.Add(new Label { Text = $"当前语言: {currentLanguage}", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 0);
            
            // 语言列表
            ListView languageListView = new ListView
            {
                Dock = DockStyle.Fill,
                View = View.Details,
                FullRowSelect = true,
                GridLines = true
            };
            languageListView.Columns.Add("语言", -2);
            
            // 添加支持的语言
            languageListView.Items.Add(new ListViewItem("中文"));
            languageListView.Items.Add(new ListViewItem("English"));
            
            // 选中当前语言
            foreach (ListViewItem item in languageListView.Items)
            {
                if (item.Text.Equals(currentLanguage, StringComparison.OrdinalIgnoreCase))
                {
                    item.Selected = true;
                    break;
                }
            }
            
            languagePanel.Controls.Add(languageListView, 0, 1);
            
            // 应用按钮
            Button applyButton = new Button
            {
                Text = "应用语言",
                Width = 150,
                Height = 40
            };
            applyButton.Click += (s, e) =>
            {
                if (languageListView.SelectedItems.Count > 0)
                {
                    string selectedLanguage = languageListView.SelectedItems[0].Text;
                    string languageCode = selectedLanguage == "中文" ? "zh_CN" : "en_US";
                    
                    try
                    {
                        // 更改语言
                        TranslationManager.Instance.ChangeLanguage(languageCode);
                        
                        // 保存语言设置
                        SaveLanguageSetting(languageCode);
                        
                        // 刷新界面翻译
                        RefreshTranslations();
                        
                        MessageBox.Show("语言设置已应用，可能需要重启程序以完全生效。", "成功", 
                            MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                    catch (Exception ex)
                    {
                        LogManager.LogError("更改语言时出错: " + ex.Message);
                        MessageBox.Show("更改语言时出错: " + ex.Message, "错误", 
                            MessageBoxButtons.OK, MessageBoxIcon.Error);
                    }
                }
            };
            
            Panel buttonPanel = new Panel { Dock = DockStyle.Fill };
            buttonPanel.Controls.Add(applyButton);
            applyButton.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
            languagePanel.Controls.Add(buttonPanel, 0, 2);
            
            tab.Controls.Add(languagePanel);
        }
        
        /// <summary>
        /// 初始化关于标签页
        /// </summary>
        private void InitializeAboutTab(TabPage tab)
        {
            // 创建关于面板
            TableLayoutPanel aboutPanel = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                Padding = new Padding(40),
                ColumnCount = 1,
                RowCount = 6,
                RowStyles = { 
                    new RowStyle(SizeType.Absolute, 60),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Percent, 100),
                    new RowStyle(SizeType.Absolute, 60)
                }
            };
            
            // 应用程序图标和名称
            Panel appInfoPanel = new Panel { Dock = DockStyle.Fill };
            PictureBox appIcon = new PictureBox
            {
                Image = this.Icon.ToBitmap(),
                Size = new Size(48, 48),
                SizeMode = PictureBoxSizeMode.StretchImage
            };
            
            Label appNameLabel = new Label
            {
                Text = "SysMaster Pro",
                Font = new Font("Microsoft YaHei UI", 16F, FontStyle.Bold),
                Location = new Point(60, 10)
            };
            
            appInfoPanel.Controls.Add(appIcon);
            appInfoPanel.Controls.Add(appNameLabel);
            aboutPanel.Controls.Add(appInfoPanel, 0, 0);
            
            // 版本信息
            aboutPanel.Controls.Add(new Label { Text = "版本: 1.0.0", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 1);
            aboutPanel.Controls.Add(new Label { Text = "开发者: SysMaster Team", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 2);
            aboutPanel.Controls.Add(new Label { Text = "© 2023 All Rights Reserved", Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft }, 0, 3);
            
            // 检查更新按钮
            Button checkUpdateButton = new Button
            {
                Text = "检查更新",
                Width = 150,
                Height = 40
            };
            checkUpdateButton.Click += CheckUpdate_Click;
            
            Panel buttonPanel = new Panel { Dock = DockStyle.Fill };
            buttonPanel.Controls.Add(checkUpdateButton);
            checkUpdateButton.Anchor = AnchorStyles.Bottom | AnchorStyles.Right;
            aboutPanel.Controls.Add(buttonPanel, 0, 5);
            
            tab.Controls.Add(aboutPanel);
        }
        
        /// <summary>
        /// 检查是否启用了开机自启动
        /// </summary>
        private bool IsAutoStartEnabled()
        {
            try
            {
                using (RegistryKey key = Registry.CurrentUser.OpenSubKey("Software\\Microsoft\\Windows\\CurrentVersion\\Run", false))
                {
                    return key?.GetValue("SysMasterPro") != null;
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("检查开机自启动时出错: " + ex.Message);
                return false;
            }
        }
        
        /// <summary>
        /// 设置开机自启动
        /// </summary>
        private void SetAutoStart(bool enable)
        {
            try
            {
                using (RegistryKey key = Registry.CurrentUser.OpenSubKey("Software\\Microsoft\\Windows\\CurrentVersion\\Run", true))
                {
                    if (enable)
                    {
                        // 启用开机自启动
                        string appPath = Application.ExecutablePath;
                        key?.SetValue("SysMasterPro", appPath);
                    }
                    else
                    {
                        // 禁用开机自启动
                        if (key?.GetValue("SysMasterPro") != null)
                        {
                            key.DeleteValue("SysMasterPro");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("设置开机自启动时出错: " + ex.Message);
                MessageBox.Show("设置开机自启动时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        /// <summary>
        /// 初始化简单的帮助标签页
        /// </summary>
        private void InitializeSimpleHelpTab(TabPage? tab)
        {
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };
            
            Label titleLabel = new Label
            {
                Text = "帮助与支持",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 12F, FontStyle.Bold)
            };
            
            RichTextBox helpText = new RichTextBox
            {
                Multiline = true,
                ReadOnly = true,
                Dock = DockStyle.Fill,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            
            helpText.AppendText("SysMaster Pro 用户指南\n\n");
            helpText.AppendText("欢迎使用 SysMaster Pro！这是一款强大的系统监控和管理工具。\n\n");
            helpText.AppendText("功能介绍:\n");
            helpText.AppendText("- 性能监控：实时监控CPU、内存、磁盘和网络使用情况\n");
            helpText.AppendText("- 进程管理：查看和管理系统进程\n");
            helpText.AppendText("- 网络监控：查看网络连接和流量统计\n");
            helpText.AppendText("- 设置：自定义应用程序行为\n\n");
            helpText.AppendText("如有任何问题，请联系技术支持。");
            
            panel.Controls.Add(helpText);
            panel.Controls.Add(titleLabel);
            tab.Controls.Add(panel);
        }
        
        /// <summary>
        /// 初始化网络标签页
        /// </summary>
        private void InitializeNetworkTab(TabPage tab)
        {
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };
            
            Label titleLabel = new Label
            {
                Text = "网络监控",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 10F, FontStyle.Bold)
            };
            
            Label placeholderLabel = new Label
            {
                Text = "网络监控功能正在开发中",
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 12F)
            };
            
            panel.Controls.Add(placeholderLabel);
            panel.Controls.Add(titleLabel);
            tab.Controls.Add(panel);
        }
        
        /// <summary>
        /// 初始化设置标签页
        /// </summary>
        private void InitializeSettingsTab(TabPage tab)
        {
            TableLayoutPanel layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 3,
                ColumnCount = 1,
                Padding = new Padding(20),
                RowStyles = {
                    new RowStyle(SizeType.Percent, 33),
                    new RowStyle(SizeType.Percent, 33),
                    new RowStyle(SizeType.Percent, 33)
                }
            };
            
            Button generalSettingsButton = new Button
            {
                Text = "基本设置",
                Dock = DockStyle.Top,
                Height = 50,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            generalSettingsButton.Click += Settings_Click;
            
            Button languageButton = new Button
            {
                Text = "语言设置",
                Dock = DockStyle.Top,
                Height = 50,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            languageButton.Click += (s, e) => MessageBox.Show("语言设置功能正在开发中", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
            
            Button aboutButton = new Button
            {
                Text = "关于",
                Dock = DockStyle.Top,
                Height = 50,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            aboutButton.Click += About_Click;
            
            layout.Controls.Add(generalSettingsButton);
            layout.Controls.Add(languageButton);
            layout.Controls.Add(aboutButton);
            tab.Controls.Add(layout);
        }
        
        /// <summary>
        /// 初始化帮助标签页
        /// </summary>
        private void InitializeHelpTab(TabPage tab)
        {
            Panel panel = new Panel
            {
                Dock = DockStyle.Fill,
                BorderStyle = BorderStyle.FixedSingle
            };
            
            Label titleLabel = new Label
            {
                Text = "帮助与支持",
                Dock = DockStyle.Top,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft YaHei UI", 10F, FontStyle.Bold)
            };
            
            FlowLayoutPanel buttonPanel = new FlowLayoutPanel
            {
                Dock = DockStyle.Fill,
                FlowDirection = FlowDirection.TopDown,
                Padding = new Padding(20)
            };
            
            Button checkUpdateButton = new Button
            {
                Text = "检查更新",
                Width = 150,
                Height = 40,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            checkUpdateButton.Click += CheckUpdate_Click;
            
            Button userManualButton = new Button
            {
                Text = "用户手册",
                Width = 150,
                Height = 40,
                Font = new Font("Microsoft YaHei UI", 10F)
            };
            userManualButton.Click += (s, e) => MessageBox.Show("用户手册功能正在开发中", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
            
            buttonPanel.Controls.Add(checkUpdateButton);
            buttonPanel.Controls.Add(userManualButton);
            
            panel.Controls.Add(buttonPanel);
            panel.Controls.Add(titleLabel);
            tab.Controls.Add(panel);
        }
        
        #region 事件处理程序

        private void MainForm_Load(object? sender, EventArgs e)
        {
            try
            {
                // 确保窗口可见
                this.Visible = true;
                this.WindowState = FormWindowState.Normal;
                this.BringToFront();
                this.Activate();
                
                // 简单的加载事件处理
                // MessageBox.Show("应用程序加载完成！", "成功", MessageBoxButtons.OK, MessageBoxIcon.Information);
                
                // 强制刷新界面
                this.Refresh();
                Application.DoEvents();
                
                // 启动性能监控
                StartPerformanceMonitoring();
            }
            catch (Exception ex)
            {
                MessageBox.Show("MainForm_Load 错误: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                // 即使出现错误，也确保窗口可见
                this.Visible = true;
                this.WindowState = FormWindowState.Normal;
            }
        }

        /// <summary>
        /// 更新状态栏显示（简化版，使用StartStatusBarUpdate替代）
        /// </summary>
        private void UpdateStatusBar()
        {
            // 这个方法已被StartStatusBarUpdate方法替代
        }

        private void MainForm_FormClosing(object sender, FormClosingEventArgs e)
        {
            if (e.CloseReason == CloseReason.UserClosing && closeToTray)
            {
                e.Cancel = true;
                this.WindowState = FormWindowState.Minimized;
                this.Hide();
                if (trayIcon != null)
                {
                    try
                    {
                        trayIcon.ShowBalloonTip(2000, "SysMaster Pro", "程序已最小化到系统托盘", ToolTipIcon.Info);
                    }
                    catch { }
                }
            }
            else
            {
                // 停止监控并保存设置
                SaveSettings();
                if (trayIcon != null)
                {
                    try
                    {
                        trayIcon.Dispose();
                    }
                    catch { }
                }
            }
        }

        // 性能监控相关的方法已实现，通过PerformanceMonitor_PerformanceUpdated事件处理程序更新UI

        private void Exit_Click(object sender, EventArgs e)
        {
            try
            {
                // 确保完全退出应用程序
                SaveSettings();
                
                // 停止性能监控
                if (_performanceMonitor != null)
                {
                    try
                    {
                        _performanceMonitor.StopMonitoring();
                        _performanceMonitor.Dispose();
                    }
                    catch { }
                }
                
                // 释放托盘图标
                if (trayIcon != null)
                {
                    try
                    {
                        trayIcon.Dispose();
                    }
                    catch { }
                }
                
                Application.Exit();
            }
            catch (Exception ex)
            {
                MessageBox.Show("退出应用程序时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                Application.Exit();
            }
        }

        private void Settings_Click(object sender, EventArgs e)
        {
            try
            {
                // 创建设置表单并显示
                using (SettingsForm settingsForm = new SettingsForm())
                {
                    // 设置表单初始值
                    settingsForm.UpdateInterval = updateInterval;
                    settingsForm.MinimizeToTray = closeToTray;
                    settingsForm.Language = TranslationManager.Instance.CurrentCulture.TwoLetterISOLanguageName;
                    
                    // 显示表单并检查结果
                    if (settingsForm.ShowDialog() == DialogResult.OK)
                    {
                        // 保存设置
                        settingsForm.SaveSettings();
                        
                        // 更新当前设置
                        updateInterval = settingsForm.UpdateInterval;
                        closeToTray = settingsForm.MinimizeToTray;
                        
                        // 检查语言是否已更改
                        if (settingsForm.Language != TranslationManager.Instance.CurrentCulture.TwoLetterISOLanguageName)
                        {
                            TranslationManager.Instance.ChangeLanguage(settingsForm.Language);
                            RefreshTranslations(); // 刷新所有已翻译的UI元素

                            // 保存语言设置到配置文件
                            SaveLanguageSetting(settingsForm.Language);
                        }
                        
                        // 如果性能监控正在运行，重新启动以应用新的更新间隔
                        if (_performanceMonitor != null)
                        {
                            try
                            {
                                _performanceMonitor.StopMonitoring();
                                _performanceMonitor.StartMonitoring(updateInterval);
                            }
                            catch { }
                        }
                        
                        // 保存设置到配置文件
                        SaveSettings();
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("打开设置时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void About_Click(object sender, EventArgs e)
        {
            MessageBox.Show(
                "SysMaster Pro 1.0.0\n\n" +
                "一款功能强大的系统工具，提供进程管理、性能监控、代理设置和内存优化功能。\n\n" +
                "© 2025 SysMaster Team",
                "关于 SysMaster Pro",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information
            );
        }

        private void CheckUpdate_Click(object sender, EventArgs e)
        {
            CheckForUpdates(sender);
        }
        
        /// <summary>
        /// 检查应用程序更新
        /// </summary>
        private async void CheckForUpdates(object sender)
        {
            // 显示检查更新中消息
            using (CursorChanger cursor = new CursorChanger(Cursors.WaitCursor))
            {
                try
                {
                    // 禁用检查更新按钮防止重复点击
                    Button checkUpdateButton = sender as Button;
                    if (checkUpdateButton != null)
                    {
                        checkUpdateButton.Enabled = false;
                    }
                    
                    // 显示检查中消息
                    string checkingMessage = "正在检查更新...";
                    DialogResult result = MessageBox.Show(checkingMessage, "检查更新", 
                        MessageBoxButtons.OKCancel, MessageBoxIcon.Information);
                    
                    if (result == DialogResult.Cancel)
                    {
                        return;
                    }
                    
                    // 模拟检查更新的异步操作
                    await Task.Delay(2000); // 模拟网络请求延迟
                    
                    // 检查是否有更新（这里使用模拟数据，实际应用中应连接到实际的更新服务器）
                    bool hasUpdate = CheckUpdateStatus();
                    
                    if (hasUpdate)
                    {
                        // 有更新可用
                        result = MessageBox.Show("发现新版本！\n\n版本: 1.1.0\n发布日期: 2023-10-15\n\n更新内容:\n- 优化性能监控模块\n- 修复已知问题\n- 增加新功能\n\n是否前往下载页面？", 
                            "更新可用", MessageBoxButtons.YesNo, MessageBoxIcon.Information);
                        
                        if (result == DialogResult.Yes)
                        {
                            // 打开下载页面
                            try
                            {
                                System.Diagnostics.Process.Start("https://example.com/sysmaster-pro/download");
                            }
                            catch (Exception ex)
                            {
                                LogManager.LogError("打开浏览器时出错: " + ex.Message);
                                MessageBox.Show("无法打开浏览器，请手动访问官方网站。", "错误", 
                                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                            }
                        }
                    }
                    else
                    {
                        // 当前已是最新版本
                        MessageBox.Show("您使用的已是最新版本。", "检查更新", 
                            MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError("检查更新时出错: " + ex.Message);
                    MessageBox.Show("检查更新时出错: " + ex.Message + "\n\n请稍后再试或手动访问官方网站检查更新。", 
                        "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                finally
                {
                    // 恢复按钮状态
                    Button checkUpdateButton = sender as Button;
                    if (checkUpdateButton != null)
                    {
                        checkUpdateButton.Enabled = true;
                    }
                }
            }
        }
        
        /// <summary>
        /// 检查更新状态（实际应用中应连接到实际的更新服务器）
        /// </summary>
        private bool CheckUpdateStatus()
        {
            try
            {
                // 当前版本
                Version currentVersion = new Version("1.0.1");
                
                // 模拟从服务器获取的最新版本
                Version latestVersion = new Version("1.1.0");
                
                // 比较版本
                return latestVersion > currentVersion;
            }
            catch (Exception ex)
            {
                LogManager.LogError("检查更新状态时出错: " + ex.Message);
                return false;
            }
        }
        
        /// <summary>
        /// 临时用于显示等待光标
        /// </summary>
        private class CursorChanger : IDisposable
        {
            private Cursor _oldCursor;
            
            public CursorChanger(Cursor newCursor)
            {
                _oldCursor = Cursor.Current;
                Cursor.Current = newCursor;
            }
            
            public void Dispose()
            {
                Cursor.Current = _oldCursor;
            }
        }

        #endregion

        #region 辅助方法

        private void SaveSettings()
        {
            try
            {
                // 简化版：保存设置
                // 在实际应用中，这里可以将设置保存到配置文件或注册表
                Console.WriteLine($"设置已保存（简化版）: 更新间隔={updateInterval}");
            }
            catch (Exception ex)
            {
                MessageBox.Show($"保存配置文件时出错: {ex.Message}", "配置错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }

        /// <summary>
        /// 刷新所有已翻译的UI元素
        /// </summary>
        private void RefreshTranslations()
        {
            try
            {
                // 设置标签页标题
                tabDashboard.Text = TranslationManager.Instance.GetString("dashboard");
                tabProcesses.Text = TranslationManager.Instance.GetString("processes");
                tabNetwork.Text = TranslationManager.Instance.GetString("network");
                tabSettings.Text = TranslationManager.Instance.GetString("settings");
                tabHelp.Text = TranslationManager.Instance.GetString("help");
                tabProxy.Text = TranslationManager.Instance.GetString("proxy");
                tabMemory.Text = TranslationManager.Instance.GetString("memory");
                statusStrip.Text = TranslationManager.Instance.GetString("statusStrip");

                // 刷新其他需要翻译的UI元素
                // 注意：这里需要根据实际情况添加其他需要翻译的控件
            }
            catch (Exception ex)
            {
                Console.WriteLine("刷新翻译时出错: " + ex.Message);
            }
        }

        /// <summary>
        /// 保存语言设置到配置文件
        /// </summary>
        /// <param name="languageCode">语言代码</param>
        private void SaveLanguageSetting(string languageCode)
        {
            try
            {
                // 从配置管理器获取配置
                AppConfig config = ConfigManager.GetConfig();
                
                // 更新语言设置
                config.General.Language = languageCode;
                
                // 保存配置
                ConfigManager.SaveConfig(config);
            }
            catch (Exception ex)
            {
                Console.WriteLine("保存语言设置时出错: " + ex.Message);
            }
        }

        /// <summary>
        /// 从配置文件加载语言设置
        /// </summary>
        private void LoadLanguageSetting()
        {
            try
            {
                // 从配置管理器加载配置
                AppConfig config = ConfigManager.GetConfig();
                if (!string.IsNullOrEmpty(config.General.Language))
                {
                    // 应用语言设置
                    TranslationManager.Instance.ChangeLanguage(config.General.Language);
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("加载语言设置时出错: " + ex.Message);
            }
        }

        /// <summary>
        /// 启动性能监控
        /// </summary>
        private void StartPerformanceMonitoring()
        {
            try
            {
                // 订阅性能更新事件
                _performanceMonitor.PerformanceUpdated += PerformanceMonitor_PerformanceUpdated;
                
                // 启动性能监控，使用配置的更新间隔
                _performanceMonitor.StartMonitoring(updateInterval);
            }
            catch (Exception ex)
            {
                MessageBox.Show("启动性能监控时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        /// <summary>
        /// 性能数据更新事件处理程序
        /// </summary>
        private void PerformanceMonitor_PerformanceUpdated(object sender, SystemPerformance performanceData)
        {
            try
            {
                this.Invoke((MethodInvoker)delegate
                {
                    // 更新状态栏
                    UpdateStatusBar(performanceData);
                    
                    // 更新仪表板数据
                    if (performanceLabels.ContainsKey("cpu"))
                    {
                        performanceLabels["cpu"].Text = $"{performanceData.CpuUsage:F1}%";
                        performancePanels["cpu"].BackColor = GetCpuColor(performanceData.CpuUsage);
                    }
                    
                    // 计算内存使用率
                    double memoryUsagePercent = performanceData.TotalMemory > 0 
                        ? ((performanceData.TotalMemory - performanceData.AvailableMemory) / (double)performanceData.TotalMemory) * 100 
                        : 0;
                    
                    if (performanceLabels.ContainsKey("memory"))
                    {
                        performanceLabels["memory"].Text = $"{memoryUsagePercent:F1}%";
                        performancePanels["memory"].BackColor = GetMemoryColor(memoryUsagePercent);
                    }
                    
                    // 更新磁盘数据
                    if (performanceLabels.ContainsKey("disk"))
                    {
                        double diskActivity = performanceData.DiskReadRate + performanceData.DiskWriteRate;
                        performanceLabels["disk"].Text = $"{diskActivity:F2} MB/s";
                        performancePanels["disk"].BackColor = diskActivity > 100 ? Color.Yellow : Color.Green;
                    }
                    
                    // 更新网络数据
                    if (performanceLabels.ContainsKey("network"))
                    {
                        double networkActivity = performanceData.NetworkReceiveRate + performanceData.NetworkSendRate;
                        performanceLabels["network"].Text = $"{networkActivity:F2} KB/s";
                        performancePanels["network"].BackColor = networkActivity > 1000 ? Color.Yellow : Color.Green;
                    }
                });
            }
            catch (Exception ex)
            {
                MessageBox.Show("更新性能数据时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        /// <summary>
        /// 更新状态栏显示
        /// </summary>
        private void UpdateStatusBar(SystemPerformance performanceData)
        {
            try
            {
                // 计算内存使用率
                double memoryUsagePercent = performanceData.TotalMemory > 0 
                    ? ((performanceData.TotalMemory - performanceData.AvailableMemory) / (double)performanceData.TotalMemory) * 100 
                    : 0;
                
                cpuLabel.Text = $"CPU: {performanceData.CpuUsage:F1}%";
                memoryLabel.Text = $"内存: {memoryUsagePercent:F1}%";
                statusLabel.Text = $"上次更新: {DateTime.Now.ToString("HH:mm:ss")}";
            }
            catch (Exception ex)
            {
                MessageBox.Show("更新状态栏时出错: " + ex.Message, "错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }



        /// <summary>
        /// 根据名称获取TabPage
        /// </summary>
        private TabPage GetTabPageByName(string name)
        {
            foreach (Control control in this.Controls)
            {
                if (control is TabControl tabControl)
                {
                    foreach (TabPage tabPage in tabControl.TabPages)
                    {
                        if (tabPage.Name.ToLower() == name.ToLower())
                        {
                            return tabPage;
                        }
                    }
                }
            }
            return null;
        }

        #endregion

        // 各选项卡初始化方法将在 MainForm.Tabs.cs 中实现
    }
}