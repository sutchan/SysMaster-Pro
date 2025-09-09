using System;
using System.Drawing;
using System.Windows.Forms;
using System.ComponentModel;
using System.Threading.Tasks;
using SysMasterPro.Modules;
using SysMasterPro.Utils;

namespace SysMasterPro
{
    public partial class MainForm : Form
    {
        private NotifyIcon trayIcon;
        private bool closeToTray = true;
        private PerformanceMonitor performanceMonitor;
        private ProcessManager processManager;
        private ProxyManager proxyManager;
        private MemoryCleaner memoryCleaner;

        // UI控件
        private TabControl mainTabControl;
        private StatusStrip statusStrip;
        private ToolStripStatusLabel statusLabel;
        private ToolStripStatusLabel cpuLabel;
        private ToolStripStatusLabel memoryLabel;

        public MainForm()
        {
            InitializeComponent();
            InitializeTrayIcon();
            InitializeModules();
            LoadSettings();
        }

        private void InitializeComponent()
        {
            this.Text = "SysMaster Pro";
            this.Size = new Size(900, 600);
            this.MinimumSize = new Size(800, 500);
            this.StartPosition = FormStartPosition.CenterScreen;
            // 实际项目中使用资源文件中的图标
            // this.Icon = Properties.Resources.AppIcon;

            // 创建主选项卡控件
            mainTabControl = new TabControl
            {
                Dock = DockStyle.Fill,
                Font = new Font("Microsoft YaHei UI", 9F)
            };

            // 添加选项卡页
            TabPage processTab = new TabPage("进程管理");
            TabPage performanceTab = new TabPage("性能监控");
            TabPage proxyTab = new TabPage("代理设置");
            TabPage memoryTab = new TabPage("内存优化");

            mainTabControl.TabPages.Add(processTab);
            mainTabControl.TabPages.Add(performanceTab);
            mainTabControl.TabPages.Add(proxyTab);
            mainTabControl.TabPages.Add(memoryTab);

            // 创建状态栏
            statusStrip = new StatusStrip();
            statusLabel = new ToolStripStatusLabel("就绪");
            cpuLabel = new ToolStripStatusLabel("CPU: 0%");
            memoryLabel = new ToolStripStatusLabel("内存: 0%");
            
            statusStrip.Items.Add(statusLabel);
            statusStrip.Items.Add(new ToolStripStatusLabel("") { Spring = true });
            statusStrip.Items.Add(cpuLabel);
            statusStrip.Items.Add(memoryLabel);

            // 创建菜单栏
            MenuStrip menuStrip = new MenuStrip();
            ToolStripMenuItem fileMenu = new ToolStripMenuItem("文件");
            ToolStripMenuItem settingsMenu = new ToolStripMenuItem("设置");
            ToolStripMenuItem helpMenu = new ToolStripMenuItem("帮助");

            fileMenu.DropDownItems.Add(new ToolStripMenuItem("退出", null, Exit_Click));
            settingsMenu.DropDownItems.Add(new ToolStripMenuItem("首选项", null, Settings_Click));
            helpMenu.DropDownItems.Add(new ToolStripMenuItem("关于", null, About_Click));
            helpMenu.DropDownItems.Add(new ToolStripMenuItem("检查更新", null, CheckUpdate_Click));

            menuStrip.Items.Add(fileMenu);
            menuStrip.Items.Add(settingsMenu);
            menuStrip.Items.Add(helpMenu);

            // 添加控件到窗体
            this.Controls.Add(mainTabControl);
            this.Controls.Add(statusStrip);
            this.Controls.Add(menuStrip);
            this.MainMenuStrip = menuStrip;

            // 初始化各选项卡内容
            InitializeProcessTab(processTab);
            InitializePerformanceTab(performanceTab);
            InitializeProxyTab(proxyTab);
            InitializeMemoryTab(memoryTab);

            // 设置事件处理程序
            this.FormClosing += MainForm_FormClosing;
            this.Load += MainForm_Load;
        }

        private void InitializeModules()
        {
            processManager = new ProcessManager();
            performanceMonitor = new PerformanceMonitor();
            proxyManager = new ProxyManager();
            memoryCleaner = new MemoryCleaner();

            // 订阅性能监控事件
            performanceMonitor.PerformanceUpdated += PerformanceMonitor_PerformanceUpdated;
        }

