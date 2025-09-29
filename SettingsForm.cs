/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：SettingsForm.cs
// 文件功能：应用程序设置表单，提供各种配置选项
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Windows.Forms;

namespace SysMasterPro
{
    /// <summary>
    /// 设置表单，提供丰富的配置选项
    /// </summary>
    public partial class SettingsForm : Form
    {
        // 配置选项
        public int UpdateInterval { get; set; } = 1000;
        public bool MinimizeToTray { get; set; } = false;
        public string Language { get; set; } = "zh";
        public bool ShowCpuChart { get; set; } = true;
        public bool ShowMemoryChart { get; set; } = true;
        
        /// <summary>
        /// 构造函数
        /// </summary>
        public SettingsForm()
        {
            InitializeComponent();
        }
        
        /// <summary>
        /// 初始化组件
        /// </summary>
        private void InitializeComponent()
        {
            this.SuspendLayout();
            // 
            // SettingsForm
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(400, 300);
            this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            this.MinimizeBox = false;
            this.Name = "SettingsForm";
            this.Text = "设置";
            this.Load += new System.EventHandler(this.SettingsForm_Load);
            this.ResumeLayout(false);
            
            // 初始化UI控件
            InitializeSettingsControls();
        }
        
        /// <summary>
        /// 初始化设置控件
        /// </summary>
        private void InitializeSettingsControls()
        {
            // 创建分组框
            GroupBox updateGroup = new GroupBox
            {
                Text = "更新设置",
                Location = new System.Drawing.Point(10, 10),
                Size = new System.Drawing.Size(370, 80)
            };
            
            GroupBox chartGroup = new GroupBox
            {
                Text = "图表设置",
                Location = new System.Drawing.Point(10, 95),
                Size = new System.Drawing.Size(370, 80)
            };
            
            GroupBox behaviorGroup = new GroupBox
            {
                Text = "行为设置",
                Location = new System.Drawing.Point(10, 180),
                Size = new System.Drawing.Size(370, 60)
            };

            // 语言设置分组框
            GroupBox languageGroup = new GroupBox
            {
                Text = "语言设置",
                Location = new System.Drawing.Point(10, 245),
                Size = new System.Drawing.Size(370, 60)
            };
            
            // 更新间隔标签和数值选择器
            Label intervalLabel = new Label
            {
                Text = "更新间隔 (毫秒):",
                Location = new System.Drawing.Point(10, 20),
                AutoSize = true
            };
            
            NumericUpDown intervalNumeric = new NumericUpDown
            {
                Name = "intervalNumeric",
                Location = new System.Drawing.Point(130, 18),
                Minimum = 100,
                Maximum = 5000,
                Increment = 100,
                Width = 100
            };
            
            // 图表显示复选框
            CheckBox cpuChartCheck = new CheckBox
            {
                Name = "cpuChartCheck",
                Text = "显示CPU图表",
                Location = new System.Drawing.Point(20, 20),
                AutoSize = true
            };
            
            CheckBox memoryChartCheck = new CheckBox
            {
                Name = "memoryChartCheck",
                Text = "显示内存图表",
                Location = new System.Drawing.Point(150, 20),
                AutoSize = true
            };
            
            // 最小化到托盘复选框
            CheckBox minimizeToTrayCheck = new CheckBox
            {
                Name = "minimizeToTrayCheck",
                Text = "最小化到系统托盘",
                Location = new System.Drawing.Point(20, 20),
                AutoSize = true
            };

            // 语言选择下拉框
            Label languageLabel = new Label
            {
                Text = "界面语言:",
                Location = new System.Drawing.Point(20, 20),
                AutoSize = true
            };

            ComboBox languageComboBox = new ComboBox
            {
                Name = "languageComboBox",
                Location = new System.Drawing.Point(100, 18),
                DropDownStyle = ComboBoxStyle.DropDownList,
                Width = 150
            };
            // 添加语言选项
            languageComboBox.Items.AddRange(new object[] { "English (英文)", "中文 (Chinese)" });
            
            // 确认按钮
            Button okButton = new Button
            {
                Text = "确定",
                DialogResult = DialogResult.OK,
                Location = new System.Drawing.Point(220, 245),
                Width = 75
            };
            
            // 取消按钮
            Button cancelButton = new Button
            {
                Text = "取消",
                DialogResult = DialogResult.Cancel,
                Location = new System.Drawing.Point(305, 245),
                Width = 75
            };
            
            // 添加控件到分组框
            updateGroup.Controls.Add(intervalLabel);
            updateGroup.Controls.Add(intervalNumeric);
            
            chartGroup.Controls.Add(cpuChartCheck);
            chartGroup.Controls.Add(memoryChartCheck);
            
            behaviorGroup.Controls.Add(minimizeToTrayCheck);
            
            languageGroup.Controls.Add(languageLabel);
            languageGroup.Controls.Add(languageComboBox);
            
            // 添加控件到表单
            this.Controls.Add(updateGroup);
            this.Controls.Add(chartGroup);
            this.Controls.Add(behaviorGroup);
            this.Controls.Add(languageGroup);
            this.Controls.Add(okButton);
            this.Controls.Add(cancelButton);
            
            // 调整按钮位置
            okButton.Location = new System.Drawing.Point(220, 310);
            cancelButton.Location = new System.Drawing.Point(305, 310);
            
            // 调整表单大小
            this.ClientSize = new System.Drawing.Size(400, 350);
            
            // 设置默认按钮
            this.AcceptButton = okButton;
            this.CancelButton = cancelButton;
        }
        
