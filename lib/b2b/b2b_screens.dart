// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
//
// B2B VESPER TV: the panel sign-in screen and the "account ended / blocked"
// screen. Both are whole pages shown before the app (like the welcome screen).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/app_preferences.dart';
import '../utils/tv_theme.dart';
import '../widgets/mode_button.dart';
import '../widgets/tv_text_field_gate.dart';
import 'b2b_panel.dart';

Widget _standalone(BuildContext context, Widget page) {
  final palette = context.watch<AppPreferences>().palette;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: buildPaletteColorScheme(palette, Brightness.dark),
      useMaterial3: true,
    ),
    home: page,
  );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.brand});
  final B2BBrand brand;

  @override
  Widget build(BuildContext context) {
    const fallback = Image(
      image: AssetImage('assets/icon/icon_flat.png'),
      width: 96,
      height: 96,
      excludeFromSemantics: true,
    );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: brand.logo.isEmpty
            ? fallback
            : Image.network(brand.logo,
                height: 96,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => fallback),
      ),
      const SizedBox(height: 16),
      Text(
        brand.name.isNotEmpty ? brand.name : 'B2B VESPER TV',
        style: const TextStyle(
            color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    ]);
  }
}

/// Username + password, checked by the panel. [onSignedIn] gets the panel's
/// answer (server, branding, account).
class B2BSignInScreen extends StatefulWidget {
  const B2BSignInScreen({super.key, required this.onSignedIn, this.notice = ''});
  final void Function(Map<String, dynamic> data) onSignedIn;

  /// Why the viewer is here again ("This device was signed out ...").
  final String notice;

  @override
  State<B2BSignInScreen> createState() => _B2BSignInScreenState();
}

class _B2BSignInScreenState extends State<B2BSignInScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _userFocus = FocusNode(debugLabel: 'b2b-user');
  final _passFocus = FocusNode(debugLabel: 'b2b-pass');
  final _signInFocus = FocusNode(debugLabel: 'b2b-sign-in');
  bool _showPass = false;
  bool _busy = false;
  String _error = '';
  B2BBrand _brand = B2BPanel.instance.brand;
  List<({int id, String name})> _servers = const [];
  int? _server;

  @override
  void initState() {
    super.initState();
    _user.text = B2BPanel.instance.user;
    B2BPanel.instance.preSignIn().then((r) {
      if (!mounted) return;
      setState(() {
        _brand = r.brand;
        _servers = r.servers;
        if (_servers.isNotEmpty) _server ??= _servers.first.id;
      });
    });
  }

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    _signInFocus.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final user = _user.text.trim();
    final pass = _pass.text.trim();
    if (user.isEmpty || pass.isEmpty) {
      setState(() => _error = tr('Enter your username and password.'));
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    final r = await B2BPanel.instance
        .signIn(user, pass, serverId: _servers.isEmpty ? null : _server);
    if (!mounted) return;
    if (!r.ok) {
      setState(() {
        _busy = false;
        _error = r.message;
      });
      return;
    }
    widget.onSignedIn(r.data);
  }

  Widget _field(TextEditingController c, FocusNode focus, String label,
      {bool password = false, required VoidCallback onDone}) {
    return TvTextFieldGate(
      focusNode: focus,
      builder: (context, readOnly) => TextField(
        controller: c,
        focusNode: focus,
        readOnly: readOnly,
        obscureText: password && !_showPass,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction:
            password ? TextInputAction.done : TextInputAction.next,
        onSubmitted: (_) => onDone(),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
              child: Center(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BrandHeader(brand: _brand),
                      const SizedBox(height: 8),
                      Text(tr('Sign in to start watching.'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70)),
                      if (widget.notice.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(widget.notice,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.amberAccent)),
                      ],
                      const SizedBox(height: 24),
                      _field(_user, _userFocus, tr('Username'),
                          onDone: () => _passFocus.requestFocus()),
                      const SizedBox(height: 16),
                      _field(_pass, _passFocus, tr('Password'),
                          password: true,
                          onDone: () => _signInFocus.requestFocus()),
                      CheckboxListTile(
                        value: _showPass,
                        onChanged: (v) => setState(() => _showPass = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text(tr('Show password')),
                      ),
                      if (_servers.length > 1) ...[
                        const SizedBox(height: 4),
                        Text(tr('Server'),
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final s in _servers)
                            ModeButton(
                              label: s.name,
                              selected: s.id == _server,
                              onTap: () => setState(() => _server = s.id),
                            ),
                        ]),
                      ],
                      const SizedBox(height: 16),
                      if (_error.isNotEmpty) ...[
                        Text(_error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent)),
                        const SizedBox(height: 12),
                      ],
                      ModeButton(
                        label: _busy ? tr('Signing in…') : tr('Sign in'),
                        selected: false,
                        focusNode: _signInFocus,
                        onTap: _signIn,
                      ),
                      if (_brand.support.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(_brand.support,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white54)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return _standalone(context, page);
  }
}

/// The account has ended or this device is blocked: nothing plays until the
/// panel says otherwise.
class B2BLockedScreen extends StatefulWidget {
  const B2BLockedScreen({
    super.key,
    required this.check,
    required this.onRetry,
    required this.onSignOut,
  });
  final B2BCheck check;
  final Future<void> Function() onRetry;
  final VoidCallback onSignOut;

  @override
  State<B2BLockedScreen> createState() => _B2BLockedScreenState();
}

class _B2BLockedScreenState extends State<B2BLockedScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.check;
    final blocked = c.state == B2BState.blocked;
    final title = c.title.isNotEmpty
        ? c.title
        : blocked
            ? tr('Device blocked')
            : tr('Subscription expired');
    final brand = B2BPanel.instance.brand;
    final support = c.support.isNotEmpty ? c.support : brand.support;
    final page = Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _BrandHeader(brand: brand),
                  const SizedBox(height: 24),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (c.message.isNotEmpty)
                    Text(c.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70)),
                  if (support.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(support,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white54)),
                  ],
                  const SizedBox(height: 28),
                  ModeButton(
                    label: _busy ? tr('Checking…') : tr('Try again'),
                    selected: false,
                    autofocus: true,
                    onTap: () async {
                      if (_busy) return;
                      setState(() => _busy = true);
                      await widget.onRetry();
                      if (mounted) setState(() => _busy = false);
                    },
                  ),
                  if (!blocked) ...[
                    const SizedBox(height: 12),
                    ModeButton(
                      label: tr('Sign in with another account'),
                      selected: false,
                      onTap: widget.onSignOut,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return _standalone(context, page);
  }
}
