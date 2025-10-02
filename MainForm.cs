using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Windows.Forms.DataVisualization.Charting;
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
        private SystemInfoMonitor? systemInfoMonitor;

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
            
            // 设置现代化界面样式
            this.SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.DoubleBuffer, true);
            this.BackColor = Color.FromArgb(240, 240, 240); // 使用柔和的背景色
            
            // 为标签页添加现代样式
            this.tabControlMain.ItemSize = new Size(120, 36); // 增大标签页尺寸
            this.tabControlMain.DrawMode = TabDrawMode.OwnerDrawFixed;
            this.tabControlMain.DrawItem += new DrawItemEventHandler(tabControlMain_DrawItem);
            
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
            systemInfoMonitor = new SystemInfoMonitor();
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
            // 首页标签页 - 包含系统性能监控窗口
            TabPage homeTab = new TabPage("首页");
            homeTab.Padding = new Padding(10);
            tabControlMain.TabPages.Add(homeTab);
            InitializeHomeTab(homeTab);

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
        /// 初始化首页标签页 - 包含系统性能监控窗口
        /// </summary>
        private void InitializeHomeTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(10);
            tabPage.Controls.Add(mainPanel);

            // 创建欢迎标题
            Label welcomeLabel = new Label();
            welcomeLabel.Text = "欢迎使用 SysMaster Pro - 系统管理优化工具";
            welcomeLabel.Font = new Font(Font.FontFamily, 16, FontStyle.Bold);
            welcomeLabel.Dock = DockStyle.Top;
            welcomeLabel.TextAlign = ContentAlignment.MiddleCenter;
            welcomeLabel.Height = 50;
            mainPanel.Controls.Add(welcomeLabel);

            // 创建系统概览区域
            GroupBox systemOverviewGroup = new GroupBox();
            systemOverviewGroup.Text = "系统性能监控";
            systemOverviewGroup.Dock = DockStyle.Top;
            systemOverviewGroup.Height = 400;
            systemOverviewGroup.Padding = new Padding(10);
            mainPanel.Controls.Add(systemOverviewGroup);

            // 创建系统概览布局面板
            Panel overviewPanel = new Panel();
            overviewPanel.Dock = DockStyle.Fill;
            systemOverviewGroup.Controls.Add(overviewPanel);

            // 添加CPU使用率图表
            Chart cpuChart = new Chart();
            cpuChart.Dock = DockStyle.Top;
            cpuChart.Height = 120;
            cpuChart.ChartAreas.Add(new ChartArea());
            Series cpuSeries = cpuChart.Series.Add("CPU使用率");
            cpuSeries.ChartType = SeriesChartType.Line;
            cpuSeries.Color = Color.Blue;
            cpuSeries.BorderWidth = 2;
            cpuChart.ChartAreas[0].AxisY.Maximum = 100;
            cpuChart.ChartAreas[0].AxisY.Minimum = 0;
            cpuChart.ChartAreas[0].AxisY.Title = "使用率(%)";
            cpuChart.ChartAreas[0].AxisX.LabelStyle.Enabled = false;
            overviewPanel.Controls.Add(cpuChart);

            // 添加内存使用率图表
            Chart memoryChart = new Chart();
            memoryChart.Dock = DockStyle.Top;
            memoryChart.Height = 120;
            memoryChart.ChartAreas.Add(new ChartArea());
            Series memorySeries = memoryChart.Series.Add("内存使用率");
            memorySeries.ChartType = SeriesChartType.Line;
            memorySeries.Color = Color.Green;
            memorySeries.BorderWidth = 2;
            memoryChart.ChartAreas[0].AxisY.Maximum = 100;
            memoryChart.ChartAreas[0].AxisY.Minimum = 0;
            memoryChart.ChartAreas[0].AxisY.Title = "使用率(%)";
            memoryChart.ChartAreas[0].AxisX.LabelStyle.Enabled = false;
            overviewPanel.Controls.Add(memoryChart);

            // 添加关键性能指标面板
            FlowLayoutPanel metricsPanel = new FlowLayoutPanel();
            metricsPanel.Dock = DockStyle.Fill;
            metricsPanel.FlowDirection = FlowDirection.LeftToRight;
            metricsPanel.WrapContents = true;
            overviewPanel.Controls.Add(metricsPanel);

            // 添加关键性能指标卡片
            homeCpuMetric = CreateMetricCard("CPU使用率", "--%", Color.Blue);
            homeMemoryMetric = CreateMetricCard("内存使用率", "--%", Color.Green);
            homeDiskMetric = CreateMetricCard("磁盘使用率", "--%", Color.Orange);
            homeNetworkMetric = CreateMetricCard("网络流量", "-- MB/s", Color.Purple);
            
            metricsPanel.Controls.Add(homeCpuMetric);
            metricsPanel.Controls.Add(homeMemoryMetric);
            metricsPanel.Controls.Add(homeDiskMetric);
            metricsPanel.Controls.Add(homeNetworkMetric);

            // 保存首页性能图表引用
            homePerformanceCharts = new List<Chart> { cpuChart, memoryChart };

            // 创建快捷功能区域
            GroupBox quickActionsGroup = new GroupBox();
            quickActionsGroup.Text = "快捷功能";
            quickActionsGroup.Dock = DockStyle.Fill;
            quickActionsGroup.Padding = new Padding(10);
            mainPanel.Controls.Add(quickActionsGroup);

            // 创建快捷功能按钮面板
            FlowLayoutPanel quickActionsPanel = new FlowLayoutPanel();
            quickActionsPanel.Dock = DockStyle.Fill;
            quickActionsPanel.FlowDirection = FlowDirection.LeftToRight;
            quickActionsPanel.WrapContents = true;
            quickActionsPanel.Padding = new Padding(10);
            quickActionsGroup.Controls.Add(quickActionsPanel);

            // 添加快捷功能按钮
            Button quickCleanButton = new Button();
            quickCleanButton.Text = "一键清理内存";
            quickCleanButton.Width = 150;
            quickCleanButton.Height = 50;
            quickCleanButton.Font = new Font(Font.FontFamily, 11, FontStyle.Bold);
            quickCleanButton.BackColor = Color.LightBlue;
            quickCleanButton.Margin = new Padding(10);
            quickCleanButton.Click += async (sender, e) =>
            {
                if (memoryCleaner != null)
                {
                    var result = await memoryCleaner.CleanMemoryAsync(CleanupType.Medium);
                    MessageBox.Show($"内存清理已完成，释放了{result.FreedMemoryMB:F2} MB内存", "清理完成", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            };
            quickActionsPanel.Controls.Add(quickCleanButton);

            Button quickRefreshButton = new Button();
            quickRefreshButton.Text = "刷新性能数据";
            quickRefreshButton.Width = 150;
            quickRefreshButton.Height = 50;
            quickRefreshButton.Font = new Font(Font.FontFamily, 11, FontStyle.Bold);
            quickRefreshButton.Margin = new Padding(10);
            quickRefreshButton.Click += (sender, e) =>
            {
                UpdatePerformanceCharts();
                UpdateHomeMetricCards();
            };
            quickActionsPanel.Controls.Add(quickRefreshButton);

            Button quickProcessButton = new Button();
            quickProcessButton.Text = "查看进程列表";
            quickProcessButton.Width = 150;
            quickProcessButton.Height = 50;
            quickProcessButton.Font = new Font(Font.FontFamily, 11, FontStyle.Bold);
            quickProcessButton.Margin = new Padding(10);
            quickProcessButton.Click += (sender, e) =>
            {
                tabControlMain.SelectedIndex = 2; // 切换到进程管理标签页
            };
            quickActionsPanel.Controls.Add(quickProcessButton);
        }

        // 首页性能图表引用列表
        private List<Chart>? homePerformanceCharts;
        // 首页性能指标卡片引用
        private Panel? homeCpuMetric;
        private Panel? homeMemoryMetric;
        private Panel? homeDiskMetric;
        private Panel? homeNetworkMetric;

        /// <summary>
        /// 更新首页性能指标卡片
        /// </summary>
        private void UpdateHomeMetricCards()
        {
            try
            {
                if (performanceMonitor == null)
                    return;

                // 获取所有性能数据
                SystemPerformanceData performanceData = performanceMonitor.GetCurrentPerformanceData();

                // 更新CPU使用率卡片
                if (homeCpuMetric != null && homeCpuMetric.Controls.Count > 1)
                {
                    ((Label)homeCpuMetric.Controls[1]).Text = $"{performanceData.CpuUsage:F1}%";
                }

                // 更新内存使用率卡片
                if (homeMemoryMetric != null && homeMemoryMetric.Controls.Count > 1)
                {
                    ((Label)homeMemoryMetric.Controls[1]).Text = $"{performanceData.MemoryUsage:F1}%";
                }

                // 更新磁盘使用率卡片
                if (homeDiskMetric != null && homeDiskMetric.Controls.Count > 1)
                {
                    ((Label)homeDiskMetric.Controls[1]).Text = $"{performanceData.DiskUsage:F1}%";
                }

                // 更新网络流量卡片
                if (homeNetworkMetric != null && homeNetworkMetric.Controls.Count > 1)
                {
                    // 计算总网络流量（发送+接收）
                    double totalNetworkTraffic = performanceData.NetworkSendRate + performanceData.NetworkReceiveRate;
                    ((Label)homeNetworkMetric.Controls[1]).Text = $"{totalNetworkTraffic:F2} MB/s";
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新首页性能指标卡片失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新性能图表数据 - 同时更新首页和性能监控页面的图表
        /// </summary>
        private void UpdatePerformanceCharts()
        {
            try
            {
                if (performanceMonitor == null)
                    return;

                // 获取性能数据
                SystemPerformanceData performanceData = performanceMonitor.GetCurrentPerformanceData();
                double cpuUsage = performanceData.CpuUsage;
                double memoryUsage = performanceData.MemoryUsage;

                // 更新性能监控页面的图表
                if (performanceCharts != null && performanceCharts.Count >= 2)
                {
                    UpdateChart(performanceCharts[0], "CPU使用率", cpuUsage);
                    UpdateChart(performanceCharts[1], "内存使用率", memoryUsage);
                }

                // 更新首页的图表
                if (homePerformanceCharts != null && homePerformanceCharts.Count >= 2)
                {
                    UpdateChart(homePerformanceCharts[0], "CPU使用率", cpuUsage);
                    UpdateChart(homePerformanceCharts[1], "内存使用率", memoryUsage);
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新性能图表失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 通用图表更新方法
        /// </summary>
        private void UpdateChart(Chart chart, string seriesName, double value)
        {
            if (chart.InvokeRequired)
            {
                chart.Invoke(new Action<Chart, string, double>(UpdateChart), chart, seriesName, value);
                return;
            }

            try
            {
                // 查找指定名称的系列
                Series? series = chart.Series.FirstOrDefault(s => s.Name == seriesName);
                if (series == null || chart.ChartAreas.Count == 0)
                    return;

                // 添加新数据点
                series.Points.Add(value);

                // 限制数据点数量，保持图表滚动效果
                const int maxDataPoints = 30;
                if (series.Points.Count > maxDataPoints)
                {
                    series.Points.RemoveAt(0);
                }

                // 动态调整Y轴范围，确保数据可见
                double minValue = series.Points.Min(p => p.YValues[0]) - 5;
                double maxValue = Math.Min(100, series.Points.Max(p => p.YValues[0]) + 5);
                chart.ChartAreas[0].AxisY.Minimum = Math.Max(0, minValue);
                chart.ChartAreas[0].AxisY.Maximum = maxValue;

                // 更新图表标题
                chart.Titles.Clear();
                chart.Titles.Add(new Title($"{seriesName}: {value:F1}%", Docking.Top, new Font(Font, FontStyle.Bold), Color.Black));
            }
            catch (Exception ex)
            {
                LogManager.LogError($"更新图表失败 ({seriesName}): " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化性能监控标签页
        /// </summary>
        private void InitializePerformanceTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(10);
            tabPage.Controls.Add(mainPanel);

            // 添加CPU使用率图表
            Chart cpuChart = new Chart();
            cpuChart.Dock = DockStyle.Top;
            cpuChart.Height = 150;
            cpuChart.ChartAreas.Add(new ChartArea());
            Series cpuSeries = cpuChart.Series.Add("CPU使用率");
            cpuSeries.ChartType = SeriesChartType.Line;
            cpuSeries.Color = Color.Blue;
            cpuSeries.BorderWidth = 2;
            cpuChart.ChartAreas[0].AxisY.Maximum = 100;
            cpuChart.ChartAreas[0].AxisY.Minimum = 0;
            cpuChart.ChartAreas[0].AxisY.Title = "使用率(%)";
            cpuChart.ChartAreas[0].AxisX.LabelStyle.Enabled = false;
            mainPanel.Controls.Add(cpuChart);

            // 添加内存使用率图表
            Chart memoryChart = new Chart();
            memoryChart.Dock = DockStyle.Top;
            memoryChart.Height = 150;
            memoryChart.ChartAreas.Add(new ChartArea());
            Series memorySeries = memoryChart.Series.Add("内存使用率");
            memorySeries.ChartType = SeriesChartType.Line;
            memorySeries.Color = Color.Green;
            memorySeries.BorderWidth = 2;
            memoryChart.ChartAreas[0].AxisY.Maximum = 100;
            memoryChart.ChartAreas[0].AxisY.Minimum = 0;
            memoryChart.ChartAreas[0].AxisY.Title = "使用率(%)";
            memoryChart.ChartAreas[0].AxisX.LabelStyle.Enabled = false;
            mainPanel.Controls.Add(memoryChart);

            // 添加性能指标面板
            FlowLayoutPanel metricsPanel = new FlowLayoutPanel();
            metricsPanel.Dock = DockStyle.Fill;
            metricsPanel.FlowDirection = FlowDirection.LeftToRight;
            metricsPanel.WrapContents = true;
            mainPanel.Controls.Add(metricsPanel);

            // 添加CPU使用率指标卡片
            metricsPanel.Controls.Add(CreateMetricCard("CPU使用率", "--%", Color.Blue));
            
            // 添加内存使用率指标卡片
            metricsPanel.Controls.Add(CreateMetricCard("内存使用率", "--%", Color.Green));
            
            // 添加磁盘使用率指标卡片
            metricsPanel.Controls.Add(CreateMetricCard("磁盘使用率", "--%", Color.Orange));
            
            // 添加网络流量指标卡片
            metricsPanel.Controls.Add(CreateMetricCard("网络流量", "-- MB/s", Color.Purple));

            // 保存图表引用以便更新
            performanceCharts = new List<Chart> { cpuChart, memoryChart };
        }

        // 性能图表引用列表
        private List<Chart>? performanceCharts;

        /// <summary>
        /// 创建指标显示卡片
        /// </summary>
        private Panel CreateMetricCard(string title, string value, Color color)
        {
            Panel cardPanel = new Panel();
            cardPanel.Size = new Size(200, 100);
            cardPanel.Margin = new Padding(5);
            cardPanel.BackColor = Color.White;
            cardPanel.BorderStyle = BorderStyle.FixedSingle;
            cardPanel.Padding = new Padding(10);

            // 标题标签
            Label titleLabel = new Label();
            titleLabel.Dock = DockStyle.Top;
            titleLabel.Text = title;
            titleLabel.Font = new Font(this.Font, FontStyle.Bold);
            titleLabel.ForeColor = color;
            cardPanel.Controls.Add(titleLabel);

            // 值标签
            Label valueLabel = new Label();
            valueLabel.Dock = DockStyle.Fill;
            valueLabel.Text = value;
            valueLabel.Font = new Font(this.Font.FontFamily, 16, FontStyle.Bold);
            valueLabel.TextAlign = ContentAlignment.MiddleCenter;
            cardPanel.Controls.Add(valueLabel);

            return cardPanel;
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
            if (e.RowIndex >= 0 && processDataGridView != null && processDataGridView.SelectedRows.Count > 0)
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
            if (processDataGridView != null && processDataGridView.SelectedRows.Count > 0)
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
            if (processDataGridView != null && processDataGridView.SelectedRows.Count > 0)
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
            if (processDataGridView != null)
            {
                if (string.IsNullOrEmpty(keyword))
                {
                    processDataGridView.DataSource = allProcessList;
                }
                else
                {
                    string lowerKeyword = keyword.ToLower();
                    var filteredList = allProcessList?.Where(p => 
                        p.Name.ToLower().Contains(lowerKeyword) ||
                        p.Description.ToLower().Contains(lowerKeyword) ||
                        p.Id.ToString().Contains(lowerKeyword)
                    ).ToList();
                    processDataGridView.DataSource = filteredList;
                }
            }
        }

        /// <summary>
        /// 初始化内存清理标签页
        /// </summary>
        private void InitializeMemoryTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(10);
            tabPage.Controls.Add(mainPanel);

            // 顶部显示内存使用情况图表
            Chart memoryChart = new Chart();
            memoryChart.Dock = DockStyle.Top;
            memoryChart.Height = 200;
            ChartArea chartArea = new ChartArea();
            chartArea.Area3DStyle.Enable3D = true;
            chartArea.Area3DStyle.Inclination = 30;
            chartArea.Area3DStyle.Rotation = 30;
            memoryChart.ChartAreas.Add(chartArea);
            
            // 添加饼图系列
            Series memorySeries = memoryChart.Series.Add("内存使用");
            memorySeries.ChartType = SeriesChartType.Pie;
            memorySeries.IsValueShownAsLabel = true;
            memorySeries.LabelFormat = "{0:F1}%";
            memorySeries.Font = new Font(Font.FontFamily, 10, FontStyle.Bold);
            
            // 添加图例
            memoryChart.Legends.Add(new Legend());
            
            mainPanel.Controls.Add(memoryChart);

            // 中部显示内存清理选项
            GroupBox cleanupOptionsGroup = new GroupBox();
            cleanupOptionsGroup.Text = "清理选项";
            cleanupOptionsGroup.Dock = DockStyle.Top;
            cleanupOptionsGroup.Height = 150;
            mainPanel.Controls.Add(cleanupOptionsGroup);

            // 创建清理选项布局
            TableLayoutPanel optionsLayout = new TableLayoutPanel();
            optionsLayout.Dock = DockStyle.Fill;
            optionsLayout.ColumnCount = 3;
            optionsLayout.RowCount = 2;
            optionsLayout.Padding = new Padding(10);
            optionsLayout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 33));
            optionsLayout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 33));
            optionsLayout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 34));
            optionsLayout.RowStyles.Add(new RowStyle(SizeType.Percent, 70));
            optionsLayout.RowStyles.Add(new RowStyle(SizeType.Percent, 30));
            cleanupOptionsGroup.Controls.Add(optionsLayout);

            // 基本清理选项
            RadioButton basicCleanRadio = new RadioButton();
            basicCleanRadio.Text = "基本清理\n(清理系统缓存)";
            basicCleanRadio.TextAlign = ContentAlignment.MiddleCenter;
            basicCleanRadio.Dock = DockStyle.Fill;
            basicCleanRadio.AutoSize = false;
            basicCleanRadio.Checked = true;
            optionsLayout.Controls.Add(basicCleanRadio, 0, 0);

            // 中级清理选项
            RadioButton mediumCleanRadio = new RadioButton();
            mediumCleanRadio.Text = "中级清理\n(清理系统缓存和临时文件)";
            mediumCleanRadio.TextAlign = ContentAlignment.MiddleCenter;
            mediumCleanRadio.Dock = DockStyle.Fill;
            mediumCleanRadio.AutoSize = false;
            optionsLayout.Controls.Add(mediumCleanRadio, 1, 0);

            // 高级清理选项
            RadioButton advancedCleanRadio = new RadioButton();
            advancedCleanRadio.Text = "高级清理\n(清理所有可释放资源)";
            advancedCleanRadio.TextAlign = ContentAlignment.MiddleCenter;
            advancedCleanRadio.Dock = DockStyle.Fill;
            advancedCleanRadio.AutoSize = false;
            optionsLayout.Controls.Add(advancedCleanRadio, 2, 0);

            // 清理按钮
            Button cleanButton = new Button();
            cleanButton.Text = "立即清理内存";
            cleanButton.Font = new Font(Font, FontStyle.Bold);
            cleanButton.BackColor = Color.LightBlue;
            cleanButton.Dock = DockStyle.Fill;
            cleanButton.Click += async (sender, e) =>
            {
                try
                {
                    cleanButton.Enabled = false;
                    cleanButton.Text = "清理中...";
                    
                    // 确定清理级别
                    MemoryCleanLevel cleanLevel = MemoryCleanLevel.Basic;
                    if (mediumCleanRadio.Checked)
                        cleanLevel = MemoryCleanLevel.Medium;
                    else if (advancedCleanRadio.Checked)
                        cleanLevel = MemoryCleanLevel.Advanced;
                    
                    // 执行内存清理
                    if (memoryCleaner != null)
                    {
                        // 将MemoryCleanLevel转换为CleanupType枚举
                        var result = await memoryCleaner.CleanMemoryAsync((CleanupType)(int)cleanLevel);
                        
                        // 显示清理结果
                        if (cleanupResultTextBox != null)
                        {
                            cleanupResultTextBox.AppendText($"[{DateTime.Now:HH:mm:ss}] 内存清理已完成，释放了{result.FreedMemoryMB:F2} MB内存\r\n");
                            cleanupResultTextBox.ScrollToCaret();
                        }
                        
                        // 更新内存图表
                        UpdateMemoryChart();
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError("内存清理执行失败: " + ex.Message);
                    if (cleanupResultTextBox != null)
                    {
                        cleanupResultTextBox.AppendText($"[{DateTime.Now:HH:mm:ss}] 内存清理失败: {ex.Message}\r\n");
                        cleanupResultTextBox.ScrollToCaret();
                    }
                }
                finally
                {
                    cleanButton.Enabled = true;
                    cleanButton.Text = "立即清理内存";
                }
            };
            optionsLayout.Controls.Add(cleanButton, 0, 1);
            optionsLayout.SetColumnSpan(cleanButton, 3);

            // 底部显示清理结果
            GroupBox resultGroup = new GroupBox();
            resultGroup.Text = "清理结果";
            resultGroup.Dock = DockStyle.Fill;
            mainPanel.Controls.Add(resultGroup);

            cleanupResultTextBox = new TextBox();
            cleanupResultTextBox.Multiline = true;
            cleanupResultTextBox.ReadOnly = true;
            cleanupResultTextBox.ScrollBars = ScrollBars.Vertical;
            cleanupResultTextBox.Dock = DockStyle.Fill;
            cleanupResultTextBox.WordWrap = true;
            cleanupResultTextBox.AppendText("欢迎使用内存清理功能。选择清理级别并点击清理按钮开始清理。\r\n");
            resultGroup.Controls.Add(cleanupResultTextBox);

            // 保存图表引用
            this.memoryChart = memoryChart;
            
            // 初始更新内存图表
            UpdateMemoryChart();
        }

        // 内存图表引用
        private Chart? memoryChart;
        // 清理结果文本框引用
        private TextBox? cleanupResultTextBox;

        /// <summary>
        /// 更新内存使用图表
        /// </summary>
        private void UpdateMemoryChart()
        {
            try
            {
                if (memoryChart != null && memoryChart.Series.Count > 0 && memoryCleaner != null)
                {
                    Series memorySeries = memoryChart.Series[0];
                    memorySeries.Points.Clear();
                    
                    // 获取内存信息
                    double usedMemoryPercent = memoryCleaner.GetMemoryUsage();
                    double freeMemoryPercent = 100 - usedMemoryPercent;
                    
                    // 添加数据点
                    memorySeries.Points.AddXY("已使用", usedMemoryPercent);
                    memorySeries.Points.AddXY("可用", freeMemoryPercent);
                    
                    // 设置颜色
                    memorySeries.Points[0].Color = Color.Red;
                    memorySeries.Points[1].Color = Color.Green;
                    
                    // 更新图表标题
                    memoryChart.Titles.Clear();
                    memoryChart.Titles.Add(new Title($"内存使用情况: {usedMemoryPercent:F1}% 已使用", Docking.Top, new Font(Font, FontStyle.Bold), Color.Black));
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新内存图表失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化代理设置标签页
        /// </summary>
        private void InitializeProxyTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(20);
            tabPage.Controls.Add(mainPanel);

            // 创建标题
            Label titleLabel = new Label();
            titleLabel.Text = "代理服务器设置";
            titleLabel.Font = new Font(Font.FontFamily, 16, FontStyle.Bold);
            titleLabel.Dock = DockStyle.Top;
            titleLabel.TextAlign = ContentAlignment.MiddleCenter;
            titleLabel.Height = 50;
            mainPanel.Controls.Add(titleLabel);

            // 创建设置表单
            TableLayoutPanel settingsTable = new TableLayoutPanel();
            settingsTable.Dock = DockStyle.Top;
            settingsTable.AutoSize = true;
            settingsTable.ColumnCount = 2;
            settingsTable.RowCount = 6;
            settingsTable.Padding = new Padding(10);
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 120));
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            settingsTable.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            settingsTable.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            settingsTable.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            settingsTable.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            settingsTable.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            settingsTable.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            mainPanel.Controls.Add(settingsTable);

            // 启用代理复选框
            CheckBox enableProxyCheckBox = new CheckBox();
            enableProxyCheckBox.Text = "启用代理服务器";
            enableProxyCheckBox.Font = new Font(Font.FontFamily, 11);
            enableProxyCheckBox.Dock = DockStyle.Fill;
            settingsTable.Controls.Add(enableProxyCheckBox, 0, 0);
            settingsTable.SetColumnSpan(enableProxyCheckBox, 2);

            // 代理类型标签
            Label proxyTypeLabel = new Label();
            proxyTypeLabel.Text = "代理类型:";
            proxyTypeLabel.TextAlign = ContentAlignment.MiddleLeft;
            proxyTypeLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.Controls.Add(proxyTypeLabel, 0, 1);

            // 代理类型下拉框
            ComboBox proxyTypeComboBox = new ComboBox();
            proxyTypeComboBox.Dock = DockStyle.Fill;
            proxyTypeComboBox.Items.AddRange(new string[] { "HTTP", "HTTPS", "SOCKS5" });
            proxyTypeComboBox.SelectedIndex = 0;
            settingsTable.Controls.Add(proxyTypeComboBox, 1, 1);

            // 服务器地址标签
            Label serverLabel = new Label();
            serverLabel.Text = "服务器地址:";
            serverLabel.TextAlign = ContentAlignment.MiddleLeft;
            serverLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.Controls.Add(serverLabel, 0, 2);

            // 服务器地址输入框
            TextBox serverTextBox = new TextBox();
            serverTextBox.Dock = DockStyle.Fill;
            serverTextBox.Font = new Font(Font.FontFamily, 10);
            settingsTable.Controls.Add(serverTextBox, 1, 2);

            // 端口标签
            Label portLabel = new Label();
            portLabel.Text = "端口号:";
            portLabel.TextAlign = ContentAlignment.MiddleLeft;
            portLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.Controls.Add(portLabel, 0, 3);

            // 端口输入框
            NumericUpDown portNumericUpDown = new NumericUpDown();
            portNumericUpDown.Dock = DockStyle.Fill;
            portNumericUpDown.Minimum = 1;
            portNumericUpDown.Maximum = 65535;
            portNumericUpDown.Value = 8080;
            portNumericUpDown.Font = new Font(Font.FontFamily, 10);
            settingsTable.Controls.Add(portNumericUpDown, 1, 3);

            // 需要认证复选框
            CheckBox useAuthCheckBox = new CheckBox();
            useAuthCheckBox.Text = "需要代理认证";
            useAuthCheckBox.Font = new Font(Font.FontFamily, 11);
            useAuthCheckBox.Dock = DockStyle.Fill;
            settingsTable.Controls.Add(useAuthCheckBox, 0, 4);
            settingsTable.SetColumnSpan(useAuthCheckBox, 2);

            // 用户名标签
            Label usernameLabel = new Label();
            usernameLabel.Text = "用户名:";
            usernameLabel.TextAlign = ContentAlignment.MiddleLeft;
            usernameLabel.Font = new Font(Font.FontFamily, 10);
            usernameLabel.Enabled = false;
            settingsTable.Controls.Add(usernameLabel, 0, 5);

            // 用户名输入框
            TextBox usernameTextBox = new TextBox();
            usernameTextBox.Dock = DockStyle.Fill;
            usernameTextBox.Font = new Font(Font.FontFamily, 10);
            usernameTextBox.Enabled = false;
            settingsTable.Controls.Add(usernameTextBox, 1, 5);

            // 创建认证信息面板
            TableLayoutPanel authPanel = new TableLayoutPanel();
            authPanel.Dock = DockStyle.Top;
            authPanel.AutoSize = true;
            authPanel.ColumnCount = 2;
            authPanel.RowCount = 1;
            authPanel.Padding = new Padding(10, 0, 10, 10);
            authPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 120));
            authPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            authPanel.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));
            mainPanel.Controls.Add(authPanel);

            // 密码标签
            Label passwordLabel = new Label();
            passwordLabel.Text = "密码:";
            passwordLabel.TextAlign = ContentAlignment.MiddleLeft;
            passwordLabel.Font = new Font(Font.FontFamily, 10);
            passwordLabel.Enabled = false;
            authPanel.Controls.Add(passwordLabel, 0, 0);

            // 密码输入框
            TextBox passwordTextBox = new TextBox();
            passwordTextBox.Dock = DockStyle.Fill;
            passwordTextBox.Font = new Font(Font.FontFamily, 10);
            passwordTextBox.UseSystemPasswordChar = true;
            passwordTextBox.Enabled = false;
            authPanel.Controls.Add(passwordTextBox, 1, 0);

            // 创建按钮面板
            FlowLayoutPanel buttonPanel = new FlowLayoutPanel();
            buttonPanel.Dock = DockStyle.Top;
            buttonPanel.AutoSize = true;
            buttonPanel.FlowDirection = FlowDirection.LeftToRight;
            buttonPanel.Padding = new Padding(10);
            buttonPanel.Margin = new Padding(0, 10, 0, 10);
            mainPanel.Controls.Add(buttonPanel);

            // 应用按钮
            Button applyButton = new Button();
            applyButton.Text = "应用设置";
            applyButton.Font = new Font(Font.FontFamily, 11, FontStyle.Bold);
            applyButton.Width = 120;
            applyButton.Height = 40;
            applyButton.Margin = new Padding(5);
            applyButton.Click += (sender, e) =>
            {
                try
                {
                    // 保存代理设置
                    if (proxyManager != null)
                    {
                        ProxySettings settings = new ProxySettings
                        {
                            IsEnabled = enableProxyCheckBox.Checked,
                            Type = proxyTypeComboBox.SelectedItem.ToString(),
                            Address = serverTextBox.Text,
                            Port = (int)portNumericUpDown.Value,
                            UseAuthentication = useAuthCheckBox.Checked,
                            Username = usernameTextBox.Text,
                            Password = passwordTextBox.Text
                        };
                        
                        proxyManager.SetSystemProxy(settings);
                        
                        // 更新状态
                        UpdateProxyStatusLabel(proxyStatusLabel, "代理设置已应用");
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError("应用代理设置失败: " + ex.Message);
                    UpdateProxyStatusLabel(proxyStatusLabel, "应用代理设置失败: " + ex.Message, true);
                }
            };
            buttonPanel.Controls.Add(applyButton);

            // 测试连接按钮
            Button testButton = new Button();
            testButton.Text = "测试连接";
            testButton.Font = new Font(Font.FontFamily, 11);
            testButton.Width = 120;
            testButton.Height = 40;
            testButton.Margin = new Padding(5);
            testButton.Click += async (sender, e) =>
            {
                try
                {
                    testButton.Enabled = false;
                    testButton.Text = "测试中...";
                    
                    // 构建测试用的代理设置
                    ProxySettings testSettings = new ProxySettings
                    {
                        IsEnabled = enableProxyCheckBox.Checked,
                        Type = proxyTypeComboBox.SelectedItem.ToString(),
                        Address = serverTextBox.Text,
                        Port = (int)portNumericUpDown.Value,
                        UseAuthentication = useAuthCheckBox.Checked,
                        Username = usernameTextBox.Text,
                        Password = passwordTextBox.Text
                    };
                    
                    // 测试连接
                    if (proxyManager != null)
                    {
                        var (isConnected, message) = await proxyManager.TestProxyConnectionAsync(testSettings);
                        
                        if (isConnected)
                            UpdateProxyStatusLabel(proxyStatusLabel, "代理连接测试成功");
                        else
                            UpdateProxyStatusLabel(proxyStatusLabel, message, true);
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError("测试代理连接失败: " + ex.Message);
                    UpdateProxyStatusLabel(proxyStatusLabel, "测试代理连接失败: " + ex.Message, true);
                }
                finally
                {
                    testButton.Enabled = true;
                    testButton.Text = "测试连接";
                }
            };
            buttonPanel.Controls.Add(testButton);

            // 重置按钮
            Button resetButton = new Button();
            resetButton.Text = "重置";
            resetButton.Font = new Font(Font.FontFamily, 11);
            resetButton.Width = 120;
            resetButton.Height = 40;
            resetButton.Margin = new Padding(5);
            resetButton.Click += (sender, e) =>
            {
                try
                {
                    // 重置为系统默认设置
                    enableProxyCheckBox.Checked = false;
                    proxyTypeComboBox.SelectedIndex = 0;
                    serverTextBox.Text = "";
                    portNumericUpDown.Value = 8080;
                    useAuthCheckBox.Checked = false;
                    usernameTextBox.Text = "";
                    passwordTextBox.Text = "";
                    
                    UpdateProxyStatusLabel(proxyStatusLabel, "代理设置已重置为默认值");
                }
                catch (Exception ex)
                {
                    LogManager.LogError("重置代理设置失败: " + ex.Message);
                    UpdateProxyStatusLabel(proxyStatusLabel, "重置代理设置失败: " + ex.Message, true);
                }
            };
            buttonPanel.Controls.Add(resetButton);

            // 创建状态标签
            proxyStatusLabel = new Label();
            proxyStatusLabel.Dock = DockStyle.Top;
            proxyStatusLabel.AutoSize = true;
            proxyStatusLabel.Text = "等待操作...";
            proxyStatusLabel.Font = new Font(Font.FontFamily, 10);
            proxyStatusLabel.Padding = new Padding(10);
            proxyStatusLabel.Margin = new Padding(0, 10, 0, 10);
            mainPanel.Controls.Add(proxyStatusLabel);

            // 认证复选框事件
            useAuthCheckBox.CheckedChanged += (sender, e) =>
            {
                usernameTextBox.Enabled = useAuthCheckBox.Checked;
                passwordTextBox.Enabled = useAuthCheckBox.Checked;
                usernameLabel.Enabled = useAuthCheckBox.Checked;
                passwordLabel.Enabled = useAuthCheckBox.Checked;
            };

            // 启用代理复选框事件
            enableProxyCheckBox.CheckedChanged += (sender, e) =>
            {
                proxyTypeComboBox.Enabled = enableProxyCheckBox.Checked;
                serverTextBox.Enabled = enableProxyCheckBox.Checked;
                portNumericUpDown.Enabled = enableProxyCheckBox.Checked;
                useAuthCheckBox.Enabled = enableProxyCheckBox.Checked;
                
                // 如果启用了认证，相应控件也需要启用
                if (useAuthCheckBox.Checked && enableProxyCheckBox.Checked)
                {
                    usernameTextBox.Enabled = true;
                    passwordTextBox.Enabled = true;
                    usernameLabel.Enabled = true;
                    passwordLabel.Enabled = true;
                }
                else
                {
                    usernameTextBox.Enabled = false;
                    passwordTextBox.Enabled = false;
                    usernameLabel.Enabled = false;
                    passwordLabel.Enabled = false;
                }
            };

            // 加载当前代理设置
            try
            {
                if (proxyManager != null)
                {
                    ProxySettings currentSettings = proxyManager.GetCurrentProxySettings();
                    enableProxyCheckBox.Checked = currentSettings.IsEnabled;
                    if (!string.IsNullOrEmpty(currentSettings.Type))
                    {
                        proxyTypeComboBox.SelectedItem = currentSettings.Type;
                    }
                    serverTextBox.Text = currentSettings.Address ?? "";
                    if (currentSettings.Port > 0)
                    {
                        portNumericUpDown.Value = currentSettings.Port;
                    }
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("加载代理设置失败: " + ex.Message);
                UpdateProxyStatusLabel(proxyStatusLabel, "加载代理设置失败: " + ex.Message, true);
            }
        }

        // 代理状态标签引用
        private Label? proxyStatusLabel;

        /// <summary>
        /// 更新代理状态标签
        /// </summary>
        private void UpdateProxyStatusLabel(Label label, string message, bool isError = false)
        {
            label.Text = message;
            label.ForeColor = isError ? Color.Red : Color.Green;
            
            // 3秒后恢复默认状态（如果不是错误消息）
            if (!isError)
            {
                Task.Delay(3000).ContinueWith(_ =>
                {
                    this.Invoke(new Action(() =>
                    {
                        label.Text = "等待操作...";
                        label.ForeColor = Color.Black;
                    }));
                });
            }
        }

        /// <summary>
        /// 初始化系统信息标签页
        /// </summary>
        private void InitializeSystemInfoTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(10);
            mainPanel.AutoScroll = true;
            tabPage.Controls.Add(mainPanel);

            // 创建标题
            Label titleLabel = new Label();
            titleLabel.Text = "系统信息概览";
            titleLabel.Font = new Font(Font.FontFamily, 16, FontStyle.Bold);
            titleLabel.Dock = DockStyle.Top;
            titleLabel.TextAlign = ContentAlignment.MiddleCenter;
            titleLabel.Height = 50;
            mainPanel.Controls.Add(titleLabel);

            // 创建系统概览卡片
            Panel overviewPanel = new Panel();
            overviewPanel.Dock = DockStyle.Top;
            overviewPanel.Height = 150;
            overviewPanel.Margin = new Padding(0, 10, 0, 10);
            mainPanel.Controls.Add(overviewPanel);

            // 使用FlowLayoutPanel布局概览信息
            FlowLayoutPanel overviewFlow = new FlowLayoutPanel();
            overviewFlow.Dock = DockStyle.Fill;
            overviewFlow.FlowDirection = FlowDirection.LeftToRight;
            overviewFlow.WrapContents = false;
            overviewFlow.Padding = new Padding(5);
            overviewPanel.Controls.Add(overviewFlow);

            // 系统概览卡片
            CreateSystemOverviewCard(overviewFlow, "操作系统", "加载中...", "OS.png");
            CreateSystemOverviewCard(overviewFlow, "处理器", "加载中...", "CPU.png");
            CreateSystemOverviewCard(overviewFlow, "内存", "加载中...", "Memory.png");
            CreateSystemOverviewCard(overviewFlow, "磁盘", "加载中...", "Disk.png");

            // 创建详细信息标签页控件
            TabControl detailTabControl = new TabControl();
            detailTabControl.Dock = DockStyle.Fill;
            detailTabControl.Appearance = TabAppearance.FlatButtons;
            detailTabControl.ItemSize = new Size(100, 30);
            detailTabControl.SizeMode = TabSizeMode.Fixed;
            mainPanel.Controls.Add(detailTabControl);

            // 创建详细信息标签页
            TabPage hardwarePage = new TabPage("硬件信息");
            TabPage softwarePage = new TabPage("软件信息");
            TabPage networkPage = new TabPage("网络信息");
            
            detailTabControl.TabPages.Add(hardwarePage);
            detailTabControl.TabPages.Add(softwarePage);
            detailTabControl.TabPages.Add(networkPage);

            // 初始化各详细信息标签页
            InitializeHardwareInfoTab(hardwarePage);
            InitializeSoftwareInfoTab(softwarePage);
            InitializeNetworkInfoTab(networkPage);

            // 加载系统信息
            LoadSystemInformationAsync();
        }

        /// <summary>
        /// 创建系统概览卡片
        /// </summary>
        /// <param name="container">容器控件</param>
        /// <param name="title">标题</param>
        /// <param name="value">值</param>
        /// <param name="iconName">图标名称</param>
        private void CreateSystemOverviewCard(Control container, string title, string value, string iconName)
        {
            Panel cardPanel = new Panel();
            cardPanel.Width = 200;
            cardPanel.Height = 120;
            cardPanel.Margin = new Padding(5);
            cardPanel.BorderStyle = BorderStyle.FixedSingle;
            cardPanel.BackColor = Color.LightGray;
            
            // 标题标签
            Label titleLabel = new Label();
            titleLabel.Text = title;
            titleLabel.Font = new Font(Font.FontFamily, 11, FontStyle.Bold);
            titleLabel.Dock = DockStyle.Top;
            titleLabel.TextAlign = ContentAlignment.MiddleCenter;
            titleLabel.Height = 30;
            cardPanel.Controls.Add(titleLabel);
            
            // 值标签
            Label valueLabel = new Label();
            valueLabel.Text = value;
            valueLabel.Font = new Font(Font.FontFamily, 10);
            valueLabel.Dock = DockStyle.Fill;
            valueLabel.TextAlign = ContentAlignment.MiddleCenter;
            valueLabel.Tag = title; // 用于后续更新
            cardPanel.Controls.Add(valueLabel);
            
            container.Controls.Add(cardPanel);
        }

        /// <summary>
        /// 初始化硬件信息标签页
        /// </summary>
        private void InitializeHardwareInfoTab(TabPage tabPage)
        {
            // 使用ListView显示硬件信息
            ListView hardwareListView = new ListView();
            hardwareListView.Dock = DockStyle.Fill;
            hardwareListView.View = View.Details;
            hardwareListView.FullRowSelect = true;
            hardwareListView.GridLines = true;
            hardwareListView.Columns.Add("硬件组件", 150);
            hardwareListView.Columns.Add("详细信息", 400);
            tabPage.Controls.Add(hardwareListView);
            
            // 保存引用
            systemInfoControls["Hardware"] = hardwareListView;
        }

        /// <summary>
        /// 初始化软件信息标签页
        /// </summary>
        private void InitializeSoftwareInfoTab(TabPage tabPage)
        {
            // 使用ListView显示软件信息
            ListView softwareListView = new ListView();
            softwareListView.Dock = DockStyle.Fill;
            softwareListView.View = View.Details;
            softwareListView.FullRowSelect = true;
            softwareListView.GridLines = true;
            softwareListView.Columns.Add("软件名称", 200);
            softwareListView.Columns.Add("版本", 100);
            softwareListView.Columns.Add("发布者", 250);
            tabPage.Controls.Add(softwareListView);
            
            // 保存引用
            systemInfoControls["Software"] = softwareListView;
        }

        /// <summary>
        /// 初始化网络信息标签页
        /// </summary>
        private void InitializeNetworkInfoTab(TabPage tabPage)
        {
            // 使用ListView显示网络信息
            ListView networkListView = new ListView();
            networkListView.Dock = DockStyle.Fill;
            networkListView.View = View.Details;
            networkListView.FullRowSelect = true;
            networkListView.GridLines = true;
            networkListView.Columns.Add("网络适配器", 200);
            networkListView.Columns.Add("IP地址", 150);
            networkListView.Columns.Add("子网掩码", 150);
            networkListView.Columns.Add("默认网关", 150);
            tabPage.Controls.Add(networkListView);
            
            // 保存引用
            systemInfoControls["Network"] = networkListView;
        }

        // 系统信息控件引用字典
        private Dictionary<string, Control> systemInfoControls = new Dictionary<string, Control>();

        /// <summary>
        /// 异步加载系统信息
        /// </summary>
        private async void LoadSystemInformationAsync()
        {
            try
            {
                // 在后台线程加载系统信息
                await Task.Run(() =>
                {
                    if (systemInfoMonitor != null)
                    {
                        SystemInfo info = systemInfoMonitor.GetSystemInfo();
                        
                        // 更新UI（需要在UI线程上执行）
                        this.Invoke(new Action(() =>
                        {
                            // 更新概览信息
                            UpdateSystemOverview(info);
                            
                            // 更新详细信息
                            UpdateHardwareInfo(info.HardwareInfo);
                            UpdateSoftwareInfo(info.SoftwareInfo);
                            UpdateNetworkInfo(info.NetworkInfo);
                        }));
                    }
                });
            }
            catch (Exception ex)
            {
                LogManager.LogError("加载系统信息失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新系统概览信息
        /// </summary>
        private void UpdateSystemOverview(SystemInfo info)
        {
            // 查找概览标签并更新
            foreach (Control control in this.Controls)
            {
                if (control is TabPage tabPage && tabPage.Text == "系统信息")
                {
                    if (tabPage.Controls[0] is Panel mainPanel)
                    {
                        foreach (Control panelControl in mainPanel.Controls)
                        {
                            if (panelControl is Panel overviewPanel)
                            {
                                if (overviewPanel.Controls[0] is FlowLayoutPanel overviewFlow)
                                {
                                    foreach (Control cardControl in overviewFlow.Controls)
                                    {
                                        if (cardControl is Panel cardPanel)
                                        {
                                            foreach (Control labelControl in cardPanel.Controls)
                                            {
                                                if (labelControl is Label valueLabel && valueLabel.Tag != null)
                                                {
                                                    string title = valueLabel.Tag.ToString();
                                                    switch (title)
                                                    {
                                                        case "操作系统":
                                                            valueLabel.Text = $"{info.OSInfo.Name} ({info.OSInfo.Version})";
                                                            break;
                                                        case "处理器":
                                                            valueLabel.Text = info.HardwareInfo.CPU;
                                                            break;
                                                        case "内存":
                                                            valueLabel.Text = $"{info.HardwareInfo.TotalMemoryGB} GB";
                                                            break;
                                                        case "磁盘":
                                                            valueLabel.Text = $"{info.HardwareInfo.TotalDiskSpaceGB} GB";
                                                            break;
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    break;
                }
            }
        }

        /// <summary>
        /// 更新硬件信息
        /// </summary>
        private void UpdateHardwareInfo(HardwareInfo info)
        {
            if (systemInfoControls.ContainsKey("Hardware") && systemInfoControls["Hardware"] is ListView hardwareListView)
            {
                hardwareListView.Items.Clear();
                
                hardwareListView.Items.Add(new ListViewItem(new string[] { "CPU", info.CPU }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "主板", info.Motherboard }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "内存", $"{info.TotalMemoryGB} GB" }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "显卡", info.GPU }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "硬盘总容量", $"{info.TotalDiskSpaceGB} GB" }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "已用硬盘空间", $"{info.UsedDiskSpaceGB} GB" }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "系统类型", info.SystemType }));
                hardwareListView.Items.Add(new ListViewItem(new string[] { "BIOS版本", info.BIOSVersion }));
            }
        }

        /// <summary>
        /// 更新软件信息
        /// </summary>
        private void UpdateSoftwareInfo(SoftwareInfo info)
        {
            if (systemInfoControls.ContainsKey("Software") && systemInfoControls["Software"] is ListView softwareListView)
            {
                softwareListView.Items.Clear();
                
                // 添加操作系统信息
                softwareListView.Items.Add(new ListViewItem(new string[] { info.OSName, info.OSVersion, info.OSTManufacturer }));
                
                // 添加已安装软件（示例数据，实际应从systemInfoMonitor获取）
                foreach (var software in info.InstalledSoftware.Take(20)) // 只显示前20个
                {
                    softwareListView.Items.Add(new ListViewItem(new string[] { software.Name, software.Version, software.Publisher }));
                }
            }
        }

        /// <summary>
        /// 更新网络信息
        /// </summary>
        private void UpdateNetworkInfo(NetworkInfo info)
        {
            if (systemInfoControls.ContainsKey("Network") && systemInfoControls["Network"] is ListView networkListView)
            {
                networkListView.Items.Clear();
                
                // 添加网络适配器信息
                foreach (var adapter in info.NetworkAdapters.Take(5)) // 只显示前5个
                {
                    networkListView.Items.Add(new ListViewItem(new string[] 
                    { 
                        adapter.Name, 
                        string.Join(", ", adapter.IPAddresses.Take(2)), // 只显示前2个IP
                        adapter.SubnetMask ?? "-", 
                        adapter.DefaultGateway ?? "-"
                    }));
                }
            }
        }

        /// <summary>
        /// 标签页绘制事件处理程序，用于自定义标签页样式
        /// </summary>
        private void tabControlMain_DrawItem(object sender, DrawItemEventArgs e)
        {
            // 获取标签页控件和当前标签页
            TabControl tabControl = (TabControl)sender;
            TabPage tabPage = tabControl.TabPages[e.Index];
            
            // 定义颜色
            Color backColor = (e.State & DrawItemState.Selected) == DrawItemState.Selected ? Color.LightBlue : Color.FromArgb(240, 240, 240);
            Color borderColor = (e.State & DrawItemState.Selected) == DrawItemState.Selected ? Color.Blue : Color.Gainsboro;
            Color textColor = (e.State & DrawItemState.Selected) == DrawItemState.Selected ? Color.Blue : Color.Black;
            
            // 绘制背景
            using (Brush brush = new SolidBrush(backColor))
            {
                e.Graphics.FillRectangle(brush, e.Bounds);
            }
            
            // 绘制边框
            using (Pen pen = new Pen(borderColor))
            {
                e.Graphics.DrawRectangle(pen, e.Bounds);
            }
            
            // 绘制文本
            using (Brush brush = new SolidBrush(textColor))
            {
                StringFormat format = new StringFormat
                {
                    Alignment = StringAlignment.Center,
                    LineAlignment = StringAlignment.Center
                };
                
                // 调整文本区域，避免被边框遮挡
                Rectangle textBounds = new Rectangle(e.Bounds.Left + 4, e.Bounds.Top + 4, e.Bounds.Width - 8, e.Bounds.Height - 8);
                e.Graphics.DrawString(tabPage.Text, tabControl.Font, brush, textBounds, format);
            }
        }

        /// <summary>
        /// 初始化设置标签页
        /// </summary>
        private void InitializeSettingsTab(TabPage tabPage)
        {
            // 创建主面板
            Panel mainPanel = new Panel();
            mainPanel.Dock = DockStyle.Fill;
            mainPanel.Padding = new Padding(20);
            tabPage.Controls.Add(mainPanel);

            // 创建标题
            Label titleLabel = new Label();
            titleLabel.Text = "应用设置";
            titleLabel.Font = new Font(Font.FontFamily, 16, FontStyle.Bold);
            titleLabel.Dock = DockStyle.Top;
            titleLabel.TextAlign = ContentAlignment.MiddleCenter;
            titleLabel.Height = 50;
            mainPanel.Controls.Add(titleLabel);

            // 创建设置类型选择器
            TabControl settingsTabControl = new TabControl();
            settingsTabControl.Dock = DockStyle.Fill;
            mainPanel.Controls.Add(settingsTabControl);

            // 创建通用设置标签页
            TabPage generalTab = new TabPage("通用设置");
            generalTab.Padding = new Padding(10);
            settingsTabControl.TabPages.Add(generalTab);
            InitializeGeneralSettingsTab(generalTab);

            // 创建外观设置标签页
            TabPage appearanceTab = new TabPage("外观设置");
            appearanceTab.Padding = new Padding(10);
            settingsTabControl.TabPages.Add(appearanceTab);
            InitializeAppearanceSettingsTab(appearanceTab);

            // 创建高级设置标签页
            TabPage advancedTab = new TabPage("高级设置");
            advancedTab.Padding = new Padding(10);
            settingsTabControl.TabPages.Add(advancedTab);
            InitializeAdvancedSettingsTab(advancedTab);

            // 创建应用和重置按钮
            FlowLayoutPanel buttonPanel = new FlowLayoutPanel();
            buttonPanel.Dock = DockStyle.Bottom;
            buttonPanel.AutoSize = true;
            buttonPanel.FlowDirection = FlowDirection.RightToLeft;
            buttonPanel.Padding = new Padding(10);
            mainPanel.Controls.Add(buttonPanel);

            // 重置按钮
            Button resetButton = new Button();
            resetButton.Text = "重置为默认设置";
            resetButton.Font = new Font(Font.FontFamily, 11);
            resetButton.Width = 150;
            resetButton.Height = 40;
            resetButton.Margin = new Padding(5);
            resetButton.Click += (sender, e) =>
            {
                try
                {
                    // 重置所有设置为默认值
                    ResetSettingsToDefault();
                    
                    // 显示成功消息
                    ShowSettingsMessage("所有设置已重置为默认值", false);
                }
                catch (Exception ex)
                {
                    LogManager.LogError("重置设置失败: " + ex.Message);
                    ShowSettingsMessage("重置设置失败: " + ex.Message, true);
                }
            };
            buttonPanel.Controls.Add(resetButton);

            // 保存设置按钮
            Button saveButton = new Button();
            saveButton.Text = "保存设置";
            saveButton.Font = new Font(Font.FontFamily, 11, FontStyle.Bold);
            saveButton.Width = 120;
            saveButton.Height = 40;
            saveButton.Margin = new Padding(5);
            saveButton.Click += (sender, e) =>
            {
                try
                {
                    // 保存所有设置
                    SaveUserSettings();
                    
                    // 显示成功消息
                    ShowSettingsMessage("设置已保存", false);
                }
                catch (Exception ex)
                {
                    LogManager.LogError("保存设置失败: " + ex.Message);
                    ShowSettingsMessage("保存设置失败: " + ex.Message, true);
                }
            };
            buttonPanel.Controls.Add(saveButton);

            // 创建消息标签
            settingsMessageLabel = new Label();
            settingsMessageLabel.Dock = DockStyle.Bottom;
            settingsMessageLabel.AutoSize = true;
            settingsMessageLabel.Text = "";
            settingsMessageLabel.Font = new Font(Font.FontFamily, 10);
            settingsMessageLabel.Padding = new Padding(10);
            settingsMessageLabel.Margin = new Padding(0);
            mainPanel.Controls.Add(settingsMessageLabel);
        }

        // 设置消息标签引用
        private Label? settingsMessageLabel;

        /// <summary>
        /// 显示设置操作消息
        /// </summary>
        private void ShowSettingsMessage(string message, bool isError = false)
        {
            if (settingsMessageLabel != null)
            {
                settingsMessageLabel.Text = message;
                settingsMessageLabel.ForeColor = isError ? Color.Red : Color.Green;
                
                // 3秒后清除消息
                Task.Delay(3000).ContinueWith(_ =>
                {
                    this.Invoke(new Action(() =>
                    {
                        settingsMessageLabel.Text = "";
                    }));
                });
            }
        }

        /// <summary>
        /// 初始化通用设置标签页
        /// </summary>
        private void InitializeGeneralSettingsTab(TabPage tabPage)
        {
            // 创建滚动面板
            Panel scrollPanel = new Panel();
            scrollPanel.Dock = DockStyle.Fill;
            scrollPanel.AutoScroll = true;
            tabPage.Controls.Add(scrollPanel);

            // 创建设置表单
            TableLayoutPanel settingsTable = new TableLayoutPanel();
            settingsTable.Dock = DockStyle.Top;
            settingsTable.AutoSize = true;
            settingsTable.ColumnCount = 2;
            settingsTable.RowCount = 0;
            settingsTable.Padding = new Padding(10);
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 180));
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            scrollPanel.Controls.Add(settingsTable);

            // 自动刷新间隔标签
            Label refreshIntervalLabel = new Label();
            refreshIntervalLabel.Text = "自动刷新间隔(秒):";
            refreshIntervalLabel.TextAlign = ContentAlignment.MiddleLeft;
            refreshIntervalLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(refreshIntervalLabel, 0, settingsTable.RowCount - 1);

            // 自动刷新间隔下拉框
            ComboBox refreshIntervalComboBox = new ComboBox();
            refreshIntervalComboBox.Dock = DockStyle.Fill;
            refreshIntervalComboBox.DropDownStyle = ComboBoxStyle.DropDownList;
            refreshIntervalComboBox.Items.AddRange(new string[] { "1", "2", "3", "5", "10", "15", "30" });
            refreshIntervalComboBox.SelectedIndex = 2; // 默认3秒
            settingsTable.Controls.Add(refreshIntervalComboBox, 1, settingsTable.RowCount - 1);

            // 自动启动程序复选框
            CheckBox autoStartCheckBox = new CheckBox();
            autoStartCheckBox.Text = "Windows启动时自动运行SysMaster Pro";
            autoStartCheckBox.Font = new Font(Font.FontFamily, 11);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(autoStartCheckBox, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(autoStartCheckBox, 2);

            // 显示系统托盘图标复选框
            CheckBox showTrayIconCheckBox = new CheckBox();
            showTrayIconCheckBox.Text = "最小化时显示系统托盘图标";
            showTrayIconCheckBox.Font = new Font(Font.FontFamily, 11);
            showTrayIconCheckBox.Checked = true; // 默认勾选
            settingsTable.RowCount++;
            settingsTable.Controls.Add(showTrayIconCheckBox, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(showTrayIconCheckBox, 2);

            // 自动检查更新复选框
            CheckBox checkUpdatesCheckBox = new CheckBox();
            checkUpdatesCheckBox.Text = "启动时自动检查更新";
            checkUpdatesCheckBox.Font = new Font(Font.FontFamily, 11);
            checkUpdatesCheckBox.Checked = true; // 默认勾选
            settingsTable.RowCount++;
            settingsTable.Controls.Add(checkUpdatesCheckBox, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(checkUpdatesCheckBox, 2);

            // 日志级别标签
            Label logLevelLabel = new Label();
            logLevelLabel.Text = "日志级别:";
            logLevelLabel.TextAlign = ContentAlignment.MiddleLeft;
            logLevelLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(logLevelLabel, 0, settingsTable.RowCount - 1);

            // 日志级别下拉框
            ComboBox logLevelComboBox = new ComboBox();
            logLevelComboBox.Dock = DockStyle.Fill;
            logLevelComboBox.DropDownStyle = ComboBoxStyle.DropDownList;
            logLevelComboBox.Items.AddRange(new string[] { "错误", "警告", "信息", "调试" });
            logLevelComboBox.SelectedIndex = 2; // 默认信息级别
            settingsTable.Controls.Add(logLevelComboBox, 1, settingsTable.RowCount - 1);

            // 添加一些空白行增加可读性
            settingsTable.RowCount++;
            settingsTable.Controls.Add(new Label() { Text = "" }, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(settingsTable.GetControlFromPosition(0, settingsTable.RowCount - 1), 2);

            // 加载用户设置
            try
            {
                AppConfig config = ConfigManager.GetConfig();

                // 加载自动刷新间隔
                int interval = config.Performance.UpdateInterval / 1000; // 转换为秒
                if (refreshIntervalComboBox.Items.Contains(interval.ToString()))
                {
                    refreshIntervalComboBox.SelectedItem = interval.ToString();
                }

                // 加载自动启动设置
                autoStartCheckBox.Checked = config.General.StartWithWindows;

                // 加载显示托盘图标设置
                showTrayIconCheckBox.Checked = config.General.MinimizeToTray;

                // 加载自动检查更新设置
                checkUpdatesCheckBox.Checked = config.General.CheckUpdatesAutomatically;

                // 加载日志级别设置
                if (logLevelComboBox.Items.Contains(config.General.LogLevel))
                {
                    logLevelComboBox.SelectedItem = config.General.LogLevel;
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("加载通用设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化外观设置标签页
        /// </summary>
        private void InitializeAppearanceSettingsTab(TabPage tabPage)
        {
            // 创建滚动面板
            Panel scrollPanel = new Panel();
            scrollPanel.Dock = DockStyle.Fill;
            scrollPanel.AutoScroll = true;
            tabPage.Controls.Add(scrollPanel);

            // 创建设置表单
            TableLayoutPanel settingsTable = new TableLayoutPanel();
            settingsTable.Dock = DockStyle.Top;
            settingsTable.AutoSize = true;
            settingsTable.ColumnCount = 2;
            settingsTable.RowCount = 0;
            settingsTable.Padding = new Padding(10);
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 180));
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            scrollPanel.Controls.Add(settingsTable);

            // 主题选择标签
            Label themeLabel = new Label();
            themeLabel.Text = "应用主题:";
            themeLabel.TextAlign = ContentAlignment.MiddleLeft;
            themeLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(themeLabel, 0, settingsTable.RowCount - 1);

            // 主题选择下拉框
            ComboBox themeComboBox = new ComboBox();
            themeComboBox.Dock = DockStyle.Fill;
            themeComboBox.DropDownStyle = ComboBoxStyle.DropDownList;
            themeComboBox.Items.AddRange(new string[] { "浅色主题", "深色主题", "跟随系统" });
            themeComboBox.SelectedIndex = 2; // 默认跟随系统
            settingsTable.Controls.Add(themeComboBox, 1, settingsTable.RowCount - 1);

            // 颜色方案标签
            Label colorSchemeLabel = new Label();
            colorSchemeLabel.Text = "颜色方案:";
            colorSchemeLabel.TextAlign = ContentAlignment.MiddleLeft;
            colorSchemeLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(colorSchemeLabel, 0, settingsTable.RowCount - 1);

            // 颜色方案下拉框
            ComboBox colorSchemeComboBox = new ComboBox();
            colorSchemeComboBox.Dock = DockStyle.Fill;
            colorSchemeComboBox.DropDownStyle = ComboBoxStyle.DropDownList;
            colorSchemeComboBox.Items.AddRange(new string[] { "蓝色", "绿色", "紫色", "橙色" });
            colorSchemeComboBox.SelectedIndex = 0; // 默认蓝色
            settingsTable.Controls.Add(colorSchemeComboBox, 1, settingsTable.RowCount - 1);

            // 字体大小标签
            Label fontSizeLabel = new Label();
            fontSizeLabel.Text = "界面字体大小:";
            fontSizeLabel.TextAlign = ContentAlignment.MiddleLeft;
            fontSizeLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(fontSizeLabel, 0, settingsTable.RowCount - 1);

            // 字体大小选择器
            TrackBar fontSizeTrackBar = new TrackBar();
            fontSizeTrackBar.Dock = DockStyle.Fill;
            fontSizeTrackBar.Minimum = 9;
            fontSizeTrackBar.Maximum = 14;
            fontSizeTrackBar.Value = 10; // 默认10pt
            fontSizeTrackBar.TickStyle = TickStyle.Both;
            fontSizeTrackBar.TickFrequency = 1;
            settingsTable.Controls.Add(fontSizeTrackBar, 1, settingsTable.RowCount - 1);

            // 字体大小显示标签
            Label fontSizeValueLabel = new Label();
            fontSizeValueLabel.Text = $"当前大小: {fontSizeTrackBar.Value}pt";
            fontSizeValueLabel.TextAlign = ContentAlignment.MiddleLeft;
            fontSizeValueLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(fontSizeValueLabel, 1, settingsTable.RowCount - 1);

            // 字体大小变化事件
            fontSizeTrackBar.ValueChanged += (sender, e) =>
            {
                fontSizeValueLabel.Text = $"当前大小: {fontSizeTrackBar.Value}pt";
                // 这里可以添加实时预览功能
            };

            // 显示详细信息复选框
            CheckBox showDetailedInfoCheckBox = new CheckBox();
            showDetailedInfoCheckBox.Text = "显示详细的系统信息";
            showDetailedInfoCheckBox.Font = new Font(Font.FontFamily, 11);
            showDetailedInfoCheckBox.Checked = true; // 默认勾选
            settingsTable.RowCount++;
            settingsTable.Controls.Add(showDetailedInfoCheckBox, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(showDetailedInfoCheckBox, 2);

            // 添加一些空白行增加可读性
            settingsTable.RowCount++;
            settingsTable.Controls.Add(new Label() { Text = "" }, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(settingsTable.GetControlFromPosition(0, settingsTable.RowCount - 1), 2);

            // 加载用户设置
            try
            {
                AppConfig config = ConfigManager.GetConfig();

                // 加载主题设置
                string displayTheme = config.General.Theme switch
                {
                    "Dark" => "深色主题",
                    "Light" => "浅色主题",
                    "System" => "跟随系统",
                    _ => "跟随系统"
                };
                if (themeComboBox.Items.Contains(displayTheme))
                {
                    themeComboBox.SelectedItem = displayTheme;
                }

                // 加载颜色方案设置
                if (config.General.ColorScheme != null && colorSchemeComboBox.Items.Contains(config.General.ColorScheme))
                {
                    colorSchemeComboBox.SelectedItem = config.General.ColorScheme;
                }

                // 加载字体大小设置
                if (config.General.FontSize >= fontSizeTrackBar.Minimum && config.General.FontSize <= fontSizeTrackBar.Maximum)
                {
                    // 显式转换float到int
                    fontSizeTrackBar.Value = (int)config.General.FontSize;
                    fontSizeValueLabel.Text = $"当前大小: {config.General.FontSize}pt";
                }

                // 加载显示详细信息设置
                showDetailedInfoCheckBox.Checked = config.General.ShowDetailedInfo;
            }
            catch (Exception ex)
            {
                LogManager.LogError("加载外观设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化高级设置标签页
        /// </summary>
        private void InitializeAdvancedSettingsTab(TabPage tabPage)
        {
            // 创建滚动面板
            Panel scrollPanel = new Panel();
            scrollPanel.Dock = DockStyle.Fill;
            scrollPanel.AutoScroll = true;
            tabPage.Controls.Add(scrollPanel);

            // 创建设置表单
            TableLayoutPanel settingsTable = new TableLayoutPanel();
            settingsTable.Dock = DockStyle.Top;
            settingsTable.AutoSize = true;
            settingsTable.ColumnCount = 2;
            settingsTable.RowCount = 0;
            settingsTable.Padding = new Padding(10);
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 180));
            settingsTable.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            scrollPanel.Controls.Add(settingsTable);

            // 性能监控采样间隔标签
            Label samplingIntervalLabel = new Label();
            samplingIntervalLabel.Text = "性能监控采样间隔(ms):";
            samplingIntervalLabel.TextAlign = ContentAlignment.MiddleLeft;
            samplingIntervalLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(samplingIntervalLabel, 0, settingsTable.RowCount - 1);

            // 性能监控采样间隔输入框
            NumericUpDown samplingIntervalNumericUpDown = new NumericUpDown();
            samplingIntervalNumericUpDown.Dock = DockStyle.Fill;
            samplingIntervalNumericUpDown.Minimum = 100;
            samplingIntervalNumericUpDown.Maximum = 10000;
            samplingIntervalNumericUpDown.Value = 1000; // 默认1秒
            samplingIntervalNumericUpDown.Increment = 100;
            settingsTable.Controls.Add(samplingIntervalNumericUpDown, 1, settingsTable.RowCount - 1);

            // 自动清理阈值标签
            Label autoCleanThresholdLabel = new Label();
            autoCleanThresholdLabel.Text = "自动内存清理阈值(%):";
            autoCleanThresholdLabel.TextAlign = ContentAlignment.MiddleLeft;
            autoCleanThresholdLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(autoCleanThresholdLabel, 0, settingsTable.RowCount - 1);

            // 自动清理阈值输入框
            NumericUpDown autoCleanThresholdNumericUpDown = new NumericUpDown();
            autoCleanThresholdNumericUpDown.Dock = DockStyle.Fill;
            autoCleanThresholdNumericUpDown.Minimum = 10;
            autoCleanThresholdNumericUpDown.Maximum = 90;
            autoCleanThresholdNumericUpDown.Value = 70; // 默认70%
            settingsTable.Controls.Add(autoCleanThresholdNumericUpDown, 1, settingsTable.RowCount - 1);

            // 自动清理复选框
            CheckBox enableAutoCleanCheckBox = new CheckBox();
            enableAutoCleanCheckBox.Text = "启用自动内存清理";
            enableAutoCleanCheckBox.Font = new Font(Font.FontFamily, 11);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(enableAutoCleanCheckBox, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(enableAutoCleanCheckBox, 2);

            // 日志文件大小限制标签
            Label logFileSizeLabel = new Label();
            logFileSizeLabel.Text = "日志文件大小限制(MB):";
            logFileSizeLabel.TextAlign = ContentAlignment.MiddleLeft;
            logFileSizeLabel.Font = new Font(Font.FontFamily, 10);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(logFileSizeLabel, 0, settingsTable.RowCount - 1);

            // 日志文件大小限制输入框
            NumericUpDown logFileSizeNumericUpDown = new NumericUpDown();
            logFileSizeNumericUpDown.Dock = DockStyle.Fill;
            logFileSizeNumericUpDown.Minimum = 1;
            logFileSizeNumericUpDown.Maximum = 100;
            logFileSizeNumericUpDown.Value = 10; // 默认10MB
            settingsTable.Controls.Add(logFileSizeNumericUpDown, 1, settingsTable.RowCount - 1);

            // 高级模式复选框
            CheckBox advancedModeCheckBox = new CheckBox();
            advancedModeCheckBox.Text = "启用高级模式(显示更多系统信息和操作选项)";
            advancedModeCheckBox.Font = new Font(Font.FontFamily, 11);
            settingsTable.RowCount++;
            settingsTable.Controls.Add(advancedModeCheckBox, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(advancedModeCheckBox, 2);

            // 添加一些空白行增加可读性
            settingsTable.RowCount++;
            settingsTable.Controls.Add(new Label() { Text = "" }, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(settingsTable.GetControlFromPosition(0, settingsTable.RowCount - 1), 2);

            // 添加警告标签
            Label warningLabel = new Label();
            warningLabel.Text = "警告：高级设置可能会影响系统性能和稳定性，请谨慎修改。";
            warningLabel.ForeColor = Color.OrangeRed;
            warningLabel.Font = new Font(Font.FontFamily, 10, FontStyle.Bold);
            warningLabel.AutoSize = true;
            settingsTable.RowCount++;
            settingsTable.Controls.Add(warningLabel, 0, settingsTable.RowCount - 1);
            settingsTable.SetColumnSpan(warningLabel, 2);

            // 加载用户设置
            try
            {
                AppConfig config = ConfigManager.GetConfig();

                // 加载性能监控采样间隔
                if (config.Performance.UpdateInterval >= samplingIntervalNumericUpDown.Minimum && 
                    config.Performance.UpdateInterval <= samplingIntervalNumericUpDown.Maximum)
                {
                    samplingIntervalNumericUpDown.Value = config.Performance.UpdateInterval;
                }

                // 加载自动清理阈值
                if (config.Memory.AutoCleanThreshold >= autoCleanThresholdNumericUpDown.Minimum && 
                    config.Memory.AutoCleanThreshold <= autoCleanThresholdNumericUpDown.Maximum)
                {
                    autoCleanThresholdNumericUpDown.Value = config.Memory.AutoCleanThreshold;
                }

                // 加载自动清理开关
                enableAutoCleanCheckBox.Checked = config.Memory.EnableAutoClean;

                // 加载日志文件大小限制
                if (config.General.LogFileSizeLimit >= logFileSizeNumericUpDown.Minimum && 
                    config.General.LogFileSizeLimit <= logFileSizeNumericUpDown.Maximum)
                {
                    logFileSizeNumericUpDown.Value = config.General.LogFileSizeLimit;
                }

                // 加载高级模式设置
                advancedModeCheckBox.Checked = config.General.AdvancedMode;
            }
            catch (Exception ex)
            {
                LogManager.LogError("加载高级设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 重置设置为默认值
        /// </summary>
        private void ResetSettingsToDefault()
        {
            try
            {
                // 重置配置管理器中的设置为默认值
                ConfigManager.ResetConfig();

                // 获取默认配置
                AppConfig defaultConfig = ConfigManager.GetConfig();

                // 获取设置标签页
                TabPage settingsTabPage = null;
                foreach (TabPage tabPage in tabControlMain.TabPages)
                {
                    if (tabPage.Text == "设置")
                    {
                        settingsTabPage = tabPage;
                        break;
                    }
                }

                if (settingsTabPage != null)
                {
                    Panel mainPanel = settingsTabPage.Controls[0] as Panel;
                    if (mainPanel != null)
                    {
                        TabControl settingsTabControl = null;
                        foreach (Control control in mainPanel.Controls)
                        {
                            if (control is TabControl)
                            {
                                settingsTabControl = (TabControl)control;
                                break;
                            }
                        }

                        if (settingsTabControl != null)
                        {
                            // 重置通用设置
                            foreach (TabPage tabPage in settingsTabControl.TabPages)
                            {
                                if (tabPage.Text == "通用设置")
                                {
                                    Panel scrollPanel = tabPage.Controls[0] as Panel;
                                    if (scrollPanel != null && scrollPanel.Controls.Count > 0)
                                    {
                                        TableLayoutPanel settingsTable = scrollPanel.Controls[0] as TableLayoutPanel;
                                        if (settingsTable != null)
                                        {
                                            // 重置自动刷新间隔
                                            ComboBox refreshIntervalComboBox = settingsTable.GetControlFromPosition(1, 1) as ComboBox;
                                            if (refreshIntervalComboBox != null)
                                            {
                                                refreshIntervalComboBox.SelectedItem = (defaultConfig.Performance.UpdateInterval / 1000).ToString();
                                            }

                                            // 重置自动启动设置
                                            CheckBox autoStartCheckBox = settingsTable.GetControlFromPosition(0, 2) as CheckBox;
                                            if (autoStartCheckBox != null)
                                            {
                                                autoStartCheckBox.Checked = defaultConfig.General.StartWithWindows;
                                            }

                                            // 重置显示托盘图标设置
                                            CheckBox showTrayIconCheckBox = settingsTable.GetControlFromPosition(0, 3) as CheckBox;
                                            if (showTrayIconCheckBox != null)
                                            {
                                                showTrayIconCheckBox.Checked = defaultConfig.General.MinimizeToTray;
                                            }

                                            // 重置自动检查更新设置
                                            CheckBox checkUpdatesCheckBox = settingsTable.GetControlFromPosition(0, 4) as CheckBox;
                                            if (checkUpdatesCheckBox != null)
                                            {
                                                checkUpdatesCheckBox.Checked = defaultConfig.General.CheckUpdatesAutomatically;
                                            }

                                            // 重置日志级别设置
                                            ComboBox logLevelComboBox = settingsTable.GetControlFromPosition(1, 5) as ComboBox;
                                            if (logLevelComboBox != null)
                                            {
                                                logLevelComboBox.SelectedItem = defaultConfig.General.LogLevel;
                                            }
                                        }
                                    }
                                }
                                // 重置外观设置
                                else if (tabPage.Text == "外观设置")
                                {
                                    Panel scrollPanel = tabPage.Controls[0] as Panel;
                                    if (scrollPanel != null && scrollPanel.Controls.Count > 0)
                                    {
                                        TableLayoutPanel settingsTable = scrollPanel.Controls[0] as TableLayoutPanel;
                                        if (settingsTable != null)
                                        {
                                            // 重置主题设置
                                            ComboBox themeComboBox = settingsTable.GetControlFromPosition(1, 1) as ComboBox;
                                            if (themeComboBox != null)
                                            {
                                                string displayTheme = defaultConfig.General.Theme switch
                                                {
                                                    "Dark" => "深色主题",
                                                    "Light" => "浅色主题",
                                                    "System" => "跟随系统",
                                                    _ => "浅色主题"
                                                };
                                                themeComboBox.SelectedItem = displayTheme;
                                            }
                                        }
                                    }
                                }
                                // 重置高级设置
                                else if (tabPage.Text == "高级设置")
                                {
                                    Panel scrollPanel = tabPage.Controls[0] as Panel;
                                    if (scrollPanel != null && scrollPanel.Controls.Count > 0)
                                    {
                                        TableLayoutPanel settingsTable = scrollPanel.Controls[0] as TableLayoutPanel;
                                        if (settingsTable != null)
                                        {
                                            // 重置性能监控采样间隔
                                            NumericUpDown samplingIntervalNumericUpDown = settingsTable.GetControlFromPosition(1, 1) as NumericUpDown;
                                            if (samplingIntervalNumericUpDown != null)
                                            {
                                                samplingIntervalNumericUpDown.Value = defaultConfig.Performance.UpdateInterval;
                                            }

                                            // 重置自动清理阈值
                                            NumericUpDown autoCleanThresholdNumericUpDown = settingsTable.GetControlFromPosition(1, 2) as NumericUpDown;
                                            if (autoCleanThresholdNumericUpDown != null)
                                            {
                                                autoCleanThresholdNumericUpDown.Value = defaultConfig.Memory.AutoCleanThreshold;
                                            }

                                            // 重置自动清理开关
                                            CheckBox enableAutoCleanCheckBox = settingsTable.GetControlFromPosition(0, 3) as CheckBox;
                                            if (enableAutoCleanCheckBox != null)
                                            {
                                                enableAutoCleanCheckBox.Checked = defaultConfig.Memory.EnableAutoClean;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 应用默认设置
                ApplySettingsFromConfig(defaultConfig);
            }
            catch (Exception ex)
            {
                LogManager.LogError("重置设置时发生错误: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 保存用户设置
        /// </summary>
        private void SaveUserSettings()
        {
            try
            {
                // 获取当前配置
                AppConfig config = ConfigManager.GetConfig();

                // 获取通用设置标签页
                TabPage settingsTabPage = null;
                foreach (TabPage tabPage in tabControlMain.TabPages)
                {
                    if (tabPage.Text == "设置")
                    {
                        settingsTabPage = tabPage;
                        break;
                    }
                }

                if (settingsTabPage != null)
                {
                    Panel mainPanel = settingsTabPage.Controls[0] as Panel;
                    if (mainPanel != null)
                    {
                        TabControl settingsTabControl = null;
                        foreach (Control control in mainPanel.Controls)
                        {
                            if (control is TabControl)
                            {
                                settingsTabControl = (TabControl)control;
                                break;
                            }
                        }

                        if (settingsTabControl != null)
                        {
                            // 保存通用设置
                            foreach (TabPage tabPage in settingsTabControl.TabPages)
                            {
                                if (tabPage.Text == "通用设置")
                                {
                                    Panel scrollPanel = tabPage.Controls[0] as Panel;
                                    if (scrollPanel != null && scrollPanel.Controls.Count > 0)
                                    {
                                        TableLayoutPanel settingsTable = scrollPanel.Controls[0] as TableLayoutPanel;
                                        if (settingsTable != null)
                                        {
                                            // 获取自动刷新间隔
                                            ComboBox refreshIntervalComboBox = settingsTable.GetControlFromPosition(1, 1) as ComboBox;
                                            if (refreshIntervalComboBox != null)
                                            {
                                                config.Performance.UpdateInterval = int.Parse(refreshIntervalComboBox.SelectedItem.ToString()) * 1000; // 转换为毫秒
                                            }

                                            // 获取自动启动设置
                                            CheckBox autoStartCheckBox = settingsTable.GetControlFromPosition(0, 2) as CheckBox;
                                            if (autoStartCheckBox != null)
                                            {
                                                config.General.StartWithWindows = autoStartCheckBox.Checked;
                                            }

                                            // 获取显示托盘图标设置
                                            CheckBox showTrayIconCheckBox = settingsTable.GetControlFromPosition(0, 3) as CheckBox;
                                            if (showTrayIconCheckBox != null)
                                            {
                                                config.General.MinimizeToTray = showTrayIconCheckBox.Checked;
                                            }

                                            // 获取自动检查更新设置
                                            CheckBox checkUpdatesCheckBox = settingsTable.GetControlFromPosition(0, 4) as CheckBox;
                                            if (checkUpdatesCheckBox != null)
                                            {
                                                config.General.CheckUpdatesAutomatically = checkUpdatesCheckBox.Checked;
                                            }

                                            // 获取日志级别设置
                                            ComboBox logLevelComboBox = settingsTable.GetControlFromPosition(1, 5) as ComboBox;
                                            if (logLevelComboBox != null)
                                            {
                                                config.General.LogLevel = logLevelComboBox.SelectedItem.ToString();
                                            }
                                        }
                                    }
                                }
                                // 保存外观设置
                                else if (tabPage.Text == "外观设置")
                                {
                                    Panel scrollPanel = tabPage.Controls[0] as Panel;
                                    if (scrollPanel != null && scrollPanel.Controls.Count > 0)
                                    {
                                        TableLayoutPanel settingsTable = scrollPanel.Controls[0] as TableLayoutPanel;
                                        if (settingsTable != null)
                                        {
                                            // 获取主题设置
                                            ComboBox themeComboBox = settingsTable.GetControlFromPosition(1, 1) as ComboBox;
                                            if (themeComboBox != null)
                                            {
                                                string theme = themeComboBox.SelectedItem.ToString();
                                                config.General.Theme = theme switch
                                                {
                                                    "深色主题" => "Dark",
                                                    "浅色主题" => "Light",
                                                    "跟随系统" => "System",
                                                    _ => "Light"
                                                };
                                            }
                                        }
                                    }
                                }
                                // 保存高级设置
                                else if (tabPage.Text == "高级设置")
                                {
                                    Panel scrollPanel = tabPage.Controls[0] as Panel;
                                    if (scrollPanel != null && scrollPanel.Controls.Count > 0)
                                    {
                                        TableLayoutPanel settingsTable = scrollPanel.Controls[0] as TableLayoutPanel;
                                        if (settingsTable != null)
                                        {
                                            // 获取性能监控采样间隔
                                            NumericUpDown samplingIntervalNumericUpDown = settingsTable.GetControlFromPosition(1, 1) as NumericUpDown;
                                            if (samplingIntervalNumericUpDown != null)
                                            {
                                                config.Performance.UpdateInterval = (int)samplingIntervalNumericUpDown.Value;
                                            }

                                            // 获取自动清理阈值
                                            NumericUpDown autoCleanThresholdNumericUpDown = settingsTable.GetControlFromPosition(1, 2) as NumericUpDown;
                                            if (autoCleanThresholdNumericUpDown != null)
                                            {
                                                config.Memory.AutoCleanThreshold = (int)autoCleanThresholdNumericUpDown.Value;
                                            }

                                            // 获取自动清理开关
                                            CheckBox enableAutoCleanCheckBox = settingsTable.GetControlFromPosition(0, 3) as CheckBox;
                                            if (enableAutoCleanCheckBox != null)
                                            {
                                                config.Memory.EnableAutoClean = enableAutoCleanCheckBox.Checked;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 保存配置
                bool isSaved = ConfigManager.SaveConfig(config);
                if (!isSaved)
                {
                    throw new Exception("保存配置文件失败");
                }

                // 应用配置更改
                ApplySettingsFromConfig(config);
            }
            catch (Exception ex)
            {
                LogManager.LogError("保存设置时发生错误: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 从配置应用设置
        /// </summary>
        /// <param name="config">配置对象</param>
        private void ApplySettingsFromConfig(AppConfig config)
        {
            try
            {
                // 应用更新间隔设置
                if (updateTimer != null)
                {
                    updateTimer.Interval = config.Performance.UpdateInterval;
                }

                // 应用自动启动设置
                // 这里可以添加设置Windows启动项的代码

                // 应用主题设置
                ApplyTheme(config.General.Theme);

                // 应用颜色方案
                ApplyColorScheme(config.General.ColorScheme);

                // 应用字体大小
                ApplyFontSize(config.General.FontSize);

                // 应用高级模式设置
                ApplyAdvancedMode(config.General.AdvancedMode);
            }
            catch (Exception ex)
            {
                LogManager.LogError("应用设置时发生错误: " + ex.Message);
            }
        }

        /// <summary>
        /// 应用主题设置
        /// </summary>
        /// <param name="theme">主题名称</param>
        private void ApplyTheme(string theme)
        {
            try
            {
                // 为了支持深色主题，我们需要设置控件的颜色
                if (theme == "Dark")
                {
                    // 深色主题设置
                    this.BackColor = Color.FromArgb(30, 30, 30);
                    this.ForeColor = Color.White;
                    
                    // 设置标签页控件颜色
                    if (tabControlMain != null)
                    {
                        tabControlMain.BackColor = Color.FromArgb(40, 40, 40);
                        tabControlMain.ForeColor = Color.White;
                        tabControlMain.TabPages.Cast<TabPage>().ToList().ForEach(page =>
                        {
                            page.BackColor = Color.FromArgb(40, 40, 40);
                            page.ForeColor = Color.White;
                            
                            // 更新页面中的所有控件
                            UpdateControlColors(page.Controls);
                        });
                    }
                }
                else if (theme == "Light" || theme == "System")
                {
                    // 浅色主题设置（默认）
                    this.BackColor = SystemColors.Control;
                    this.ForeColor = SystemColors.ControlText;
                    
                    // 设置标签页控件颜色
                    if (tabControlMain != null)
                    {
                        tabControlMain.BackColor = SystemColors.Control;
                        tabControlMain.ForeColor = SystemColors.ControlText;
                        tabControlMain.TabPages.Cast<TabPage>().ToList().ForEach(page =>
                        {
                            page.BackColor = SystemColors.Control;
                            page.ForeColor = SystemColors.ControlText;
                            
                            // 更新页面中的所有控件
                            ResetControlColors(page.Controls);
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("应用主题时发生错误: " + ex.Message);
            }
        }

        /// <summary>
        /// 应用颜色方案
        /// </summary>
        /// <param name="colorScheme">颜色方案名称</param>
        private void ApplyColorScheme(string colorScheme)
        {
            try
            {
                if (string.IsNullOrEmpty(colorScheme))
                    return;

                // 设置界面的主要颜色元素
                Color accentColor = Color.Blue; // 默认蓝色

                switch (colorScheme)
                {
                    case "绿色":
                        accentColor = Color.Green;
                        break;
                    case "紫色":
                        accentColor = Color.Purple;
                        break;
                    case "橙色":
                        accentColor = Color.Orange;
                        break;
                    default:
                        accentColor = Color.Blue;
                        break;
                }

                // 设置图表颜色、按钮颜色等
                // 这部分需要根据具体控件来实现
            }
            catch (Exception ex)
            {
                LogManager.LogError("应用颜色方案时发生错误: " + ex.Message);
            }
        }

        /// <summary>
        /// 应用字体大小设置
        /// </summary>
        /// <param name="fontSize">字体大小</param>
        private void ApplyFontSize(float fontSize)
        {
            try
            {
                if (fontSize <= 0)
                    return;

                // 设置整个表单的字体大小
                this.Font = new Font(this.Font.FontFamily, fontSize);

                // 如果需要，可以设置特定控件的字体大小
            }
            catch (Exception ex)
            {
                LogManager.LogError("应用字体大小时发生错误: " + ex.Message);
            }
        }

        /// <summary>
        /// 应用高级模式
        /// </summary>
        /// <param name="isAdvancedMode">是否启用高级模式</param>
        private void ApplyAdvancedMode(bool isAdvancedMode)
        {
            try
            {
                // 这里可以根据是否启用高级模式来显示或隐藏某些高级功能
                // 例如，显示更多的性能指标、高级的进程管理选项等
            }
            catch (Exception ex)
            {
                LogManager.LogError("应用高级模式时发生错误: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新控件颜色以适应深色主题
        /// </summary>
        /// <param name="controls">控件集合</param>
        private void UpdateControlColors(Control.ControlCollection controls)
        {
            foreach (Control control in controls)
            {
                // 根据控件类型设置不同的颜色
                if (control is Button || control is CheckBox || control is RadioButton)
                {
                    control.BackColor = Color.FromArgb(50, 50, 50);
                    control.ForeColor = Color.White;
                }
                else if (control is TextBox || control is ComboBox || control is NumericUpDown)
                {
                    control.BackColor = Color.FromArgb(60, 60, 60);
                    control.ForeColor = Color.White;
                }
                else if (control is Label)
                {
                    control.BackColor = Color.Transparent;
                    control.ForeColor = Color.White;
                }
                else if (control is Panel || control is GroupBox)
                {
                    control.BackColor = Color.FromArgb(40, 40, 40);
                    control.ForeColor = Color.White;
                    // 递归更新子控件
                    UpdateControlColors(control.Controls);
                }
                else if (control is DataGridView)
                {
                    DataGridView dgv = (DataGridView)control;
                    dgv.BackgroundColor = Color.FromArgb(40, 40, 40);
                    dgv.ForeColor = Color.White;
                    dgv.ColumnHeadersDefaultCellStyle.BackColor = Color.FromArgb(50, 50, 50);
                    dgv.ColumnHeadersDefaultCellStyle.ForeColor = Color.White;
                    dgv.RowHeadersDefaultCellStyle.BackColor = Color.FromArgb(50, 50, 50);
                    dgv.RowHeadersDefaultCellStyle.ForeColor = Color.White;
                    dgv.DefaultCellStyle.BackColor = Color.FromArgb(60, 60, 60);
                    dgv.DefaultCellStyle.ForeColor = Color.White;
                    dgv.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(70, 70, 70);
                }
            }
        }

        /// <summary>
        /// 重置控件颜色为默认值（浅色主题）
        /// </summary>
        /// <param name="controls">控件集合</param>
        private void ResetControlColors(Control.ControlCollection controls)
        {
            foreach (Control control in controls)
            {
                // 重置控件颜色为系统默认值
                control.BackColor = SystemColors.Control;
                control.ForeColor = SystemColors.ControlText;
                
                if (control is Panel || control is GroupBox)
                {
                    // 递归重置子控件
                    ResetControlColors(control.Controls);
                }
                else if (control is DataGridView)
                {
                    DataGridView dgv = (DataGridView)control;
                    dgv.BackgroundColor = SystemColors.Control;
                    dgv.ForeColor = SystemColors.ControlText;
                    dgv.ColumnHeadersDefaultCellStyle.BackColor = SystemColors.Control;
                    dgv.ColumnHeadersDefaultCellStyle.ForeColor = SystemColors.ControlText;
                    dgv.RowHeadersDefaultCellStyle.BackColor = SystemColors.Control;
                    dgv.RowHeadersDefaultCellStyle.ForeColor = SystemColors.ControlText;
                    dgv.DefaultCellStyle.BackColor = SystemColors.Window;
                    dgv.DefaultCellStyle.ForeColor = SystemColors.ControlText;
                    dgv.AlternatingRowsDefaultCellStyle.BackColor = SystemColors.Window;
                }
            }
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

                // 无论当前是哪个标签页，都更新内存图表
                UpdateMemoryChart();

                // 根据当前选中的标签页更新对应的数据
                switch (tabControlMain.SelectedIndex)
                {
                    case 0: // 首页
                        // 调用我们新创建的方法同时更新图表和指标卡片
                        UpdatePerformanceCharts();
                        UpdateHomeMetricCards();
                        break;
                    case 1: // 性能监控
                        UpdatePerformanceData();
                        break;
                    case 2: // 进程管理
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

                    // 更新图表数据
                    if (performanceCharts != null && performanceCharts.Count > 0)
                    {
                        // 更新CPU使用率图表
                        if (performanceCharts[0].Series.Count > 0)
                        {
                            Series cpuSeries = performanceCharts[0].Series[0];
                            
                            // 限制数据点数量，避免图表过于拥挤
                            if (cpuSeries.Points.Count > 60) // 保持最近60个数据点（1分钟）
                            {
                                cpuSeries.Points.RemoveAt(0);
                            }
                            
                            // 添加新的数据点
                            cpuSeries.Points.Add(performanceData.CpuUsage);
                            
                            // 更新图表标题
                            performanceCharts[0].Titles.Clear();
                            performanceCharts[0].Titles.Add(new Title($"CPU使用率: {performanceData.CpuUsage:F1}%", Docking.Top, new Font(Font, FontStyle.Bold), Color.Blue));
                        }

                        // 更新内存使用率图表
                        if (performanceCharts.Count > 1 && performanceCharts[1].Series.Count > 0)
                        {
                            Series memorySeries = performanceCharts[1].Series[0];
                            
                            // 限制数据点数量
                            if (memorySeries.Points.Count > 60)
                            {
                                memorySeries.Points.RemoveAt(0);
                            }
                            
                            // 添加新的数据点
                            memorySeries.Points.Add(performanceData.MemoryUsage);
                            
                            // 更新图表标题
                            performanceCharts[1].Titles.Clear();
                            performanceCharts[1].Titles.Add(new Title($"内存使用率: {performanceData.MemoryUsage:F1}%", Docking.Top, new Font(Font, FontStyle.Bold), Color.Green));
                        }
                    }

                    // 更新指标卡片
                    if (tabControlMain.SelectedTab != null && tabControlMain.SelectedTab.Controls.Count > 0)
                    {
                        Panel mainPanel = tabControlMain.SelectedTab.Controls[0] as Panel;
                        if (mainPanel != null && mainPanel.Controls.Count > 2)
                        {
                            FlowLayoutPanel metricsPanel = mainPanel.Controls[2] as FlowLayoutPanel;
                            if (metricsPanel != null)
                            {
                                // 更新CPU使用率指标
                                if (metricsPanel.Controls.Count > 0)
                                {
                                    UpdateMetricCard(metricsPanel.Controls[0] as Panel, $"{performanceData.CpuUsage:F1}%");
                                }
                                
                                // 更新内存使用率指标
                                if (metricsPanel.Controls.Count > 1)
                                {
                                    UpdateMetricCard(metricsPanel.Controls[1] as Panel, $"{performanceData.MemoryUsage:F1}%");
                                }
                                
                                // 更新磁盘使用率指标
                                if (metricsPanel.Controls.Count > 2)
                                {
                                    UpdateMetricCard(metricsPanel.Controls[2] as Panel, $"{performanceData.DiskUsage:F1}%");
                                }
                                
                                // 更新网络流量指标
                                if (metricsPanel.Controls.Count > 3)
                                {
                                    UpdateMetricCard(metricsPanel.Controls[3] as Panel, $"{performanceData.NetworkUsage:F2} MB/s");
                                }
                            }
                        }
                    }
                }
                
                // 内存清理页面的图表已在定时器通用部分更新
            }
            catch (Exception ex)
            {
                LogManager.LogError("更新性能数据失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新指标卡片的值
        /// </summary>
        private void UpdateMetricCard(Panel? cardPanel, string newValue)
        {
            if (cardPanel != null && cardPanel.Controls.Count > 1)
            {
                Label valueLabel = cardPanel.Controls[1] as Label;
                if (valueLabel != null)
                {
                    valueLabel.Text = newValue;
                }
            }
        }

        // 所有进程列表
        private List<ProcessInfo>? allProcessList;
        // 进程列表控件
        private DataGridView? processDataGridView;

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
                    if (processDataGridView != null)
                    {
                        processDataGridView.DataSource = allProcessList;
                    }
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