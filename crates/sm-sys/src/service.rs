//! 服务启动类型修改；仅限提权白名单入口调用。

#[cfg(feature = "native")]
use windows::Win32::Foundation::{CloseHandle, HANDLE};
#[cfg(feature = "native")]
use windows::Win32::Security::SC_HANDLE;
#[cfg(feature = "native")]
use windows::Win32::System::Services::{
    ChangeServiceConfigW, OpenSCManagerW, OpenServiceW, SC_MANAGER_CONNECT, SERVICE_CHANGE_CONFIG,
    SERVICE_NO_CHANGE, SERVICE_START_AUTO, SERVICE_START_DISABLED,
};

/// `enabled` 为 true 时自动启动，否则禁用。名称由上层白名单校验。
#[cfg(feature = "native")]
pub fn set_start(name: &str, enabled: bool) -> Result<(), String> {
    use windows::core::PCWSTR;

    fn wide(s: &str) -> Vec<u16> {
        s.encode_utf16().chain(Some(0)).collect()
    }
    let name = wide(name);
    let database = [0u16];
    unsafe {
        let manager: SC_HANDLE = OpenSCManagerW(
            PCWSTR::null(),
            PCWSTR(database.as_ptr()),
            SC_MANAGER_CONNECT,
        )
        .map_err(|e| format!("打开服务管理器失败：{e}"))?;
        let service = match OpenServiceW(manager, PCWSTR(name.as_ptr()), SERVICE_CHANGE_CONFIG) {
            Ok(handle) => handle,
            Err(e) => {
                let _ = CloseHandle(HANDLE(manager.0));
                return Err(format!("打开服务失败：{e}"));
            }
        };
        let start = if enabled {
            SERVICE_START_AUTO
        } else {
            SERVICE_START_DISABLED
        };
        let result = ChangeServiceConfigW(
            service,
            SERVICE_NO_CHANGE,
            start,
            SERVICE_NO_CHANGE,
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
            PCWSTR::null(),
        );
        let _ = CloseHandle(HANDLE(service.0));
        let _ = CloseHandle(HANDLE(manager.0));
        result
            .map(|_| ())
            .map_err(|e| format!("修改服务启动类型失败：{e}"))
    }
}

#[cfg(not(feature = "native"))]
pub fn set_start(_name: &str, _enabled: bool) -> Result<(), String> {
    Err("native 服务操作未启用".into())
}
