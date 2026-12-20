// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

#include "desktop_tray.h"

#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include "resource.h"

namespace {

constexpr UINT kTrayMessage = WM_APP + 41;
constexpr UINT kTrayId = 1;
constexpr UINT kMenuOpen = 1;
constexpr UINT kMenuQuit = 2;

constexpr const wchar_t kRunKey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
constexpr const wchar_t kRunValue[] = L"VesperTV";

std::wstring Wide(const std::string& text) {
  if (text.empty()) return std::wstring();
  const int size = ::MultiByteToWideChar(CP_UTF8, 0, text.data(),
                                         static_cast<int>(text.size()),
                                         nullptr, 0);
  std::wstring out(size, L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                        out.data(), size);
  return out;
}

const std::string* Text(const flutter::EncodableMap& args, const char* key) {
  const auto it = args.find(flutter::EncodableValue(key));
  if (it == args.end()) return nullptr;
  return std::get_if<std::string>(&it->second);
}

// The command the Run key starts: this exe, hidden in the notification area.
std::wstring RunCommand() {
  wchar_t path[MAX_PATH * 4];
  const DWORD length = ::GetModuleFileNameW(nullptr, path, MAX_PATH * 4);
  return L"\"" + std::wstring(path, length) + L"\" --background";
}

bool StartsWithWindows() {
  wchar_t value[MAX_PATH * 4 + 32];
  DWORD size = sizeof(value);
  if (::RegGetValueW(HKEY_CURRENT_USER, kRunKey, kRunValue, RRF_RT_REG_SZ,
                     nullptr, value, &size) != ERROR_SUCCESS) {
    return false;
  }
  // Another copy of VesperTV (an older folder) doesn't count: this one
  // writes its own path.
  return _wcsicmp(value, RunCommand().c_str()) == 0;
}

bool SetStartsWithWindows(bool on) {
  if (!on) {
    const LSTATUS status =
        ::RegDeleteKeyValueW(HKEY_CURRENT_USER, kRunKey, kRunValue);
    return status == ERROR_SUCCESS || status == ERROR_FILE_NOT_FOUND;
  }
  const std::wstring command = RunCommand();
  return ::RegSetKeyValueW(
             HKEY_CURRENT_USER, kRunKey, kRunValue, REG_SZ, command.c_str(),
             static_cast<DWORD>((command.size() + 1) * sizeof(wchar_t))) ==
         ERROR_SUCCESS;
}

}  // namespace

DesktopTray::DesktopTray(flutter::BinaryMessenger* messenger, HWND window,
                         bool started_hidden)
    : window_(window), started_hidden_(started_hidden) {
  taskbar_created_ = ::RegisterWindowMessageW(L"TaskbarCreated");
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "vespertv/desktop_tray",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    HandleCall(call, std::move(result));
  });
}

DesktopTray::~DesktopTray() {
  RemoveIcon();
  if (awake_ || screen_on_) ::SetThreadExecutionState(ES_CONTINUOUS);
}

// The server's request keeps the system up (the screen still turns off); a
// remote's keeps the screen on too.
void DesktopTray::ApplyAwake() {
  EXECUTION_STATE state = ES_CONTINUOUS;
  if (awake_) state |= ES_SYSTEM_REQUIRED;
  if (screen_on_) state |= ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED;
  ::SetThreadExecutionState(state);
}

void DesktopTray::HandleCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method = call.method_name();
  const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
  if (method == "show") {
    if (args != nullptr) {
      if (const auto* v = Text(*args, "tip")) tip_ = Wide(*v);
      if (const auto* v = Text(*args, "open")) open_ = Wide(*v);
      if (const auto* v = Text(*args, "quit")) quit_ = Wide(*v);
      if (const auto* v = Text(*args, "status")) status_ = Wide(*v);
    }
    result->Success(flutter::EncodableValue(AddIcon()));
  } else if (method == "hide") {
    RemoveIcon();
    result->Success();
  } else if (method == "keepAwake") {
    const auto* on = std::get_if<bool>(call.arguments());
    awake_ = on != nullptr && *on;
    ApplyAwake();
    result->Success();
  } else if (method == "keepScreenOn") {
    const auto* on = std::get_if<bool>(call.arguments());
    screen_on_ = on != nullptr && *on;
    ApplyAwake();
    result->Success();
  } else if (method == "startsWithWindows") {
    result->Success(flutter::EncodableValue(StartsWithWindows()));
  } else if (method == "setStartsWithWindows") {
    const auto* on = std::get_if<bool>(call.arguments());
    result->Success(
        flutter::EncodableValue(SetStartsWithWindows(on != nullptr && *on)));
  } else if (method == "startedHidden") {
    result->Success(flutter::EncodableValue(started_hidden_));
  } else {
    result->NotImplemented();
  }
}

