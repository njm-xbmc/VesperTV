// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:flutter/material.dart';

import 'remote_protocol.dart';

/// Vesper Remote's typing (phase 2): the TV's focused text field (every TV
/// field is a [TvTextFieldGate]'s, read-only until OK) as the phone's text
/// box sees it, and the phone's text put into it as if typed there.
class RemoteFields {
  /// The TV field's label for the phone: a TV-only hint in brackets at the
  /// end ("Search everything... (press OK to type)": it names the remote's
  /// OK) is left out; "(optional)" stays.
  static String phoneLabel(String label) =>
      label.replaceFirst(RegExp(r'\s*\([^()]*\bOK\b[^()]*\)\s*$'), '').trim();

  RemoteFields._();

  static ({EditableTextState editable, BuildContext context, String id})?
      _focused() {
    final node = FocusManager.instance.primaryFocus;
    final context = node?.context;
    if (node == null || context == null || !context.mounted) return null;
    final editable = context.findAncestorStateOfType<EditableTextState>();
    if (editable == null || !editable.mounted) return null;
    return (
      editable: editable,
      context: context,
      id: identityHashCode(node).toRadixString(16),
    );
  }

  /// The focused field, or null when focus isn't on one.
  static RemoteField? focused() {
    final f = _focused();
    if (f == null) return null;
    final widget = f.editable.widget;
    final type = widget.keyboardType;
    final kind = widget.obscureText
        ? 'password'
        : type.index == TextInputType.number.index ||
                type.index == TextInputType.phone.index
            ? 'number'
            : type.index == TextInputType.url.index
                ? 'url'
                : type.index == TextInputType.emailAddress.index
                    ? 'email'
                    : 'text';
    final decoration =
        f.context.findAncestorWidgetOfExactType<TextField>()?.decoration;
    return RemoteField(
      id: f.id,
      kind: kind,
      label: phoneLabel(decoration?.labelText ?? decoration?.hintText ?? ''),
      action: (widget.textInputAction ?? TextInputAction.done).name,
      // Never a password's text: the phone shows dots of its own.
      value: kind == 'password' ? '' : f.editable.textEditingValue.text,
    );
  }

  /// Puts [value] in field [field] when it still has focus: the field's
  /// onChanged runs as for its own keyboard (Search searches), the TV's
  /// keyboard doesn't come up. [submit] then presses its action key.
  static bool type(String field, String value, {bool submit = false}) {
    final f = _focused();
    if (f == null || f.id != field) return false;
    final editable = f.editable;
    final widget = editable.widget;
    var text = value.length > kRemoteTextLimit
        ? value.substring(0, kRemoteTextLimit)
        : value;
    // A one-line field never gets a line break.
    if (widget.maxLines == 1) text = text.replaceAll('\n', ' ');
    if (editable.textEditingValue.text != text) {
      editable.userUpdateTextEditingValue(
          TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length)),
          SelectionChangedCause.keyboard);
    }
    if (submit) {
      editable.performAction(widget.textInputAction ?? TextInputAction.done);
    }
    return true;
  }
}