        /// <summary>
        /// 加载表单时初始化控件值
        /// </summary>
        private void SettingsForm_Load(object? sender, EventArgs e)
        {
            // 设置控件初始值
            var intervalControls = this.Controls.Find("intervalNumeric", true);
            NumericUpDown? intervalNumeric = intervalControls.Length > 0 ? intervalControls[0] as NumericUpDown : null;
            if (intervalNumeric != null)
            {
                intervalNumeric.Value = UpdateInterval;
            }
            
            var cpuChartControls = this.Controls.Find("cpuChartCheck", true);
            CheckBox? cpuChartCheck = cpuChartControls.Length > 0 ? cpuChartControls[0] as CheckBox : null;
            if (cpuChartCheck != null)
            {
                cpuChartCheck.Checked = ShowCpuChart;
            }
            
            var memoryChartControls = this.Controls.Find("memoryChartCheck", true);
            CheckBox? memoryChartCheck = memoryChartControls.Length > 0 ? memoryChartControls[0] as CheckBox : null;
            if (memoryChartCheck != null)
            {
                memoryChartCheck.Checked = ShowMemoryChart;
            }
            
            var minimizeToTrayControls = this.Controls.Find("minimizeToTrayCheck", true);
            CheckBox? minimizeToTrayCheck = minimizeToTrayControls.Length > 0 ? minimizeToTrayControls[0] as CheckBox : null;
            if (minimizeToTrayCheck != null)
            {
                minimizeToTrayCheck.Checked = MinimizeToTray;
            }
            
            // 设置语言下拉框初始值
            var languageControls = this.Controls.Find("languageComboBox", true);
            ComboBox? languageComboBox = languageControls.Length > 0 ? languageControls[0] as ComboBox : null;
            if (languageComboBox != null)
            {
                // 根据Language属性设置选中项
                if (string.IsNullOrEmpty(Language) || Language.ToLower() == "en")
                {
                    languageComboBox.SelectedIndex = 0; // English
                }
                else if (Language.ToLower() == "zh")
                {
                    languageComboBox.SelectedIndex = 1; // Chinese
                }
                else
                {
                    languageComboBox.SelectedIndex = 0; // 默认选择English
                }
            }
        }
        
        /// <summary>
        /// 保存设置
        /// </summary>
        public void SaveSettings()
        {
            // 从控件获取值
            var intervalControls = this.Controls.Find("intervalNumeric", true);
            NumericUpDown? intervalNumeric = intervalControls.Length > 0 ? intervalControls[0] as NumericUpDown : null;
            if (intervalNumeric != null)
            {
                UpdateInterval = Convert.ToInt32(intervalNumeric.Value);
            }
            
            var cpuChartControls = this.Controls.Find("cpuChartCheck", true);
            CheckBox? cpuChartCheck = cpuChartControls.Length > 0 ? cpuChartControls[0] as CheckBox : null;
            if (cpuChartCheck != null)
            {
                ShowCpuChart = cpuChartCheck.Checked;
            }
            
            var memoryChartControls = this.Controls.Find("memoryChartCheck", true);
            CheckBox? memoryChartCheck = memoryChartControls.Length > 0 ? memoryChartControls[0] as CheckBox : null;
            if (memoryChartCheck != null)
            {
                ShowMemoryChart = memoryChartCheck.Checked;
            }
            
            var minimizeToTrayControls = this.Controls.Find("minimizeToTrayCheck", true);
            CheckBox? minimizeToTrayCheck = minimizeToTrayControls.Length > 0 ? minimizeToTrayControls[0] as CheckBox : null;
            if (minimizeToTrayCheck != null)
            {
                MinimizeToTray = minimizeToTrayCheck.Checked;
            }
            
            // 保存语言设置
            var languageControls = this.Controls.Find("languageComboBox", true);
            ComboBox? languageComboBox = languageControls.Length > 0 ? languageControls[0] as ComboBox : null;
            if (languageComboBox != null)
            {
                // 根据选中项设置Language属性
                if (languageComboBox.SelectedIndex == 0)
                {
                    Language = "en";
                }
                else if (languageComboBox.SelectedIndex == 1)
                {
                    Language = "zh";
                }
            }
        }
    }
}