/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：AlertService.cs
// 文件功能：系统警报服务，管理和监控系统资源警报
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Collections.Generic;
using System.Data.SQLite;
using System.IO;
using System.Linq;
using SysMasterPro.Utils;

namespace SysMasterPro.Modules
{
    public class AlertService : IDisposable
    {
        private SQLiteConnection? dbConnection;
        private string dbPath = "Data/alerts.db";
        private bool disposed = false;

        public AlertService()
        {
            InitializeDatabase();
        }
        
        ~AlertService()
        {
            Dispose(false);
        }
        
        public void Dispose()
        {
            Dispose(true);
            GC.SuppressFinalize(this);
        }
        
        protected virtual void Dispose(bool disposing)
        {
            if (disposed)
                return;
            
            if (disposing)
            {
                // 释放托管资源
                if (dbConnection != null)
                {
                    try
                    {
                        if (dbConnection.State == System.Data.ConnectionState.Open)
                        {
                            dbConnection.Close();
                        }
                        dbConnection.Dispose();
                        dbConnection = null;
                    }
                    catch (Exception ex)
                    {
                        LogManager.LogError("关闭告警数据库连接时出错: " + ex.Message);
                    }
                }
            }
            
            disposed = true;
        }

        private void InitializeDatabase()
        {
            string directory = Path.GetDirectoryName(dbPath) ?? "";
            if (!string.IsNullOrEmpty(directory) && !Directory.Exists(directory))
            {
                Directory.CreateDirectory(directory);
            }

            if (!File.Exists(dbPath))
            {
                SQLiteConnection.CreateFile(dbPath);
                dbConnection = new SQLiteConnection($"Data Source={dbPath};Version=3;");
                dbConnection.Open();

                string sql = @"
                CREATE TABLE alert_configs (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    metric TEXT NOT NULL,
                    threshold REAL NOT NULL,
                    duration INTEGER NOT NULL,
                    action TEXT NOT NULL,
                    is_active INTEGER DEFAULT 1
                );

                CREATE TABLE alert_history (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    config_id INTEGER,
                    process_id INTEGER,
                    process_name TEXT,
                    metric_value REAL,
                    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
                    FOREIGN KEY(config_id) REFERENCES alert_configs(id)
                );";

                using (var command = new SQLiteCommand(sql, dbConnection))
                {
                    command.ExecuteNonQuery();
                }
            }
            else
            {
                dbConnection = new SQLiteConnection($"Data Source={dbPath};Version=3;");
                dbConnection.Open();
            }
        }

        public void AddAlertConfig(AlertConfig config)
        {
            string sql = @"
            INSERT INTO alert_configs 
            (metric, threshold, duration, action)
            VALUES (@metric, @threshold, @duration, @action)";

            using (var command = new SQLiteCommand(sql, dbConnection))
            {
                command.Parameters.AddWithValue("@metric", config.Metric);
                command.Parameters.AddWithValue("@threshold", config.Threshold);
                command.Parameters.AddWithValue("@duration", config.Duration);
                command.Parameters.AddWithValue("@action", config.Action.ToString());
                
                command.ExecuteNonQuery();
            }
        }

        public List<AlertConfig> GetAlertConfigs()
        {
            var configs = new List<AlertConfig>();
            
            string sql = "SELECT * FROM alert_configs WHERE is_active = 1";
            using (var command = new SQLiteCommand(sql, dbConnection))
            using (var reader = command.ExecuteReader())
            {
                while (reader.Read())
                {
                    configs.Add(new AlertConfig
                    {
                        Id = reader.GetInt32(0),
                        Metric = reader.GetString(1),
                        Threshold = reader.GetDouble(2),
                        Duration = reader.GetInt32(3),
                        Action = (AlertAction)Enum.Parse(typeof(AlertAction), reader.GetString(4))
                    });
                }
            }
            
            return configs;
        }

        public void CheckAlerts(ProcessInfo processInfo)
        {
            var configs = GetAlertConfigs()
                .Where(c => c.Metric == "cpu" || c.Metric == "memory")
                .ToList();

            foreach (var config in configs)
            {
                double value = config.Metric == "cpu" 
                    ? processInfo.CpuUsage 
                    : processInfo.MemoryUsage / (1024 * 1024);

                if (value >= config.Threshold)
                {
                    RecordAlert(config, processInfo, value);
                    
                    if (config.Action.HasFlag(AlertAction.Notify))
                    {
                        // 触发UI通知
                        AlertTriggered?.Invoke(this, new AlertEventArgs
                        {
                            ProcessName = processInfo.Name,
                            ProcessId = processInfo.Id,
                            Metric = config.Metric,
                            Value = value,
                            Threshold = config.Threshold
                        });
                    }
                }
            }
        }

        private void RecordAlert(AlertConfig config, ProcessInfo processInfo, double value)
        {
            string sql = @"
            INSERT INTO alert_history 
            (config_id, process_id, process_name, metric_value)
            VALUES (@configId, @processId, @processName, @value)";

            using (var command = new SQLiteCommand(sql, dbConnection))
            {
                command.Parameters.AddWithValue("@configId", config.Id);
                command.Parameters.AddWithValue("@processId", processInfo.Id);
                command.Parameters.AddWithValue("@processName", processInfo.Name);
                command.Parameters.AddWithValue("@value", value);
                
                command.ExecuteNonQuery();
            }
        }

        public event EventHandler<AlertEventArgs>? AlertTriggered;

        public List<AlertHistoryItem> GetAlertHistory(DateTime start, DateTime end)
        {
            var history = new List<AlertHistoryItem>();
            
            string sql = @"
            SELECT h.timestamp, h.process_name, h.process_id, c.metric, h.metric_value, c.threshold
            FROM alert_history h
            JOIN alert_configs c ON h.config_id = c.id
            WHERE h.timestamp BETWEEN @start AND @end
            ORDER BY h.timestamp DESC";

            using (var command = new SQLiteCommand(sql, dbConnection))
            {
                command.Parameters.AddWithValue("@start", start);
                command.Parameters.AddWithValue("@end", end);
                
                using (var reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        history.Add(new AlertHistoryItem
                        {
                            Timestamp = reader.GetDateTime(0),
                            ProcessName = reader.GetString(1),
                            ProcessId = reader.GetInt32(2),
                            Metric = reader.GetString(3),
                            Value = reader.GetDouble(4),
                            Threshold = reader.GetDouble(5)
                        });
                    }
                }
            }
            
            return history;
        }

        public class AlertHistoryItem
        {
            public DateTime Timestamp { get; set; }
            public string? ProcessName { get; set; }
            public int ProcessId { get; set; }
            public string? Metric { get; set; }
            public double Value { get; set; }
            public double Threshold { get; set; }
        }

        public class AlertConfig
        {
            public int Id { get; set; }
            public string? Metric { get; set; } // "cpu", "memory", "handles"
            public double Threshold { get; set; }
            public int Duration { get; set; } // seconds
            public AlertAction Action { get; set; }
        }

        public class AlertEventArgs : EventArgs
        {
            public string? ProcessName { get; set; }
            public int ProcessId { get; set; }
            public string? Metric { get; set; }
            public double Value { get; set; }
            public double Threshold { get; set; }
        }

        [Flags]
        public enum AlertAction
        {
            None = 0,
            Notify = 1,
            Log = 2,
            Both = Notify | Log
        }
    }
}