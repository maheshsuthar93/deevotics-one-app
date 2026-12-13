import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/network/interceptors/auth_interceptor.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';

import '../../data/data_sources/remote/platform_api.dart';

class PlatformRecordsPage extends StatefulWidget {
  const PlatformRecordsPage({super.key, required this.path});
  final String path;

  @override
  State<PlatformRecordsPage> createState() => _PlatformRecordsPageState();
}

class _PlatformRecordsPageState extends State<PlatformRecordsPage> {
  late var _result = sl<PlatformApi>().records(widget.path, 1);

  void _load(int page) =>
      setState(() => _result = sl<PlatformApi>().records(widget.path, page));

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _result,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (!snapshot.hasData) {
        return const Center(child: Text('Unable to load records.'));
      }
      return snapshot.data!.match(
        (failure) => Center(child: Text(failure.message)),
        (response) {
          final rows = response.data ?? [];
          final meta = response.pagination;
          if (rows.isEmpty) {
            return const Center(child: Text('No records found.'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, index) {
                    final row = rows[index];
                    return ListTile(
                      leading: const Icon(Icons.factory_outlined),
                      title: Text(row['name']),
                      subtitle: Text(
                        [
                          row['code'],
                          row['city'],
                          row['state'],
                        ].whereType<String>().join(' · '),
                      ),
                      trailing: Text(row['isActive'] ? 'Active' : 'Inactive'),
                    );
                  },
                ),
              ),
              if (meta != null && meta.totalPages > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Previous page',
                      onPressed: meta.page > 1
                          ? () => _load(meta.page - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('${meta.page} / ${meta.totalPages}'),
                    IconButton(
                      tooltip: 'Next page',
                      onPressed: meta.page < meta.totalPages
                          ? () => _load(meta.page + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
            ],
          );
        },
      );
    },
  );
}

class PlatformSettingsPage extends StatefulWidget {
  const PlatformSettingsPage({super.key});
  @override
  State<PlatformSettingsPage> createState() => _PlatformSettingsPageState();
}

class _PlatformSettingsPageState extends State<PlatformSettingsPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_current.text.isEmpty ||
        _next.text.length < 12 ||
        _next.text.length > 100 ||
        _next.text != _confirm.text) {
      showApiErrorFeedback(
        'Enter your current password and confirm a new password of 12–100 characters.',
      );
      return;
    }
    setState(() => _busy = true);
    final result = await sl<PlatformApi>().changePassword(
      _current.text,
      _next.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.isRight()) {
      await sl<AuthInterceptor>().clearToken(platform: true);
      router.go('/login?mode=platform');
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormFieldWidget(
              controller: _current,
              labelText: 'Current password',
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextFormFieldWidget(
              controller: _next,
              labelText: 'New password (12–100 characters)',
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextFormFieldWidget(
              controller: _confirm,
              labelText: 'Confirm new password',
              obscureText: true,
            ),
            const SizedBox(height: 16),
            ButtonWidget.primary(
              label: 'Change password and sign out',
              onPressed: _busy ? null : _save,
            ),
            const SizedBox(height: 24),
            const SelectableText(AppBrand.about),
          ],
        ),
      ),
    ),
  );
}
