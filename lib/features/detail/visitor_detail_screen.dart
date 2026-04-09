import 'package:flutter/material.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models.dart';
import '../../data/repository_provider.dart';
import '../../widgets/language_menu_button.dart';

class VisitorDetailScreen extends ConsumerStatefulWidget {
  const VisitorDetailScreen({super.key, required this.visitorId});

  final int visitorId;

  @override
  ConsumerState<VisitorDetailScreen> createState() =>
      _VisitorDetailScreenState();
}

class _VisitorDetailScreenState extends ConsumerState<VisitorDetailScreen> {
  Visitor? _visitor;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final v =
          await ref.read(visitorRepositoryProvider).getVisitor(widget.visitorId);
      if (!mounted) return;
      setState(() {
        _visitor = v;
        _loading = false;
        if (v == null) _error = 'Not found';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _quickIncrement() async {
    await ref.read(visitorRepositoryProvider).incrementQuickVisit(widget.visitorId);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.incrementOne)),
    );
  }

  Future<void> _deleteVisitor() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteVisitor),
        content: Text(l10n.deleteVisitorConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(visitorRepositoryProvider).deleteVisitor(widget.visitorId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.visitorDeleted)),
    );
    context.go('/search');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/search'),
        ),
        title: Text(l10n.visitorDetail),
        actions: [
          if (_visitor != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.deleteVisitor,
              onPressed: _deleteVisitor,
            ),
          const LanguageMenuButton(),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _visitor == null
                  ? const Center(child: SizedBox.shrink())
                  : _Body(
                      visitor: _visitor!,
                      onLogVisit: () => context
                          .push('/visitor/${widget.visitorId}/visit')
                          .then((_) => _load()),
                      onQuick: _quickIncrement,
                      onDelete: _deleteVisitor,
                    ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.visitor,
    required this.onLogVisit,
    required this.onQuick,
    required this.onDelete,
  });

  final Visitor visitor;
  final VoidCallback onLogVisit;
  final VoidCallback onQuick;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(visitor.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.place_outlined, size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(visitor.place)),
                  ],
                ),
                if (visitor.mobile != null && visitor.mobile!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 18, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text(visitor.mobile!),
                    ],
                  ),
                ],
                const Divider(height: 24),
                Text(
                  '${l10n.totalVisits}: ${visitor.totalVisitCount}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onLogVisit,
          icon: const Icon(Icons.edit_note),
          label: Text(l10n.logVisit),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onQuick,
          icon: const Icon(Icons.exposure_plus_1),
          label: Text(l10n.incrementOne),
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: scheme.error,
          ),
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.deleteVisitor),
        ),
      ],
    );
  }
}
