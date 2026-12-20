// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../services/app_preferences.dart';
import '../../services/news/news_bank.dart';
import '../../services/news/news_service.dart';
import '../settings/settings_catalog.dart';
import 'news_screen.dart' show newsTopicLabel;

/// Settings > News (never in an App Store build): the tab, Breaking news,
/// the country and region (state, province...), the outlets and the topics.
/// Per viewer.
SettingsCategory newsSettingsCategory(
    AppPreferences prefs, NewsService news, VoidCallback refresh) {
  // The feed list loads once; the page shows again when it's in.
  if (!news.bankLoaded) unawaited(news.loadBank().then((_) => refresh()));
  final p = news.prefs;
  final country = news.country;
  final countries = news.bank.countries.values.toList()
    ..sort((a, b) => a.name.compareTo(b.name));
  final regions = country == null
      ? const <NewsRegion>[]
      : (country.regions.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name)));
  Future<void> save(NewsPrefs next) async {
    await news.setPrefs(next);
    refresh();
  }

  final kids = prefs.storage.activeViewerRestricted;
  return SettingsCategory(
    id: 'news',
    icon: Icons.newspaper,
    title: tr('News'),
    description: tr('Headlines from public news feeds, by country and region.'),
    sections: [
      SettingsSection([
        SettingsToggle(
            id: 'news_tab',
            icon: Icons.newspaper,
            title: tr('News tab'),
            subtitle: kids ? tr('Not on a Kids profile') : null,
            help: tr(
                'Adds a News tab: headlines, summaries and pictures from public news feeds (no full articles). OK on a story shows a code to read it on your phone and the live channels from your playlists that carry it.'),
            value: prefs.showNewsTab,
            onChanged: prefs.setShowNewsTab),
        SettingsToggle(
            id: 'news_breaking',
            icon: Icons.campaign_outlined,
            title: tr('Breaking news'),
            subtitle: kids ? tr('Not on a Kids profile') : null,
            help: tr(
                'While VesperTV is open, a small pop-up at the top left when three or more of your outlets put the same story at the top within half an hour. It never takes the remote.'),
            value: p.breaking,
            onChanged: (v) => unawaited(save(p.copyWith(breaking: v)))),
      ]),
      // Several at once: each brings its national outlets and topic feeds.
      SettingsSection(title: tr('Countries'), [
        for (final c in countries)
          SettingsToggle(
              id: 'news_country_${c.code}',
              icon: Icons.public,
              title: c.name,
              help: tr(
                  'Adds this country\'s national outlets and topic feeds. Pick as many as you like; none picked = this device\'s country.'),
              value: news.isCountryPicked(c),
              onChanged: (v) =>
                  unawaited(news.pickCountry(c, v).then((_) => refresh()))),
      ]),
      // Several at once (owner, 2026-12-15: "I live in Quebec but work in
      // Ontario, I'd like to see both").
      if (country != null && regions.isNotEmpty)
        SettingsSection(
            title: tr('Regions in {country}', {'country': country.name}),
            [
              for (final r in regions)
                SettingsToggle(
                    id: 'news_region_${country.code}_${r.code}',
                    icon: Icons.place_outlined,
                    title: r.name,
                    help: tr(
                        'Adds this state, province or region\'s local news. Pick as many as you like. A region with no outlet of its own reads Google News for that place.'),
                    value: news.isRegionPicked(country, r),
                    onChanged: (v) => unawaited(
                        news.pickRegion(country, r, v).then((_) => refresh()))),
            ]),
      SettingsSection(title: tr('Regions in other countries'), [
        // The ones picked so far: OK takes one off.
        for (final picked in news.pickedRegions())
          if (picked.country.code != country?.code)
            SettingsToggle(
                id: 'news_region_${picked.country.code}_${picked.region.code}',
                icon: Icons.place_outlined,
                title: '${picked.region.name} · ${picked.country.name}',
                value: true,
                onChanged: (v) => unawaited(news
                    .pickRegion(picked.country, picked.region, v)
                    .then((_) => refresh()))),
        SettingsChoice(
            id: 'news_region_other',
            icon: Icons.add_location_alt_outlined,
            title: tr('Add a region from another country'),
            help: tr(
                'For a region across a border: its local news joins your feed, your country stays the main one.'),
            options: [
              for (final c in countries)
                if (c.code != country?.code)
                  for (final r
                      in (c.regions.values.toList()
                        ..sort((a, b) => a.name.compareTo(b.name))))
                    SettingsOption(
                        '${c.code}:${r.code}', '${r.name} · ${c.name}'),
            ],
            selected: '',
            valueText: '',
            onPick: (key) {
              final i = key.indexOf(':');
              final c = news.bank.countries[key.substring(0, i)];
              final r = c?.regions[key.substring(i + 1)];
              if (c == null || r == null) return;
              unawaited(news.pickRegion(c, r, true).then((_) => refresh()));
            }),
      ]),
      SettingsSection(title: tr('Outlets'), [
        for (final o in news.allOutlets())
          SettingsToggle(
              id: 'news_outlet_${o.id}',
              icon: Icons.rss_feed,
              title: o.name,
              value: !p.hiddenOutlets.contains(o.id),
              onChanged: (v) =>
                  unawaited(news.showOutlet(o.id, v).then((_) => refresh()))),
      ]),
      SettingsSection(title: tr('Topics'), [
        for (final t in newsTopics)
          SettingsToggle(
              id: 'news_topic_$t',
              icon: Icons.label_outline,
              title: newsTopicLabel(t),
              value: p.shownTopics.contains(t),
              onChanged: (v) {
                final shown = {...p.shownTopics};
                v ? shown.add(t) : shown.remove(t);
                // At least one chip stays.
                if (shown.isEmpty) return;
                final list = [
                  for (final x in newsTopics)
                    if (shown.contains(x)) x
                ];
                unawaited(save(p.copyWith(
                    topics:
                        list.length == newsTopics.length ? const [] : list)));
              }),
      ]),
    ],
  );
}
