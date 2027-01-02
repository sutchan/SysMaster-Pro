//! 服务启动类型修改；仅限提权白名单入口调用。

#[cfg(feature = "native")]
use windows::Win32::System::Services::{
    ChangeServiceConfigW, CloseServiceHandle, OpenSCManagerW, OpenServiceW, ENUM_SERVICE_TYPE,
    SC_MANAGER_CONNECT, SERVICE_AUTO_START, SERVICE_CHANGE_CONFIG, SERVICE_DISABLED, SERVICE_ERROR,
    SERVICE_NO_CHANGE,
};

/// `enabled` 为 true 时自动启动，否则禁用。名称由上层白名单校验。
#[cfg(feature = "native")]
pub fn set_start(name: &str, enabled: bool) -> Result<(), String> {
    use windows::core::PCWSTR;

    fn wide(s: &str) -> Vec<u16> {
        s.encode_utf16().chain(Some(0)).collect()
    }
    let name = wide(name);
    unsafe {
        let manager = OpenSCManagerW(PCWSTR::null(), PCWSTR::null(), SC_MANAGER_CONNECT)
            .map_err(|e| format!("打开服务管理器失败：{e}"))?;
        let service = match OpenServiceW(manager, PCWSTR(name.as_ptr()), SERVICE_CHANGE_CONFIG) {
            Ok(handle) => handle,
            Err(e) => {
                let _ = CloseServiceHandle(manager);
                return Err(format!("打开服务失败：{e}"));
            }
        };
        // windows-rs 0.62：类型 / 错误控制均为 newtype，`SERVICE_NO_CHANGE` 为裸 u32。
        let start = if enabled {
            SERVICE_AUTO_START
        } else {
            SERVICE_DISABLED
        };
        let result = ChangeServiceConfigW(
            service,
            ENUM_SERVICE_TYPE(SERVICE_NO_CHANGE),
            start,
            SERVICE_ERROR(SERVICE_NO_CHANGE),
            PCWSTR::null(),
            PCWSTR::null(),
            None,
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
        );
        let _ = CloseServiceHandle(service);
        let _ = CloseServiceHandle(manager);
        result.map_err(|e| format!("修改服务启动类型失败：{e}"))
    }
}

#[cfg(not(feature = "native"))]
pub fn set_start(_name: &str, _enabled: bool) -> Result<(), String> {
    Err("native 服务操作未启用".into())
}

// 仅覆盖「服务不存在」的 fail-closed 路径：真实改服务启动类型需提权，绝不能出现在单测里。
#[cfg(all(test, feature = "native"))]
mod tests {
    use super::set_start;

    const ABSENT: &str = "SysMasterNoSuchService-9f3c";

    #[test]
    fn rejects_absent_service_without_changing_anything() {
        let e = set_start(ABSENT, true).unwrap_err();
        assert!(e.contains("打开服务失败"), "实际：{e}");
        let e = set_start(ABSENT, false).unwrap_err();
        assert!(e.contains("打开服务失败"), "实际：{e}");
    }
}
