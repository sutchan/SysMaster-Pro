//! 服务源自启项单测：只读枚举 + 写回失败路径（真实改 HKLM 需提权，不入单测）。

use super::{service_items, toggle_service_item};

#[test]
fn enumerates_real_services_with_consistent_flags() {
    let items = service_items();
    assert!(!items.is_empty(), "系统至少应有若干服务");
    for it in &items {
        assert_eq!(it.item_type, "service");
        assert_eq!(it.id, format!("svc:{}", it.name));
        assert!(it.boot_delay_seconds.abs() < f64::EPSILON);
        // Start=2 与「高影响」必须同时成立或同时不成立。
        assert_eq!(it.is_enabled, it.impact == "高");
        if it.is_enabled {
            assert_eq!(it.impact, "高");
        }
    }
    assert!(items.iter().any(|i| i.is_enabled), "应有开机自启服务");
}

#[test]
fn toggling_absent_service_fails_closed() {
    let e = toggle_service_item("SysMasterNoSuchService-9f3c", true).unwrap_err();
    assert!(!e.is_empty(), "必须给出失败原因");
    assert!(toggle_service_item("SysMasterNoSuchService-9f3c", false).is_err());
}
