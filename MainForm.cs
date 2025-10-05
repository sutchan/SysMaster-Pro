using System;
using System.Windows.Forms;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Threading.Tasks;
using SysMasterPro.Modules;
using System.Windows.Forms.DataVisualization.Charting;
using System.Data;

namespace SysMasterPro
{
    public partial class MainForm : Form
    {
        // 系统信息控件字典
        private Dictionary<string, Control> systemInfoControls = new Dictionary<string, Control>();
        // 性能图表列表
        private List<Chart> performanceCharts = new List<Chart>();
        // 应用程序核心
        private AppCore appCore = AppCore.Instance;
        // 进程管理器 - 从AppCore获取
        private ProcessManager processManager { get { return appCore.ProcessManager; } }
        // 内存清理器 - 从AppCore获取
        private MemoryCleaner memoryCleaner { get { return appCore.MemoryCleaner; } }
        // 性能监控器 - 从AppCore获取
        private PerformanceMonitor performanceMonitor { get { return appCore.PerformanceMonitor; } }
        // 更新定时器
        private System.Windows.Forms.Timer updateTimer = new System.Windows.Forms.Timer();
        // 程序启动时间
        private DateTime programStartTime = DateTime.Now;
        // 上次更新时间
        private DateTime lastUpdateTime = DateTime.Now;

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
                    Modules.LogManager.LogError("重置设置失败: " + ex.Message);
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
                    Modules.LogManager.LogError("保存设置失败: " + ex.Message);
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
                Modules.LogManager.LogError("加载通用设置失败: " + ex.Message);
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
            themeComboBox.SelectedIndexChanged += (sender, e) => PreviewThemeChange(themeComboBox.SelectedItem.ToString());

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
            colorSchemeComboBox.SelectedIndexChanged += (sender, e) => PreviewColorSchemeChange(colorSchemeComboBox.SelectedItem.ToString());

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
                // 添加实时预览功能
                PreviewFontSizeChange(fontSizeTrackBar.Value);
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
                Modules.LogManager.LogError("加载外观设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 预览字体大小变化
        /// </summary>
        /// <param name="size">新的字体大小</param>
        private void PreviewFontSizeChange(int size)
        {
            try
            {
                // 应用字体大小到设置页面
                Font newFont = new Font(Font.FontFamily, size);
                ApplyFontSizeToSettingsPage(newFont);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("预览字体大小变化失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 预览主题变化
        /// </summary>
        /// <param name="themeName">主题名称</param>
        private void PreviewThemeChange(string themeName)
        {
            try
            {
                string theme = themeName switch
                {
                    "深色主题" => "Dark",
                    "浅色主题" => "Light",
                    "跟随系统" => "System",
                    _ => "Light"
                };
                
                // 应用主题到设置页面
                ApplyThemeToSettingsPage(theme);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("预览主题变化失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 预览颜色方案变化
        /// </summary>
        /// <param name="schemeName">颜色方案名称</param>
        private void PreviewColorSchemeChange(string schemeName)
        {
            try
            {
                // 应用颜色方案到设置页面
                ApplyColorSchemeToSettingsPage(schemeName);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("预览颜色方案变化失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 应用字体大小到设置页面
        /// </summary>
        /// <param name="newFont">新的字体</param>
        private void ApplyFontSizeToSettingsPage(Font newFont)
        {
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
                // 递归更新设置页面上的所有控件字体
                UpdateControlFont(settingsTabPage.Controls, newFont);
            }
        }

        /// <summary>
        /// 应用主题到设置页面
        /// </summary>
        /// <param name="theme">主题名称</param>
        private void ApplyThemeToSettingsPage(string theme)
        {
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
                if (theme == "Dark")
                {
                    UpdateControlColors(settingsTabPage.Controls);
                }
                else
                {
                    ResetControlColors(settingsTabPage.Controls);
                }
            }
        }

        /// <summary>
        /// 应用颜色方案到设置页面
        /// </summary>
        /// <param name="schemeName">颜色方案名称</param>
        private void ApplyColorSchemeToSettingsPage(string schemeName)
        {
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
                // 先应用当前主题的基础颜色
                AppConfig config = ConfigManager.GetConfig();
                if (config.General.Theme == "Dark")
                {
                    UpdateControlColors(settingsTabPage.Controls);
                }
                else
                {
                    ResetControlColors(settingsTabPage.Controls);
                }
                
                // 然后应用颜色方案的强调色
                ApplyColorSchemeToControls(settingsTabPage.Controls, schemeName);
            }
        }

        /// <summary>
        /// 递归更新控件字体
        /// </summary>
        /// <param name="controls">控件集合</param>
        /// <param name="newFont">新的字体</param>
        private void UpdateControlFont(Control.ControlCollection controls, Font newFont)
        {
            foreach (Control control in controls)
            {
                // 不更新滚动条等特殊控件的字体
                if (!(control is ScrollBar || control is TrackBar))
                {
                    control.Font = newFont;
                }
                
                // 递归更新子控件
                if (control.HasChildren)
                {
                    UpdateControlFont(control.Controls, newFont);
                }
            }
        }

        /// <summary>
        /// 应用颜色方案到控件
        /// </summary>
        /// <param name="controls">控件集合</param>
        /// <param name="schemeName">颜色方案名称</param>
        private void ApplyColorSchemeToControls(Control.ControlCollection controls, string schemeName)
        {
            Color accentColor = GetAccentColorForScheme(schemeName);
            
            foreach (Control control in controls)
            {
                // 对按钮应用强调色
                if (control is Button)
                {
                    control.ForeColor = accentColor;
                }
                // 对标签页控件应用强调色
                else if (control is TabControl)
                {
                    TabControl tabControl = (TabControl)control;
                    tabControl.DrawMode = TabDrawMode.OwnerDrawFixed;
                    tabControl.DrawItem += (sender, e) =>
                    {
                        // 绘制标签页
                        TabControl senderTab = (TabControl)sender;
                        using (SolidBrush brush = new SolidBrush(e.State == DrawItemState.Selected ? accentColor : senderTab.ForeColor))
                        {
                            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
                            {
                                e.Graphics.DrawString(senderTab.TabPages[e.Index].Text, senderTab.Font, brush, e.Bounds, sf);
                            }
                        }
                    };
                }
                // 对链接标签应用强调色
                else if (control is LinkLabel)
                {
                    control.ForeColor = accentColor;
                }
                
                // 递归更新子控件
                if (control.HasChildren)
                {
                    ApplyColorSchemeToControls(control.Controls, schemeName);
                }
            }
        }

        /// <summary>
        /// 获取颜色方案对应的强调色
        /// </summary>
        /// <param name="schemeName">颜色方案名称</param>
        /// <returns>强调色</returns>
        private Color GetAccentColorForScheme(string schemeName)
        {
            switch (schemeName)
            {
                case "蓝色":
                    return Color.RoyalBlue;
                case "绿色":
                    return Color.ForestGreen;
                case "紫色":
                    return Color.Purple;
                case "橙色":
                    return Color.Orange;
                default:
                    return Color.RoyalBlue;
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
                Modules.LogManager.LogError("加载高级设置失败: " + ex.Message);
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
                Modules.LogManager.LogError("重置设置时发生错误: " + ex.Message);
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
                                            if (refreshIntervalComboBox != null && refreshIntervalComboBox.SelectedItem != null)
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
                                            if (logLevelComboBox != null && logLevelComboBox.SelectedItem != null)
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
                                            if (themeComboBox != null && themeComboBox.SelectedItem != null)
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

                                            // 获取颜色方案设置
                                            ComboBox colorSchemeComboBox = settingsTable.GetControlFromPosition(1, 2) as ComboBox;
                                            if (colorSchemeComboBox != null && colorSchemeComboBox.SelectedItem != null)
                                            {
                                                config.General.ColorScheme = colorSchemeComboBox.SelectedItem.ToString();
                                            }

                                            // 获取字体大小设置
                                            TrackBar fontSizeTrackBar = settingsTable.GetControlFromPosition(1, 3) as TrackBar;
                                            if (fontSizeTrackBar != null)
                                            {
                                                config.General.FontSize = fontSizeTrackBar.Value;
                                            }

                                            // 获取显示详细信息设置
                                            CheckBox showDetailedInfoCheckBox = settingsTable.GetControlFromPosition(0, 5) as CheckBox;
                                            if (showDetailedInfoCheckBox != null)
                                            {
                                                config.General.ShowDetailedInfo = showDetailedInfoCheckBox.Checked;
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

                                            // 获取日志文件大小限制
                                            NumericUpDown logFileSizeNumericUpDown = settingsTable.GetControlFromPosition(1, 4) as NumericUpDown;
                                            if (logFileSizeNumericUpDown != null)
                                            {
                                                config.General.LogFileSizeLimit = (int)logFileSizeNumericUpDown.Value;
                                            }

                                            // 获取高级模式设置
                                            CheckBox advancedModeCheckBox = settingsTable.GetControlFromPosition(0, 5) as CheckBox;
                                            if (advancedModeCheckBox != null)
                                            {
                                                config.General.AdvancedMode = advancedModeCheckBox.Checked;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 保存配置并记录保存时间
                config.General.LastConfigSaveTime = DateTime.Now;
                
                // 使用AppCore保存配置
                appCore.SaveUserSettings();

                // 应用配置更改
                ApplySettingsFromConfig(config);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("保存设置时发生错误: " + ex.Message);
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
                Modules.LogManager.LogError("应用设置时发生错误: " + ex.Message);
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
                Modules.LogManager.LogError("应用主题时发生错误: " + ex.Message);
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
                Modules.LogManager.LogError("应用颜色方案时发生错误: " + ex.Message);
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
                Modules.LogManager.LogError("应用字体大小时发生错误: " + ex.Message);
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
                Modules.LogManager.LogError("应用高级模式时发生错误: " + ex.Message);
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
                // 使用默认间隔初始化定时器
                InitializeTimer(1000);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("初始化定时器失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化定时器并设置更新间隔
        /// </summary>
        /// <param name="interval">更新间隔（毫秒）</param>
        private void InitializeTimer(int interval)
        {
            try
            {
                // 如果定时器已经存在，先停止并释放
                if (updateTimer != null)
                {
                    updateTimer.Stop();
                    updateTimer.Dispose();
                }
                
                // 创建新的更新定时器
                updateTimer = new System.Windows.Forms.Timer();
                updateTimer.Interval = interval > 0 ? interval : 1000; // 确保间隔大于0，否则使用默认值
                updateTimer.Tick += UpdateTimer_Tick;
                updateTimer.Start();

                lastUpdateTime = DateTime.Now;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("初始化定时器失败: " + ex.Message);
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
                Modules.LogManager.LogError("更新定时器事件处理失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新内存图表
        /// </summary>
        private void UpdateMemoryChart()
        {
            try
            {
                // 这里可以实现内存图表的更新逻辑
                // 由于我们没有看到具体的图表控件定义，这里只做基本框架
                if (performanceMonitor != null)
                {
                    var performanceData = performanceMonitor.GetPerformanceData();
                    // 假设存在一个内存图表控件
                    // 实际项目中需要根据实际的控件名称和类型进行修改
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("更新内存图表失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新性能图表
        /// </summary>
        private void UpdatePerformanceCharts()
        {
            try
            {
                // 这里可以实现所有性能图表的更新逻辑
                if (performanceMonitor != null)
                {
                    var performanceData = performanceMonitor.GetPerformanceData();
                    // 遍历性能图表列表并更新数据
                    foreach (Chart chart in performanceCharts)
                    {
                        // 根据图表类型更新不同的数据
                        // 实际项目中需要根据实际的图表类型和数据结构进行修改
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("更新性能图表失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 更新首页指标卡片
        /// </summary>
        private void UpdateHomeMetricCards()
        {
            try
            {
                if (performanceMonitor != null)
                {
                    var performanceData = performanceMonitor.GetPerformanceData();
                    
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
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("更新首页指标卡片失败: " + ex.Message);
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
                    SystemPerformanceData performanceData = performanceMonitor.GetPerformanceData();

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
                Modules.LogManager.LogError("更新性能数据失败: " + ex.Message);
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
                Modules.LogManager.LogError("更新进程列表失败: " + ex.Message);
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
                Modules.LogManager.LogError("更新状态栏失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 加载用户设置
        /// </summary>
        private void LoadUserSettings()
        {
            try
            {
                // 使用AppCore加载基础用户设置
                appCore.LoadUserSettings();
                
                // 获取当前配置
                AppConfig config = ConfigManager.GetConfig();
                
                // 应用UI相关设置
                ApplySettingsFromConfig(config);
                
                // 初始化定时器
                InitializeTimer(config.Performance.UpdateInterval);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("加载用户设置失败: " + ex.Message);
            }
        }

        

        /// <summary>
        /// 初始化进程管理标签页
        /// </summary>
        private void InitializeProcessManagementTab()
        {
            try
            {
                // 查找进程管理标签页
                TabPage processTabPage = null;
                foreach (TabPage tabPage in tabControlMain.TabPages)
                {
                    if (tabPage.Text == "进程管理")
                    {
                        processTabPage = tabPage;
                        break;
                    }
                }

                if (processTabPage == null)
                {
                    // 如果不存在，则创建一个新的标签页
                    processTabPage = new TabPage("进程管理");
                    tabControlMain.TabPages.Add(processTabPage);
                }

                // 清空标签页内容
                processTabPage.Controls.Clear();

                // 创建主面板
                Panel mainPanel = new Panel();
                mainPanel.Dock = DockStyle.Fill;
                mainPanel.Padding = new Padding(10);
                processTabPage.Controls.Add(mainPanel);

                // 创建进程列表控件
                processDataGridView = new DataGridView();
                processDataGridView.Dock = DockStyle.Fill;
                processDataGridView.AutoGenerateColumns = true;
                processDataGridView.AllowUserToAddRows = false;
                processDataGridView.AllowUserToDeleteRows = false;
                processDataGridView.ReadOnly = true;
                processDataGridView.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
                processDataGridView.MultiSelect = false;
                processDataGridView.ColumnHeadersDefaultCellStyle.Font = new Font(Font.FontFamily, 10, FontStyle.Bold);
                processDataGridView.DefaultCellStyle.Font = new Font(Font.FontFamily, 9);
                processDataGridView.RowHeadersWidth = 30;
                processDataGridView.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;

                // 添加到主面板
                mainPanel.Controls.Add(processDataGridView);

                Modules.LogManager.LogInfo("进程管理标签页已初始化");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("初始化进程管理标签页失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 主窗口加载事件
        /// </summary>
        private void MainForm_Load(object sender, EventArgs e)
        {
            try
            {
                Modules.LogManager.LogInfo("主窗口已加载");
                
                // 初始化AppCore
                appCore.Initialize();
                
                // 初始化进程管理标签页
                InitializeProcessManagementTab();
                
                // 加载用户设置
                LoadUserSettings();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("主窗口加载事件处理失败: " + ex.Message);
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

                // 释放AppCore资源
                appCore.Cleanup();

                Modules.LogManager.LogInfo("SysMaster Pro 已关闭");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("主窗口关闭事件处理失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 显示关于对话框
        /// </summary>
        private void ShowAboutDialog()
        {
            try
            {
                MessageBox.Show("SysMaster Pro\n版本: 1.1.0\n作者: SutChan\n\n系统管理优化工具\n\n版权所有 © 2023", "关于 SysMaster Pro", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("显示关于对话框失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 显示帮助文档
        /// </summary>
        private void ShowHelpDocumentation()
        {
            try
            {
                MessageBox.Show("帮助文档正在开发中...", "帮助", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("显示帮助文档失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 刷新按钮点击事件
        /// </summary>
        private void toolStripButtonRefresh_Click(object sender, EventArgs e)
        {
            try
            {
                // 更新状态栏
                UpdateStatusBar();

                // 更新内存图表
                UpdateMemoryChart();

                // 根据当前选中的标签页更新对应的数据
                switch (tabControlMain.SelectedIndex)
                {
                    case 0: // 首页
                        UpdatePerformanceCharts();
                        UpdateHomeMetricCards();
                        break;
                    case 1: // 性能监控
                        UpdatePerformanceData();
                        break;
                    case 2: // 进程管理
                        UpdateProcessList();
                        lastUpdateTime = DateTime.Now;
                        break;
                    // 其他标签页可以在这里添加
                }
                
                Modules.LogManager.LogInfo("系统状态已刷新");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("刷新系统状态失败: " + ex.Message);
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
                    Modules.LogManager.LogInfo($"内存清理已执行，释放了{result.FreedMemoryMB:F2} MB内存");
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("内存清理执行失败: " + ex.Message);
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
                Modules.LogManager.LogError("打开设置失败: " + ex.Message);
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
                Modules.LogManager.LogError("打开选项失败: " + ex.Message);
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
                Modules.LogManager.LogError("打开用户手册失败: " + ex.Message);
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
                Modules.LogManager.LogError("打开关于对话框失败: " + ex.Message);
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
                Modules.LogManager.LogError("退出应用程序失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 刷新菜单项点击事件
        /// </summary>
        private void refreshToolStripMenuItem_Click(object sender, EventArgs e)
        {
            try
            {
                // 调用工具栏刷新按钮的点击事件来执行相同的刷新操作
                toolStripButtonRefresh_Click(sender, e);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("刷新系统状态失败: " + ex.Message);
            }
        }
    }
}