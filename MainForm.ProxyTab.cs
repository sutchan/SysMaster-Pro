using System;
using System.Drawing;
using System.Windows.Forms;
using System.Threading.Tasks;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    // MainForm 的部分类，包含代理设置选项卡的初始化代码
    public partial class MainForm
    {
        private void InitializeProxyTab(TabPage tab)
        {
            // 创建代理设置面板
            TableLayoutPanel layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                RowCount = 6,
                ColumnCount = 2,
                Padding = new Padding(20),
                RowStyles = {
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Absolute, 40),
                    new RowStyle(SizeType.Percent, 100),
                    new RowStyle(SizeType.Absolute, 40)
                }
            };

            // 创建控件
            CheckBox enableProxyCheckBox = new CheckBox
            {
                Text = "启用系统代理",
                AutoSize = true
            };

            Label serverLabel = new Label
            {
                Text = "代理服务器:",
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleLeft
            };

            TextBox serverTextBox = new TextBox
            {
                Dock = DockStyle.Fill
            };

            Label portLabel = new Label
            {
                Text = "端口:",
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleLeft
            };

            NumericUpDown portNumeric = new NumericUpDown
            {
                Minimum = 1,
                Maximum = 65535,
                Value = 8080,
                Dock = DockStyle.Fill
            };

            Label exceptionsLabel = new Label
            {
                Text = "不使用代理的地址:",
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleLeft
            };

            TextBox exceptionsTextBox = new TextBox
            {
                Text = "<local>",
                Dock = DockStyle.Fill,
                Multiline = true
            };

            FlowLayoutPanel buttonPanel = new FlowLayoutPanel
            {
                Dock = DockStyle.Fill,
                FlowDirection = FlowDirection.RightToLeft
            };

            Button applyButton = new Button
            {
                Text = "应用",
                Width = 100
            };

            Button testButton = new Button
            {
                Text = "测试连接",
                Width = 100
            };

            // 添加事件处理程序
            enableProxyCheckBox.CheckedChanged += (s, e) => {
                serverTextBox.Enabled = enableProxyCheckBox.Checked;
                portNumeric.Enabled = enableProxyCheckBox.Checked;
                exceptionsTextBox.Enabled = enableProxyCheckBox.Checked;
            };

            applyButton.Click += (s, e) => ApplyProxySettings(
                enableProxyCheckBox.Checked,
                serverTextBox.Text,
                (int)portNumeric.Value,
                exceptionsTextBox.Text
            );

            testButton.Click += (s, e) => TestProxyConnection(
                enableProxyCheckBox.Checked,
                serverTextBox.Text,
                (int)portNumeric.Value
            );

            // 添加控件到面板
            buttonPanel.Controls.Add(applyButton);
            buttonPanel.Controls.Add(testButton);

            layout.Controls.Add(enableProxyCheckBox, 0, 0);
            layout.SetColumnSpan(enableProxyCheckBox, 2);

            layout.Controls.Add(serverLabel, 0, 1);
            layout.Controls.Add(serverTextBox, 1, 1);

            layout.Controls.Add(portLabel, 0, 2);
            layout.Controls.Add(portNumeric, 1, 2);

            layout.Controls.Add(exceptionsLabel, 0, 3);
            layout.Controls.Add(exceptionsTextBox, 1, 3);
            layout.SetRowSpan(exceptionsTextBox, 2);

            layout.Controls.Add(buttonPanel, 1, 5);

            tab.Controls.Add(layout);

            // 加载当前代理设置
            LoadProxySettings(enableProxyCheckBox, serverTextBox, portNumeric, exceptionsTextBox);
        }

        private void LoadProxySettings(CheckBox enableCheckBox, TextBox serverTextBox, 
            NumericUpDown portNumeric, TextBox exceptionsTextBox)
        {
            try
            {
                var settings = proxyManager.GetCurrentSettings();
                enableCheckBox.Checked = settings.Enabled;
                serverTextBox.Text = settings.ServerAddress;
                portNumeric.Value = settings.Port;
                exceptionsTextBox.Text = settings.Exceptions;

                // 根据代理状态设置控件启用状态
                serverTextBox.Enabled = settings.Enabled;
                portNumeric.Enabled = settings.Enabled;
                exceptionsTextBox.Enabled = settings.Enabled;
            }
            catch (Exception ex)
            {
                MessageBox.Show($"加载代理设置时出错: {ex.Message}", "错误",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void ApplyProxySettings(bool enabled, string server, int port, string exceptions)
        {
            try
            {
                statusLabel.Text = "正在应用代理设置...";
                
                var settings = new ProxySettings
                {
                    Enabled = enabled,
                    ServerAddress = server,
                    Port = port,
                    Exceptions = exceptions
                };

                if (proxyManager.ApplySettings(settings))
                {
                    statusLabel.Text = enabled ? "已启用系统代理" : "已禁用系统代理";
                    MessageBox.Show("代理设置已成功应用", "成功", 
                        MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
                else
                {
                    statusLabel.Text = "应用代理设置失败";
                    MessageBox.Show("应用代理设置失败，请检查您的输入", "错误",
                        MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"应用代理设置时出错: {ex.Message}", "错误",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                statusLabel.Text = "应用代理设置失败";
            }
        }

        private void TestProxyConnection(bool enabled, string server, int port)
        {
            if (!enabled)
            {
                MessageBox.Show("请先启用代理", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            statusLabel.Text = "正在测试代理连接...";
            
            Task.Run(() =>
            {
                try
                {
                    bool success = proxyManager.TestConnection("https://www.baidu.com", 5000);
                    
                    this.Invoke(new Action(() =>
                    {
                        if (success)
                        {
                            statusLabel.Text = "代理连接测试成功";
                            MessageBox.Show("代理连接测试成功", "成功",
                                MessageBoxButtons.OK, MessageBoxIcon.Information);
                        }
                        else
                        {
                            statusLabel.Text = "代理连接测试失败";
                            MessageBox.Show("代理连接测试失败，请检查代理设置", "错误",
                                MessageBoxButtons.OK, MessageBoxIcon.Error);
                        }
                    }));
                }
                catch (Exception ex)
                {
                    this.Invoke(new Action(() =>
                    {
                        MessageBox.Show($"测试代理连接时出错: {ex.Message}", "错误",
                            MessageBoxButtons.OK, MessageBoxIcon.Error);
                        statusLabel.Text = "代理连接测试失败";
                    }));
                }
            });
        }
    }
}