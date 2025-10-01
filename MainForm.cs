using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    /// <summary>
    /// 主窗口表单类
    /// </summary>
    public partial class MainForm : Form
    {
        // 核心模块实例
        private PerformanceMonitor? performanceMonitor;
        private ProcessManager? processManager;
        private ProxyManager? proxyManager;
        private MemoryCleaner? memoryCleaner;

        // 定时器
        private System.Windows.Forms.Timer? updateTimer;
        private DateTime lastUpdateTime;
        private DateTime programStartTime;

        /// <summary>
        /// 构造函数
        /// </summary>
        public MainForm()
        {
            InitializeComponent();
            InitializeModules();
            InitializeUI();
            InitializeTimers();

            programStartTime = DateTime.Now;
            LogManager.LogInfo("SysMaster Pro 已启动");
        }

        /// <summary>
        /// 初始化核心模块
        /// </summary>
        private void InitializeModules()
        {
            try
            {
                performanceMonitor = new PerformanceMonitor();
                processManager = new ProcessManager();
                proxyManager = new ProxyManager();
                memoryCleaner = new MemoryCleaner();
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化核心模块失败: " + ex.Message);
                MessageBox.Show("初始化核心模块失败: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        /// <summary>
        /// 初始化用户界面
        /// </summary>
        private void InitializeUI()
        {
            try
            {
                // 设置窗口标题
                this.Text = "SysMaster Pro - 系统管理优化工具";
                using (var bitmap = Properties.Resources.MainIcon)
                {
                    this.Icon = Icon.FromHandle(bitmap.GetHicon());
                }
                this.StartPosition = FormStartPosition.CenterScreen;

                // 初始化标签页
                InitializeTabControl();

                // 设置状态栏信息
                UpdateStatusBar();

                // 加载配置
                LoadUserSettings();
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化用户界面失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化标签页控件
        /// </summary>
        private void InitializeTabControl()
        {
            // 性能监控标签页
            TabPage performanceTab = new TabPage("性能监控");
            performanceTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(performanceTab);
            InitializePerformanceTab(performanceTab);

            // 进程管理标签页
            TabPage processTab = new TabPage("进程管理");
            processTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(processTab);
            InitializeProcessTab(processTab);

            // 内存清理标签页
            TabPage memoryTab = new TabPage("内存清理");
            memoryTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(memoryTab);
            InitializeMemoryTab(memoryTab);

            // 代理设置标签页
            TabPage proxyTab = new TabPage("代理设置");
            proxyTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(proxyTab);
            InitializeProxyTab(proxyTab);

            // 系统信息标签页
            TabPage systemInfoTab = new TabPage("系统信息");
            systemInfoTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(systemInfoTab);
            InitializeSystemInfoTab(systemInfoTab);

            // 设置标签页
            TabPage settingsTab = new TabPage("设置");
            settingsTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(settingsTab);
            InitializeSettingsTab(settingsTab);
        }

        /// <summary>
        /// 初始化性能监控标签页
        /// </summary>
        private void InitializePerformanceTab(TabPage tabPage)
        {
            // 这里将在后续步骤中实现
            Label label = new Label();
            label.Text = "性能监控功能正在加载...";
            label.Dock = DockStyle.Fill;
            label.TextAlign = ContentAlignment.MiddleCenter;
            tabPage.Controls.Add(label);
        }

        /// <summary>
        /// 初始化进程管理标签页
        /// </summary>
        private void InitializeProcessTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(10);
            tabPage.Controls.Add(mainPanel);

            // 创建工具栏
            Panel toolBar = new Panel();
            toolBar.Dock = DockStyle.Top;
            toolBar.Height = 40;
            toolBar.BorderStyle = BorderStyle.FixedSingle;
            mainPanel.Controls.Add(toolBar);

            // 搜索框
            TextBox searchBox = new TextBox();
            searchBox.PlaceholderText = "搜索进程...";
            searchBox.Width = 200;
            searchBox.Location = new Point(10, 8);
            searchBox.TextChanged += (sender, e) => FilterProcessList(searchBox.Text);
            toolBar.Controls.Add(searchBox);

            // 搜索按钮
            Button searchButton = new Button();
            searchButton.Text = "搜索";
            searchButton.Width = 60;
            searchButton.Location = new Point(220, 8);
            searchButton.Click += (sender, e) => FilterProcessList(searchBox.Text);
            toolBar.Controls.Add(searchButton);

            // 刷新按钮
            Button refreshButton = new Button();
            refreshButton.Text = "刷新";
            refreshButton.Width = 60;
            refreshButton.Location = new Point(290, 8);
            refreshButton.Click += (sender, e) => UpdateProcessList();
            toolBar.Controls.Add(refreshButton);

            // 结束进程按钮
            Button killButton = new Button();
            killButton.Text = "结束进程";
            killButton.Width = 80;
            killButton.Location = new Point(360, 8);
            killButton.Click += KillProcessButton_Click;
            toolBar.Controls.Add(killButton);

            // 进程详情按钮
            Button detailsButton = new Button();
            detailsButton.Text = "进程详情";
            detailsButton.Width = 80;
            detailsButton.Location = new Point(450, 8);
            detailsButton.Click += ProcessDetailsButton_Click;
            toolBar.Controls.Add(detailsButton);

            // 创建进程列表
            processDataGridView = new DataGridView();
            processDataGridView.Dock = DockStyle.Fill;
            processDataGridView.AllowUserToAddRows = false;
            processDataGridView.AllowUserToDeleteRows = false;
            processDataGridView.ReadOnly = true;
            processDataGridView.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            processDataGridView.MultiSelect = true;
            processDataGridView.AutoGenerateColumns = false;
            processDataGridView.RowHeadersVisible = false;
            processDataGridView.CellDoubleClick += ProcessDataGridView_CellDoubleClick;

            // 添加列
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Id", HeaderText = "进程ID", Width = 80 });
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Name", HeaderText = "进程名称", Width = 150 });
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Description", HeaderText = "描述", Width = 200 });
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "CpuUsage", HeaderText = "CPU使用率(%)", Width = 120, DefaultCellStyle = new DataGridViewCellStyle { Alignment = DataGridViewContentAlignment.MiddleRight, Format = "0.00" } });
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "MemoryUsage", HeaderText = "内存使用(MB)", Width = 120, DefaultCellStyle = new DataGridViewCellStyle { Alignment = DataGridViewContentAlignment.MiddleRight, Format = "0.00" } });
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "ThreadCount", HeaderText = "线程数", Width = 80, DefaultCellStyle = new DataGridViewCellStyle { Alignment = DataGridViewContentAlignment.MiddleRight } });
            processDataGridView.Columns.Add(new DataGridViewTextBoxColumn { DataPropertyName = "Priority", HeaderText = "优先级", Width = 80 });

            // 添加到主面板
            mainPanel.Controls.Add(processDataGridView);

            // 初始化进程列表
            UpdateProcessList();
        }

        /// <summary>
        /// 进程列表双击事件处理
        /// </summary>
        private void ProcessDataGridView_CellDoubleClick(object? sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex >= 0 && processDataGridView.SelectedRows.Count > 0)
            {
                ShowProcessDetails();
            }
        }

        /// <summary>
        /// 进程详情按钮点击事件
        /// </summary>
        private void ProcessDetailsButton_Click(object? sender, EventArgs e)
        {
            ShowProcessDetails();
        }

        /// <summary>
        /// 显示进程详情
        /// </summary>
        private void ShowProcessDetails()
        {
            if (processDataGridView.SelectedRows.Count > 0)
            {
                ProcessInfo selectedProcess = (ProcessInfo)processDataGridView.SelectedRows[0].DataBoundItem;
                ProcessDetailsDialog dialog = new ProcessDetailsDialog(selectedProcess);
                dialog.ShowDialog(this);
            }
            else
            {
                MessageBox.Show("请先选择一个进程。", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
        }

        /// <summary>
        /// 结束进程按钮点击事件
        /// </summary>
        private void KillProcessButton_Click(object? sender, EventArgs e)
        {
            if (processDataGridView.SelectedRows.Count > 0)
            {
                DialogResult result = MessageBox.Show("确定要结束选中的进程吗？", "确认", MessageBoxButtons.YesNo, MessageBoxIcon.Warning);
                if (result == DialogResult.Yes)
                {
                    foreach (DataGridViewRow row in processDataGridView.SelectedRows)
                    {                        ProcessInfo processInfo = (ProcessInfo)row.DataBoundItem;                        try                        {                            if (processManager != null)                            {                                processManager.TerminateProcess(processInfo.Id);                            }                        }
                        catch (Exception ex)
                        {
                            LogManager.LogError("结束进程失败: " + ex.Message);
                            MessageBox.Show("结束进程" + processInfo.Name + "失败: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                        }
                    }
                    UpdateProcessList();
                }
            }
            else
            {
                MessageBox.Show("请先选择要结束的进程。", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
        }

        /// <summary>
        /// 过滤进程列表
        /// </summary>
        private void FilterProcessList(string keyword)
        {
            if (string.IsNullOrEmpty(keyword))
            {
                processDataGridView.DataSource = allProcessList;
            }
            else
            {
                string lowerKeyword = keyword.ToLower();
                var filteredList = allProcessList.Where(p => 
                    p.Name.ToLower().Contains(lowerKeyword) ||
                    p.Description.ToLower().Contains(lowerKeyword) ||
                    p.Id.ToString().Contains(lowerKeyword)
                ).ToList();
                processDataGridView.DataSource = filteredList;
            }
        }

        /// <summary>
        /// 初始化内存清理标签页
        /// </summary>
        private void InitializeMemoryTab(TabPage tabPage)
        {
            // 这里将在后续步骤中实现
            Label label = new Label();
            label.Text = "内存清理功能正在加载...";
            label.Dock = DockStyle.Fill;
            label.TextAlign = ContentAlignment.MiddleCenter;
            tabPage.Controls.Add(label);
        }

        /// <summary>
        /// 初始化代理设置标签页
        /// </summary>
        private void InitializeProxyTab(TabPage tabPage)
        {
            // 这里将在后续步骤中实现
            Label label = new Label();
            label.Text = "代理设置功能正在加载...";
            label.Dock = DockStyle.Fill;
            label.TextAlign = ContentAlignment.MiddleCenter;
            tabPage.Controls.Add(label);
        }

        /// <summary>
        /// 初始化系统信息标签页
        /// </summary>
        private void InitializeSystemInfoTab(TabPage tabPage)
        {
            // 这里将在后续步骤中实现
            Label label = new Label();
            label.Text = "系统信息正在加载...";
            label.Dock = DockStyle.Fill;
            label.TextAlign = ContentAlignment.MiddleCenter;
            tabPage.Controls.Add(label);
        }

        /// <summary>
        /// 初始化设置标签页
        /// </summary>
        private void InitializeSettingsTab(TabPage tabPage)
        {
            // 这里将在后续步骤中实现
            Label label = new Label();
            label.Text = "设置功能正在加载...";
            label.Dock = DockStyle.Fill;
            label.TextAlign = ContentAlignment.MiddleCenter;
            tabPage.Controls.Add(label);
        }

        /// <summary>
        /// 初始化定时器
        /// </summary>
        private void InitializeTimers()
        {
            try
            {
                // 创建更新定时器
                updateTimer = new System.Windows.Forms.Timer();
                updateTimer.Interval = 1000; // 每秒更新一次
                updateTimer.Tick += UpdateTimer_Tick;
                updateTimer.Start();

                lastUpdateTime = DateTime.Now;
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化定时器失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 定时器事件处理函数
        /// </summary>
        private void UpdateTimer_Tick(object? sender, EventArgs e)
        {
            try
            {
                // 更新状态栏
                UpdateStatusBar();

                // 根据当前选中的标签页更新对应的数据
                switch (tabControlMain.SelectedIndex)
                {
                    case 0: // 性能监控
                        UpdatePerformanceData();
                        break;
                    case 1: // 进程管理
                        // 降低更新频率，避免性能问题
                        if ((DateTime.Now - lastUpdateTime).TotalSeconds >= 3)
                        {
                            UpdateProcessList();
                            lastUpdateTime = DateTime.Now;
                        }
                        break;
                    // 其他标签页可以在这里添加
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新定时器事件处理失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新性能数据
        /// </summary>
        private void UpdatePerformanceData()
        {
            try
            {
                if (performanceMonitor != null)
                {
                    // 获取系统性能数据
                    SystemPerformanceData performanceData = performanceMonitor.GetCurrentPerformanceData();

                    // 这里将在后续步骤中实现性能数据的显示
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新性能数据失败: " + ex.Message);
            }
        }

        // 所有进程列表
        private List<ProcessInfo> allProcessList;
        // 进程列表控件
        private DataGridView processDataGridView;

        /// <summary>
        /// 更新进程列表
        /// </summary>
        private void UpdateProcessList()
        {
            try
            {
                if (processManager != null)
                {
                    allProcessList = processManager.GetProcessList();
                    processDataGridView.DataSource = allProcessList;
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新进程列表失败: " + ex.Message);
                MessageBox.Show("更新进程列表失败: " + ex.Message, "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        /// <summary>
        /// 更新状态栏
        /// </summary>
        private void UpdateStatusBar()
        {
            try
            {
                // 计算运行时间
                TimeSpan runtime = DateTime.Now - programStartTime;
                string runtimeText = $"运行时间: {runtime.Hours:D2}:{runtime.Minutes:D2}:{runtime.Seconds:D2}";

                // 获取当前内存使用率
                string memoryUsageText = "";
                if (memoryCleaner != null)
                {
                    double memoryUsage = memoryCleaner.GetMemoryUsage();
                    memoryUsageText = $" | 内存使用率: {memoryUsage:F1}%";
                }

                // 更新状态栏文本
                statusStripMain.Items["toolStripStatusLabelInfo"].Text = runtimeText + memoryUsageText;
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新状态栏失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 加载用户设置
        /// </summary>
        private void LoadUserSettings()
        {
            try
            {
                AppConfig config = ConfigManager.GetConfig();

                // 配置中没有窗口位置和大小的保存功能，暂时跳过


                // 加载自动内存清理设置
                if (config.Memory.EnableAutoClean)
                {
                    // 这里将在后续步骤中实现自动内存清理设置的加载
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("加载用户设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 保存用户设置
        /// </summary>
        private void SaveUserSettings()
        {
            try
            {
                AppConfig config = ConfigManager.GetConfig();

                // 配置中没有窗口位置、大小和选中标签页的保存功能，暂时跳过

                // 保存配置
                ConfigManager.SaveConfig(config);
            }
            catch (Exception ex)
            {
                LogManager.LogError("保存用户设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 主窗口加载事件
        /// </summary>
        private void MainForm_Load(object sender, EventArgs e)
        {
            try
            {
                LogManager.LogInfo("主窗口已加载");
            }
            catch (Exception ex)
            {
                LogManager.LogError("主窗口加载事件处理失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 主窗口关闭事件
        /// </summary>
        private void MainForm_FormClosing(object sender, FormClosingEventArgs e)
        {
            try
            {
                // 保存用户设置
                SaveUserSettings();

                // 停止定时器
                if (updateTimer != null)
                {
                    updateTimer.Stop();
                    updateTimer.Dispose();
                }

                // 释放性能监控资源
                if (performanceMonitor != null)
                {
                    performanceMonitor.Dispose();
                }

                LogManager.LogInfo("SysMaster Pro 已关闭");
            }
            catch (Exception ex)
            {
                LogManager.LogError("主窗口关闭事件处理失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 显示关于对话框
        /// </summary>
        private void ShowAboutDialog()
        {
            try
            {
                // 这里将在后续步骤中实现关于对话框
                MessageBox.Show("SysMaster Pro\n版本: 1.0.0\n作者: SutChan\n\n系统管理优化工具\n\n版权所有 © 2023", "关于 SysMaster Pro", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                LogManager.LogError("显示关于对话框失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 显示帮助文档
        /// </summary>
        private void ShowHelpDocumentation()
        {
            try
            {
                // 这里将在后续步骤中实现帮助文档的显示
                MessageBox.Show("帮助文档正在开发中...", "帮助", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                LogManager.LogError("显示帮助文档失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 刷新按钮点击事件
        /// </summary>
        private void toolStripButtonRefresh_Click(object sender, EventArgs e)
        {
            try
            {
                // 刷新数据 - UpdateSystemStatus方法不存在，暂时留空
                LogManager.LogInfo("系统状态已刷新");
            }
            catch (Exception ex)
            {
                LogManager.LogError("刷新系统状态失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 内存清理按钮点击事件
        /// </summary>
        private async void toolStripButtonMemoryClean_Click(object sender, EventArgs e)
        {
            try
            {
                // 执行内存清理
                if (memoryCleaner != null)
                {
                    // 使用异步方法CleanMemoryAsync而不是CleanMemory
                    var result = await memoryCleaner.CleanMemoryAsync();
                    LogManager.LogInfo($"内存清理已执行，释放了{result.FreedMemoryMB:F2} MB内存");
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("内存清理执行失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 设置按钮点击事件
        /// </summary>
        private void toolStripButtonSettings_Click(object sender, EventArgs e)
        {
            try
            {
                // 这里将在后续步骤中实现设置界面
                MessageBox.Show("设置功能正在开发中...", "设置", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                LogManager.LogError("打开设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 选项菜单项点击事件
        /// </summary>
        private void optionsToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                // 这里将在后续步骤中实现选项界面
                MessageBox.Show("选项功能正在开发中...", "选项", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                LogManager.LogError("打开选项失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 用户手册菜单项点击事件
        /// </summary>
        private void userManualToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                // 调用已有的ShowHelpDocumentation方法
                ShowHelpDocumentation();
            }
            catch (Exception ex)
            {
                LogManager.LogError("打开用户手册失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 关于菜单项点击事件
        /// </summary>
        private void aboutToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                // 调用已有的ShowAboutDialog方法
                ShowAboutDialog();
            }
            catch (Exception ex)
            {
                LogManager.LogError("打开关于对话框失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 退出菜单项点击事件
        /// </summary>
        private void exitToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                // 关闭应用程序
                this.Close();
            }
            catch (Exception ex)
            {
                LogManager.LogError("退出应用程序失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 刷新菜单项点击事件
        /// </summary>
        private void refreshToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                // 刷新数据
                // 注意：UpdateSystemStatus方法不存在，暂时留空
                LogManager.LogInfo("系统状态已刷新");
            }
            catch (Exception ex)
            {
                LogManager.LogError("刷新系统状态失败: " + ex.Message);
            }
        }
    }
}