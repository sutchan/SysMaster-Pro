# windows/elevated_helper/CMakeLists.txt
# 提权代理 SysMasterPro.Elevated.exe（requireAdministrator）。
# 由主程序以 runas 拉起，仅用于执行白名单内的高权限系统操作。

project(elevated_helper LANGUAGES CXX)

add_executable(SysMasterPro.Elevated WIN32
  "elevated_helper.cpp"
  "elevated_helper.manifest"
)

apply_standard_settings(SysMasterPro.Elevated)

target_compile_definitions(SysMasterPro.Elevated PRIVATE "NOMINMAX")

# 关闭 /WX 以避免第三方 SDK 告警阻断（与主 runner 区分）
target_compile_options(SysMasterPro.Elevated PRIVATE /W3)

# 启用 UAC 清单中的 requireAdministrator
set_target_properties(SysMasterPro.Elevated PROPERTIES
  LINK_FLAGS "/MANIFESTUAC:\"level='requireAdministrator' uiAccess='false'\""
)

# 与主程序一同安装到可执行目录，便于主程序按相对路径定位。
install(TARGETS SysMasterPro.Elevated RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)
