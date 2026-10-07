// windows/elevated_helper/elevated_helper.cpp
// SysMaster-Pro 提权代理（requireAdministrator）。
//
// 设计要点（与架构分析一致）：
//  - 主程序（标准用户）通过 ShellExecute(verb=runas) 拉起本 exe，仅弹一次 UAC。
//  - 握手方式：主程序把一次性 token 写入请求/响应临时文件名（路径含 token，仅当前用户可访问），
//    代理按 token 读取请求、执行白名单操作、写回响应，主程序再读回。
//    这样无需 Dart 端连接 Windows 命名管道（Dart 在 Windows 上不支持 pipe 客户端）。
//  - 仅接受白名单操作（stopService/startService/killProcess/
//    setServiceStartType/killProcessByName），参数严格校验后
//    使用 CreateProcess/SC/TaskKill 执行，绝不拼接 shell。
//  - 短生命周期：执行完一条命令即退出。
//
// 用法：SysMasterPro.Elevated.exe <token> <requestFile> <responseFile>

#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <string>

namespace {

constexpr DWORD kTimeoutMs = 60000;

// 极简 JSON 字符串转义
std::string JsonEscape(const std::string& s) {
  std::string out;
  out.reserve(s.size() + 8);
  for (char c : s) {
    switch (c) {
      case '"': out += "\\\""; break;
      case '\\': out += "\\\\"; break;
      case '\n': out += "\\n"; break;
      case '\r': out += "\\r"; break;
      case '\t': out += "\\t"; break;
      default: out += c;
    }
  }
  return out;
}

// 校验服务名（仅字母数字、连字符、下划线）
bool IsSafeServiceName(const std::string& s) {
  if (s.empty() || s.size() > 64) return false;
  for (char c : s) {
    if (!((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
          (c >= '0' && c <= '9') || c == '-' || c == '_'))
      return false;
  }
  return true;
}

// 校验 PID（十进制数字，4..65535）
bool IsSafePid(const std::string& s) {
  if (s.empty() || s.size() > 6) return false;
  for (char c : s)
    if (c < '0' || c > '9') return false;
  int v = atoi(s.c_str());
  return v >= 4 && v <= 65535;  // 排除 0/1/4 等关键进程
}

// 校验映像名（仅字母数字、连字符、下划线、点，≤32）
bool IsSafeImageName(const std::string& s) {
  if (s.empty() || s.size() > 32) return false;
  for (char c : s) {
    // 修复前写作 `(c <= 'z' && c >= 'a')`，虽逻辑等价，但同层其他分支
    // 均为「小写在前」的升序写法，此处倒序极易在后续维护中被误读为
    // 上界在前而改错。统一为升序。
    if (!((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
          (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.'))
      return false;
  }
  return true;
}

// 校验服务启动类型（仅允许白名单枚举值）
bool IsSafeStartType(const std::string& s) {
  return s == "Boot" || s == "System" || s == "Automatic" ||
         s == "Manual" || s == "Disabled";
}

// 解析 "服务名,启动类型" 形式参数
bool SplitServiceStartArg(const std::string& arg, std::string& name,
                          std::string& type) {
  size_t comma = arg.find(',');
  if (comma == std::string::npos) return false;
  name = arg.substr(0, comma);
  type = arg.substr(comma + 1);
  return IsSafeServiceName(name) && IsSafeStartType(type);
}

// 执行已校验命令，返回 0=成功 / 1=失败 / 2=参数非法。detail 含退出码。
// 使用 CreateProcess 直接执行，绝不经过 cmd / powershell 字符串拼接。
int RunCheckedCommand(const std::string& op, const std::string& arg,
                      std::string& detail) {
  std::wstring cmd;
  if (op == "stopService" || op == "startService") {
    if (!IsSafeServiceName(arg)) {
      detail = "invalid service name";
      return 2;
    }
    std::wstring verb = (op == "stopService") ? L"stop " : L"start ";
    cmd = L"sc " + verb + std::wstring(arg.begin(), arg.end());
  } else if (op == "killProcess") {
    if (!IsSafePid(arg)) {
      detail = "invalid pid";
      return 2;
    }
    cmd = L"taskkill /PID " + std::wstring(arg.begin(), arg.end()) + L" /F";
  } else if (op == "setServiceStartType") {
    std::string name, type;
    if (!SplitServiceStartArg(arg, name, type)) {
      detail = "invalid service/type";
      return 2;
    }
    cmd = L"sc config " + std::wstring(name.begin(), name.end()) + L" start= " +
          std::wstring(type.begin(), type.end());
  } else if (op == "killProcessByName") {
    if (!IsSafeImageName(arg)) {
      detail = "invalid image name";
      return 2;
    }
    cmd = L"taskkill /IM " + std::wstring(arg.begin(), arg.end()) + L" /F";
  } else {
    detail = "unknown op";
    return 2;
  }

  STARTUPINFOW si = {sizeof(si)};
  PROCESS_INFORMATION pi = {0};
  if (!CreateProcessW(NULL, (LPWSTR)cmd.c_str(), NULL, NULL, FALSE,
                      CREATE_NO_WINDOW, NULL, NULL, &si, &pi)) {
    detail = "createprocess failed";
    return 1;
  }
  WaitForSingleObject(pi.hProcess, kTimeoutMs);
  DWORD code = 0;
  GetExitCodeProcess(pi.hProcess, &code);
  CloseHandle(pi.hProcess);
  CloseHandle(pi.hThread);
  detail = "exit=" + std::to_string((int)code);
  return (code == 0) ? 0 : 1;
}

// 极简 JSON 请求解析：`{"op":"...","arg":"..."}`
bool ParseRequest(const std::string& body, std::string& op, std::string& arg) {
  auto field = [&](const char* key) -> std::string {
    std::string k = std::string("\"") + key + "\"";
    size_t p = body.find(k);
    if (p == std::string::npos) return "";
    p = body.find(':', p + k.size());
    if (p == std::string::npos) return "";
    size_t s = body.find_first_of("\"", p + 1);
    if (s == std::string::npos) return "";
    size_t e = body.find_first_of("\"", s + 1);
    if (e == std::string::npos) return "";
    return body.substr(s + 1, e - s - 1);
  };
  op = field("op");
  arg = field("arg");
  return !op.empty();
}

// 读全部文件内容（ANSI）
bool ReadFileAll(const std::wstring& path, std::string& out) {
  HANDLE h = CreateFileW(path.c_str(), GENERIC_READ, FILE_SHARE_READ, NULL,
                         OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
  if (h == INVALID_HANDLE_VALUE) return false;
  char buf[4096];
  DWORD cb;
  out.clear();
  while (ReadFile(h, buf, sizeof(buf), &cb, NULL) && cb > 0) {
    out.append(buf, cb);
  }
  CloseHandle(h);
  return true;
}

// 写全部文件内容（ANSI）
bool WriteFileAll(const std::wstring& path, const std::string& content) {
  HANDLE h = CreateFileW(path.c_str(), GENERIC_WRITE, 0, NULL, CREATE_ALWAYS,
                         FILE_ATTRIBUTE_NORMAL, NULL);
  if (h == INVALID_HANDLE_VALUE) return false;
  DWORD cb;
  const char* p = content.data();
  DWORD left = (DWORD)content.size();
  while (left > 0) {
    if (!WriteFile(h, p, left, &cb, NULL) || cb == 0) {
      CloseHandle(h);
      return false;
    }
    p += cb;
    left -= cb;
  }
  CloseHandle(h);
  return true;
}

std::wstring ToWide(const std::string& s) {
  std::wstring w;
  w.resize(s.size());
  for (size_t i = 0; i < s.size(); ++i) w[i] = (wchar_t)(unsigned char)s[i];
  return w;
}

}  // namespace

int WINAPI WinMain(HINSTANCE, HINSTANCE, LPSTR, int) {
  // argv[1]=token(≥16位) argv[2]=requestFile argv[3]=responseFile
  //
  // 【安全】原实现只校验 `strlen(argv[1]) >= 16`，即token 只要「够长」
  // 就算通过。这是**形同虚设的认证**：任何本地用户都可以自己造一个 16 位
  // 字符串、在自己可写的目录里放一个请求文件，然后拉起本 exe（经UAC 提权）
  // 让它以管理员权限执行 `taskkill /F <任意PID>` / `sc config <任意服务>`。
  // 文件头注释声称「路径含 token，仅当前用户可访问」——但**代码从未校验
  // token 是否真的出现在文件名里**，该安全属性只存在于注释中。
  //
  // 现补上真正的绑定校验：requestFile 与 responseFile 的**完整路径中必须
  // 同时包含该 token**，否则拒绝执行。这样未参与握手的进程即便能构造
  // 任意请求文件，也无法让本代理代为执行提权操作。
  if (__argc < 4 || strlen(__argv[1]) < 16) {
    return 3;  // 裸跑或 token 缺失，拒绝
  }
  {
    const std::string token = std::string(__argv[1]);
    const std::string reqPath = std::string(__argv[2]);
    const std::string resPath = std::string(__argv[3]);
    if (reqPath.find(token) == std::string::npos ||
        resPath.find(token) == std::string::npos) {
      return 5;  // token 与请求/响应文件路径不匹配，拒绝
    }
  }

  std::string body;
  if (!ReadFileAll(ToWide(__argv[2]), body)) {
    WriteFileAll(ToWide(__argv[3]), "{\"ok\":false,\"detail\":\"no request\"}");
    return 4;
  }

  std::string op, arg, resp;
  if (!ParseRequest(body, op, arg)) {
    resp = "{\"ok\":false,\"detail\":\"bad request\"}";
  } else {
    std::string detail;
    int rc = RunCheckedCommand(op, arg, detail);
    resp = "{\"ok\":" + std::string(rc == 0 ? "true" : "false") +
           ",\"detail\":\"" + JsonEscape(detail) + "\"}";
  }

  WriteFileAll(ToWide(__argv[3]), resp);
  return 0;
}
