/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：AlertsConfigForm.cs
// 文件功能：警报配置表单，用于配置系统资源监控警报
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Windows.Forms;
using SysMasterPro.Modules;
using System.Linq;

namespace SysMasterPro
{
    public partial class AlertsConfigForm : Form
    {
        private readonly AlertService _alertService;

        public AlertsConfigForm(AlertService alertService)
        {
            _alertService = alertService;
            InitializeComponent();
            LoadConfigs();
        }

        private void InitializeComponent()
        {
            // 窗体设置
            Text = "告警配置";
            Width = 500;
            Height = 400;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;

            // 创建控件
            var tabControl = new TabControl { Dock = DockStyle.Fill };
            var tabCpu = new TabPage("CPU告警");
            var tabMemory = new TabPage("内存告警");
            
            // CPU告警配置
            AddAlertConfigControls(tabCpu, "cpu");
            
            // 内存告警配置
            AddAlertConfigControls(tabMemory, "memory");
            
            // 添加标签页
            tabControl.TabPages.Add(tabCpu);
            tabControl.TabPages.Add(tabMemory);
            
            // 添加保存按钮
            var btnSave = new Button
            {
                Text = "保存配置",
                Dock = DockStyle.Bottom,
                Height = 40
            };
            btnSave.Click += (s, e) => SaveConfigs();
            
            Controls.Add(tabControl);
            Controls.Add(btnSave);
        }

        private void AddAlertConfigControls(TabPage tab, string metric)
        {
            int y = 20;
            
            // 阈值标签和输入框
            var lblThreshold = new Label
            {
                Text = $"当{metric.ToUpper()}使用率超过 (%):",
                Location = new System.Drawing.Point(20, y),
                Width = 150
            };
            
            var numThreshold = new NumericUpDown
            {
                Location = new System.Drawing.Point(180, y),
                Width = 100,
                Minimum = 1,
                Maximum = 100,
                DecimalPlaces = 1,
                Increment = 0.1m
            };
            
            // 持续时间标签和输入框
            y += 40;
            var lblDuration = new Label
            {
                Text = "持续时间 (秒):",
                Location = new System.Drawing.Point(20, y),
                Width = 150
            };
            
            var numDuration = new NumericUpDown
            {
                Location = new System.Drawing.Point(180, y),
                Width = 100,
                Minimum = 1,
                Maximum = 3600,
                Value = 10
            };
            
            // 操作类型
            y += 40;
            var lblAction = new Label
            {
                Text = "操作:",
                Location = new System.Drawing.Point(20, y),
                Width = 150
            };
            
            var cbAction = new ComboBox
            {
                Location = new System.Drawing.Point(180, y),
                Width = 150,
                DropDownStyle = ComboBoxStyle.DropDownList
            };
            cbAction.Items.AddRange(new object[] { "仅通知", "仅记录", "通知并记录" });
            cbAction.SelectedIndex = 0;
            
            tab.Controls.AddRange(new Control[] { lblThreshold, numThreshold, lblDuration, numDuration, lblAction, cbAction });
            
            // 存储控件引用以便后续访问
            tab.Tag = new AlertConfigControls
            {
                Threshold = numThreshold,
                Duration = numDuration,
                Action = cbAction
            };
        }

        private void LoadConfigs()
        {
            var configs = _alertService.GetAlertConfigs();
            
            foreach (TabPage tab in ((TabControl)Controls[0]).TabPages)
            {
                var metric = tab.Text.Replace("告警", "").ToLower();
                var controls = (AlertConfigControls)tab.Tag;
                
                var config = configs.FirstOrDefault(c => c.Metric == metric);
                if (config != null)
                {
                    controls.Threshold.Value = (decimal)config.Threshold;
                    controls.Duration.Value = config.Duration;
                    controls.Action.SelectedIndex = (int)config.Action - 1;
                }
            }
        }

        private void SaveConfigs()
        {
            foreach (TabPage tab in ((TabControl)Controls[0]).TabPages)
            {
                var metric = tab.Text.Replace("告警", "").ToLower();
                var controls = (AlertConfigControls)tab.Tag;
                
                var config = new AlertService.AlertConfig
                {
                    Metric = metric,
                    Threshold = (double)controls.Threshold.Value,
                    Duration = (int)controls.Duration.Value,
                    Action = (AlertService.AlertAction)(controls.Action.SelectedIndex + 1)
                };
                
                _alertService.AddAlertConfig(config);
            }
            
            MessageBox.Show("配置已保存", "成功", MessageBoxButtons.OK, MessageBoxIcon.Information);
            Close();
        }

        private class AlertConfigControls
        {
            public NumericUpDown? Threshold { get; set; }
            public NumericUpDown? Duration { get; set; }
            public ComboBox? Action { get; set; }
        }
    }
}