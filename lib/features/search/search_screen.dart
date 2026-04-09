import 'dart:async';

import 'package:flutter/material.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models.dart';
import '../../data/repository_provider.dart';
import '../../widgets/language_menu_button.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  List<Visitor> _results = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final q = value.trim();
      setState(() => _query = q);
      if (q.isEmpty) {
        setState(() {
          _results = [];
          _loading = false;
        });
        return;
      }
      setState(() => _loading = true);
      final repo = ref.read(visitorRepositoryProvider);
      final list = await repo.searchVisitors(q);
      if (!mounted) return;
      setState(() {
        _results = list;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(l10n.homeVisitorSearch),
        actions: const [LanguageMenuButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                        },
                      )
                    : null,
              ),
              autofocus: true,
              onChanged: _onQueryChanged,
            ),
            const SizedBox(height: 12),
            if (_query.isNotEmpty)
              TextButton.icon(
                onPressed: () => context.push('/register?q=${Uri.encodeComponent(_query)}'),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(l10n.addNewVisitor),
              ),
            const SizedBox(height: 8),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: _query.isEmpty
                  ? Center(
                      child: Text(
                        l10n.searchHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    )
                  : _results.isEmpty && !_loading
                      ? Center(child: Text(l10n.noResults))
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final v = _results[index];
                            return ListTile(
                              title: Text(v.name),
                              subtitle: Text(
                                '${v.place}${v.mobile != null ? ' · ${v.mobile}' : ''}',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push('/visitor/${v.id}'),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