        private void InitializeTrayIcon()
        {
            trayIcon = new NotifyIcon
            {
                // 实际项目中使用资源文件中的图标
                // Icon = Properties.Resources.AppIcon,
                Text = "SysMaster Pro",
                Visible = true
            };

            ContextMenuStrip trayMenu = new ContextMenuStrip();
            trayMenu.Items.Add("显示主窗口", null, (s, e) => { this.Show(); this.WindowState = FormWindowState.Normal; });
            trayMenu.Items.Add("退出", null, Exit_Click);
            trayIcon.ContextMenuStrip = trayMenu;

            trayIcon.DoubleClick += (s, e) => { this.Show(); this.WindowState = FormWindowState.Normal; };
        }

        private void LoadSettings()
        {
            // 从配置文件加载设置
            try
            {
                var config = ConfigManager.GetConfig();
                closeToTray = config.General.MinimizeToTray;
                // 加载其他设置...
            }
            catch (Exception ex)
            {
                MessageBox.Show($"加载配置文件时出错: {ex.Message}", "配置错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }

        #region 事件处理程序

        private void MainForm_Load(object sender, EventArgs e)
        {
            // 启动性能监控
            performanceMonitor.StartMonitoring(1000);
            UpdateStatusBar();
        }

        private void MainForm_FormClosing(object sender, FormClosingEventArgs e)
        {
            if (e.CloseReason == CloseReason.UserClosing && closeToTray)
            {
                e.Cancel = true;
                this.WindowState = FormWindowState.Minimized;
                this.Hide();
                trayIcon.ShowBalloonTip(2000, "SysMaster Pro", "程序已最小化到系统托盘", ToolTipIcon.Info);
            }
            else
            {
                // 停止监控并保存设置
                performanceMonitor.StopMonitoring();
                SaveSettings();
                trayIcon.Dispose();
            }
        }

        private void PerformanceMonitor_PerformanceUpdated(object sender, SystemPerformance e)
        {
            // 使用 Invoke 确保在 UI 线程上更新
            if (this.InvokeRequired)
            {
                this.Invoke(new Action(() => UpdatePerformanceUI(e)));
            }
            else
            {
                UpdatePerformanceUI(e);
            }
        }

        private void UpdatePerformanceUI(SystemPerformance performance)
        {
            // 更新状态栏
            cpuLabel.Text = $"CPU: {performance.CpuUsage:F1}%";
            memoryLabel.Text = $"内存: {(performance.TotalMemory - performance.AvailableMemory) * 100 / performance.TotalMemory:F1}%";

            // 更新图表（在实际项目中实现）
        }

        private void Exit_Click(object sender, EventArgs e)
        {
            // 确保完全退出应用程序
            performanceMonitor.StopMonitoring();
            SaveSettings();
            trayIcon.Dispose();
            Application.Exit();
        }

        private void Settings_Click(object sender, EventArgs e)
        {
            // 打开设置对话框
            MessageBox.Show("设置功能尚未实现", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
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
            MessageBox.Show("您使用的已经是最新版本", "检查更新", MessageBoxButtons.OK, MessageBoxIcon.Information);
        }

        #endregion

        #region 辅助方法

        private void SaveSettings()
        {
            try
            {
                var config = ConfigManager.GetConfig();
                config.General.MinimizeToTray = closeToTray;
                // 保存其他设置...
                ConfigManager.SaveConfig(config);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"保存配置文件时出错: {ex.Message}", "配置错误", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }

        private void UpdateStatusBar()
        {
            Task.Run(async () =>
            {
                while (true)
                {
                    var performance = performanceMonitor.GetCurrentPerformance();
                    this.Invoke(new Action(() =>
                    {
                        cpuLabel.Text = $"CPU: {performance.CpuUsage:F1}%";
                        memoryLabel.Text = $"内存: {(performance.TotalMemory - performance.AvailableMemory) * 100 / performance.TotalMemory:F1}%";
                    }));
                    await Task.Delay(2000);
                }
            });
        }

        #endregion

        // 各选项卡初始化方法将在 MainForm.Tabs.cs 中实现
    }
}