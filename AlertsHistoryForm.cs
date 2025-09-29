using System;
using System.Windows.Forms;
using SysMasterPro.Modules;

namespace SysMasterPro
{
    public partial class AlertsHistoryForm : Form
    {
        private readonly AlertService _alertService;

        public AlertsHistoryForm(AlertService alertService)
        {
            _alertService = alertService;
            InitializeComponent();
            LoadHistory();
        }

        private void InitializeComponent()
        {
            // 窗体设置
            Text = "告警历史记录";
            Width = 800;
            Height = 600;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;

            // 创建数据网格视图
            var dataGridView = new DataGridView
            {
                Dock = DockStyle.Fill,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                ReadOnly = true,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                RowHeadersVisible = false
            };

            // 添加列
            dataGridView.Columns.Add("Timestamp", "时间");
            dataGridView.Columns.Add("ProcessName", "进程名称");
            dataGridView.Columns.Add("ProcessId", "PID");
            dataGridView.Columns.Add("Metric", "指标");
            dataGridView.Columns.Add("Value", "值");
            dataGridView.Columns.Add("Threshold", "阈值");

            // 设置列格式
            dataGridView.Columns["Timestamp"].DefaultCellStyle.Format = "yyyy-MM-dd HH:mm:ss";
            dataGridView.Columns["Value"].DefaultCellStyle.Format = "F1";
            dataGridView.Columns["Threshold"].DefaultCellStyle.Format = "F1";

            // 添加控件
            Controls.Add(dataGridView);
        }

        private void LoadHistory()
        {
            // 获取最近7天的告警历史
            var history = _alertService.GetAlertHistory(DateTime.Now.AddDays(-7), DateTime.Now);
            
            // 绑定数据到网格视图
            ((DataGridView)Controls[0]).DataSource = history;
        }
    }
}