//! crates/sm-core/src/maintenance/idle.rs v1.8.172
//!
//! 空闲触发器（M-14）：纯函数判定「是否应触发维护」。
//! 时间以参数注入（禁直接读系统时钟），便于单测；CPU 门限 + 重入守卫 + 单调性保护。

/// 空闲判定器：距上次活动时长 + CPU 门限 + 重入守卫。
#[derive(Debug, Clone)]
pub struct IdleTrigger {
    /// 空闲阈值（毫秒）：距上次活动超过该值才视为空闲。
    idle_threshold_ms: u64,
    /// CPU 门限（百分比）：CPU 高于该值不触发；`None` = 不门控。
    cpu_threshold_percent: Option<f64>,
    /// 上次活动时间（毫秒时间戳，由调用方注入）。
    last_activity_ms: u64,
}

impl IdleTrigger {
    /// 新建触发器。`now_ms` 作为初始活动基准（启动即视为刚有活动）。
    pub fn new(idle_threshold_ms: u64, cpu_threshold_percent: Option<f64>, now_ms: u64) -> Self {
        Self {
            idle_threshold_ms,
            cpu_threshold_percent,
            last_activity_ms: now_ms,
        }
    }

    /// 记录一次用户/系统活动（键盘 / 鼠标 / IO 均视为活动，喂入空闲基准）。
    /// 单调性保护：忽略乱序 / 回拨的时间戳，避免把「过去」当基准导致误判空闲。
    pub fn note_activity(&mut self, now_ms: u64) {
        if now_ms > self.last_activity_ms {
            self.last_activity_ms = now_ms;
        }
    }

    pub fn last_activity_ms(&self) -> u64 {
        self.last_activity_ms
    }

    /// 是否应触发维护。
    /// - `now_ms`：当前时间（注入）。
    /// - `cpu_percent`：当前 CPU 占用；`None` = 未测得，不门控。
    /// - `already_running`：重入守卫——维护进行中不重复触发。
    pub fn should_trigger(
        &self,
        now_ms: u64,
        cpu_percent: Option<f64>,
        already_running: bool,
    ) -> bool {
        if already_running {
            return false;
        }
        let idle_ms = now_ms.saturating_sub(self.last_activity_ms);
        if idle_ms < self.idle_threshold_ms {
            return false;
        }
        // NaN/无穷大属于异常读数：`NaN > th` 恒为 false，若不拦截会被当成
        // 「CPU 未超阈值」而错误触发维护。异常一律 fail-closed（不触发）。
        if let Some(cpu) = cpu_percent {
            if !cpu.is_finite() {
                return false;
            }
        }
        if let Some(th) = self.cpu_threshold_percent {
            if !th.is_finite() {
                return false;
            }
        }
        !matches!(
            (cpu_percent, self.cpu_threshold_percent),
            (Some(cpu), Some(th)) if cpu > th
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn non_finite_cpu_never_triggers() {
        let t = IdleTrigger::new(1_000, Some(80.0), 0);
        assert!(
            !t.should_trigger(5_000, Some(f64::NAN), false),
            "NaN 读数不得被当成「CPU 未超阈值」"
        );
        assert!(!t.should_trigger(5_000, Some(f64::INFINITY), false));
        let bad_gate = IdleTrigger::new(1_000, Some(f64::NAN), 0);
        assert!(!bad_gate.should_trigger(5_000, Some(5.0), false));
    }

    #[test]
    fn not_idle_before_threshold() {
        let t = IdleTrigger::new(10_000, Some(80.0), 0);
        assert!(!t.should_trigger(9_999, Some(5.0), false));
        assert!(t.should_trigger(10_000, Some(5.0), false));
    }

    #[test]
    fn cpu_gate_blocks_when_busy() {
        let t = IdleTrigger::new(1_000, Some(80.0), 0);
        assert!(
            !t.should_trigger(5_000, Some(90.0), false),
            "CPU 高于门限不触发"
        );
        assert!(t.should_trigger(5_000, Some(50.0), false));
    }

    #[test]
    fn cpu_unknown_does_not_gate() {
        let t = IdleTrigger::new(1_000, Some(80.0), 0);
        assert!(t.should_trigger(5_000, None, false), "CPU 未测得不门控");
    }

    #[test]
    fn already_running_blocks_reentrancy() {
        let t = IdleTrigger::new(1_000, Some(80.0), 0);
        assert!(!t.should_trigger(5_000, Some(5.0), true));
    }

    #[test]
    fn note_activity_resets_and_is_monotonic() {
        let mut t = IdleTrigger::new(1_000, None, 0);
        t.note_activity(4_000);
        assert_eq!(t.last_activity_ms(), 4_000);
        // 乱序回拨不得把基准往前挪（否则会误判空闲）。
        t.note_activity(2_000);
        assert_eq!(t.last_activity_ms(), 4_000);
        assert!(!t.should_trigger(4_500, None, false));
        assert!(t.should_trigger(5_000, None, false));
    }
}