bool DesktopTray::AddIcon() {
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = kTrayId;
  data.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP | NIF_SHOWTIP;
  data.uCallbackMessage = kTrayMessage;
  data.hIcon = static_cast<HICON>(::LoadImageW(
      ::GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON), IMAGE_ICON,
      ::GetSystemMetrics(SM_CXSMICON), ::GetSystemMetrics(SM_CYSMICON), 0));
  const std::wstring tip = status_.empty() ? tip_ : tip_ + L"\n" + status_;
  wcsncpy_s(data.szTip, tip.c_str(), _TRUNCATE);
  bool ok;
  if (shown_) {
    ok = ::Shell_NotifyIconW(NIM_MODIFY, &data) != FALSE;
  } else {
    ok = ::Shell_NotifyIconW(NIM_ADD, &data) != FALSE;
    if (ok) {
      data.uVersion = NOTIFYICON_VERSION_4;
      ::Shell_NotifyIconW(NIM_SETVERSION, &data);
    }
  }
  if (data.hIcon != nullptr) ::DestroyIcon(data.hIcon);
  if (ok && !shown_) {
    shown_ = true;
    if (mutex_ == nullptr) mutex_ = ::CreateMutexW(nullptr, FALSE, kVesperTrayMutex);
  }
  return ok;
}

void DesktopTray::RemoveIcon() {
  if (shown_) {
    NOTIFYICONDATAW data{};
    data.cbSize = sizeof(data);
    data.hWnd = window_;
    data.uID = kTrayId;
    ::Shell_NotifyIconW(NIM_DELETE, &data);
    shown_ = false;
  }
  if (mutex_ != nullptr) {
    ::CloseHandle(mutex_);
    mutex_ = nullptr;
  }
}

void DesktopTray::ShowMenu() {
  HMENU menu = ::CreatePopupMenu();
  if (menu == nullptr) return;
  if (!status_.empty()) {
    ::AppendMenuW(menu, MF_STRING | MF_GRAYED, 0, status_.c_str());
    ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  }
  ::AppendMenuW(menu, MF_STRING, kMenuOpen, open_.c_str());
  ::AppendMenuW(menu, MF_STRING, kMenuQuit, quit_.c_str());
  ::SetMenuDefaultItem(menu, kMenuOpen, FALSE);
  POINT point;
  ::GetCursorPos(&point);
  // Without this the menu doesn't close when clicking elsewhere.
  ::SetForegroundWindow(window_);
  const UINT picked = ::TrackPopupMenu(
      menu, TPM_RETURNCMD | TPM_NONOTIFY | TPM_RIGHTBUTTON, point.x, point.y,
      0, window_, nullptr);
  ::PostMessageW(window_, WM_NULL, 0, 0);
  ::DestroyMenu(menu);
  if (picked == kMenuOpen) Send("open");
  if (picked == kMenuQuit) Send("quit");
}

void DesktopTray::Send(const char* method) {
  channel_->InvokeMethod(method, nullptr);
}

std::optional<LRESULT> DesktopTray::HandleMessage(UINT message, WPARAM wparam,
                                                  LPARAM lparam) {
  if (message == kTrayMessage) {
    // NOTIFYICON_VERSION_4: the event is in the low word.
    switch (LOWORD(lparam)) {
      case WM_LBUTTONUP:
      case NIN_SELECT:
      case NIN_KEYSELECT:
        Send("open");
        break;
      case WM_RBUTTONUP:
      case WM_CONTEXTMENU:
        ShowMenu();
        break;
    }
    return 0;
  }
  if (message == kVesperShowMessage) {
    Send("open");
    return 0;
  }
  if (taskbar_created_ != 0 && message == taskbar_created_ && shown_) {
    // Explorer started again: its notification area forgot the icon.
    shown_ = false;
    AddIcon();
    return 0;
  }
  return std::nullopt;
}
