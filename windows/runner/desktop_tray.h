// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

#ifndef RUNNER_DESKTOP_TRAY_H_
#define RUNNER_DESKTOP_TRAY_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>
#include <optional>
#include <string>

// Posted by a second VesperTV started while this one sits in the notification
// area: show this one instead (main.cpp).
constexpr UINT kVesperShowMessage = WM_APP + 42;

// Held while the tray icon shows: a second launch finds it and hands over.
constexpr const wchar_t kVesperTrayMutex[] = L"Local\\VesperTV-tray";

// V-Musik settings > V-Musik server > Keep running when VesperTV is closed
// (Windows): the notification-area icon and its menu, Start with Windows
// (the per-user Run key, started with --background) and keeping the PC
// awake while an iPhone / Apple TV plays, or a phone's Vesper Remote is
// connected. Channel `vespertv/desktop_tray` (lib/services/desktop_tray.dart);
// the icon's clicks go back to Dart as `open` / `quit`.
class DesktopTray {
 public:
  DesktopTray(flutter::BinaryMessenger* messenger, HWND window,
              bool started_hidden);
  ~DesktopTray();

  // The window's messages: the icon's clicks, a second launch, Explorer
  // starting again. A value = handled.
  std::optional<LRESULT> HandleMessage(UINT message, WPARAM wparam,
                                       LPARAM lparam);

 private:
  void HandleCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  bool AddIcon();
  void RemoveIcon();
  void ShowMenu();
  void ApplyAwake();
  void Send(const char* method);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  HWND window_;
  bool started_hidden_;
  bool shown_ = false;
  bool awake_ = false;
  // A phone's Vesper Remote is connected: the screen stays on too.
  bool screen_on_ = false;
  HANDLE mutex_ = nullptr;
  UINT taskbar_created_ = 0;
  std::wstring tip_ = L"VesperTV";
  std::wstring open_ = L"Open VesperTV";
  std::wstring quit_ = L"Quit";
  std::wstring status_;
};

#endif  // RUNNER_DESKTOP_TRAY_H_
