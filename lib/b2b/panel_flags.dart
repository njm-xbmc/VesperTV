// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
//
// B2B VESPER TV: switches the panel sets for every viewer, read
// synchronously by StorageService (no import of the panel itself).

class B2BPanelFlags {
  B2BPanelFlags._();

  static const kHideOnDemand = 'b2b_hide_on_demand';

  /// VESPER TV app page > On Demand: the provider's Movies / TV Shows (the
  /// On Demand tab) are hidden for everyone.
  static bool hideOnDemand = false;
}
