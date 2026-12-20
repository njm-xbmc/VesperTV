// The Sync page's rows are Settings' compact rows (SettingRow); its own
// pages and confirmations keep TvMenuTile. These find either by title text.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/widgets/setting_row.dart';
import 'package:nox_iptv/widgets/tv_menu_tile.dart';

/// Every Sync row (either kind) showing [text].
Finder syncRow(String text) => find.ancestor(
    of: find.text(text),
    matching:
        find.byWidgetPredicate((w) => w is TvMenuTile || w is SettingRow));

/// The focus node of the last Sync row showing [text].
FocusNode syncRowNode(WidgetTester tester, String text, {bool first = false}) {
  final f = syncRow(text);
  final w = tester.widget(first ? f.first : f.last);
  return w is TvMenuTile ? w.focusNode! : (w as SettingRow).focusNode!;
}

/// A Sync row whose [focusNode] the test reads.
class SyncRowView {
  SyncRowView(this.focusNode, this.onTap);
  final FocusNode? focusNode;
  final VoidCallback onTap;
}

/// [syncRowNode] and the row's tap.
SyncRowView syncRowView(WidgetTester tester, String text) {
  final w = tester.widget(syncRow(text).last);
  return w is TvMenuTile
      ? SyncRowView(w.focusNode, w.onTap)
      : SyncRowView((w as SettingRow).focusNode, w.onTap!);
}
