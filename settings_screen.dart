import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/inventory_provider.dart';
import '../providers/partnership_provider.dart';
import '../providers/sales_provider.dart';
import '../services/persistence_service.dart';
import '../utils/app_theme.dart';
import '../utils/csv_export.dart';
import '../utils/report_builder.dart';
import '../utils/sample_data.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _exporting = false;

  Rect? _shareOrigin() {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    return null;
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String _summary() => buildWhatsAppSummary(
        inventory: context.read<InventoryProvider>(),
        sales: context.read<SalesProvider>(),
        partnership: context.read<PartnershipProvider>(),
      );

  Future<void> _copySummary() async {
    try {
      await Clipboard.setData(ClipboardData(text: _summary()));
      if (mounted) _snack('Summary copied. Paste it into WhatsApp.');
    } catch (_) {
      if (mounted) _snack('Could not copy the summary.');
    }
  }

  Future<void> _shareSummary() async {
    try {
      await Share.share(
        _summary(),
        subject: 'FootLedger Summary',
        sharePositionOrigin: _shareOrigin(),
      );
    } catch (_) {
      if (mounted) _snack('Could not open sharing. Use Copy instead.');
    }
  }

  Future<void> _exportCsv() async {
    if (_exporting) return;

    final files = buildCsvFiles(
      inventory: context.read<InventoryProvider>(),
      sales: context.read<SalesProvider>(),
      partnership: context.read<PartnershipProvider>(),
      now: DateTime.now(),
    );
    if (files.isEmpty) {
      _snack('Nothing to export yet. Add stock, sales or partner entries first.');
      return;
    }

    setState(() => _exporting = true);
    try {
      final dir = await getTemporaryDirectory();
      final shared = <XFile>[];
      for (final f in files) {
        final file = File('${dir.path}/${f.name}');
        // BOM so Excel reads UTF-8 names correctly.
        await file.writeAsString('\uFEFF${f.content}',
            encoding: utf8, flush: true);
        shared.add(XFile(file.path, mimeType: 'text/csv', name: f.name));
      }
      if (!mounted) return;
      await Share.shareXFiles(
        shared,
        subject: 'FootLedger CSV report',
        sharePositionOrigin: _shareOrigin(),
      );
    } catch (_) {
      if (mounted) _snack('Could not export the CSV report. Please try again.');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: destructive ? AppColors.danger : AppColors.navy,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  bool _hasData() {
    final inv = context.read<InventoryProvider>();
    final sales = context.read<SalesProvider>();
    final partnership = context.read<PartnershipProvider>();
    return inv.batches.isNotEmpty ||
        sales.sales.isNotEmpty ||
        sales.expenses.isNotEmpty ||
        partnership.entries.isNotEmpty;
  }

  Future<void> _loadSample() async {
    if (_hasData()) {
      final ok = await _confirm(
        title: 'Load sample data?',
        body:
            'This replaces all current batches, sales, expenses and partner entries with example data. This cannot be undone.',
        confirmLabel: 'Load sample',
      );
      if (!ok || !mounted) return;
    }
    final inv = context.read<InventoryProvider>();
    final sales = context.read<SalesProvider>();
    final partnership = context.read<PartnershipProvider>();
    final data =
        buildSampleData(now: DateTime.now(), config: partnership.config);
    inv.replaceAll(data.batches);
    sales.replaceAll(
        sales: data.sales, expenses: data.standaloneExpenses);
    partnership.replaceAll(
        config: data.partnerConfig, entries: data.partnerLedger);
    _snack('Sample data loaded.');
  }

  Future<void> _reset() async {
    final ok = await _confirm(
      title: 'Reset all data?',
      body:
          'This permanently deletes all batches, sales, expenses and partner entries from this phone, and restores the default 60 / 40 partner split. Export a CSV first if you need a copy.',
      confirmLabel: 'Delete everything',
      destructive: true,
    );
    if (!ok || !mounted) return;

    final persistence = context.read<PersistenceService>();
    context.read<InventoryProvider>().clear();
    context.read<SalesProvider>().clear();
    context.read<PartnershipProvider>().clear();
    await persistence.clear();
    if (mounted) _snack('All data cleared.');
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryProvider>();
    final sales = context.watch<SalesProvider>();
    final partnership = context.watch<PartnershipProvider>();

    final summary = buildWhatsAppSummary(
      inventory: inv,
      sales: sales,
      partnership: partnership,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, 24 + MediaQuery.of(context).viewInsets.bottom),
        children: [
          _SectionCard(
            icon: Icons.chat_outlined,
            title: 'WhatsApp summary',
            subtitle: 'A ready-to-send report for your partner.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.scaffold,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SelectableText(
                    summary,
                    style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _shareSummary,
                        icon: const Icon(Icons.share, size: 20),
                        label: const Text('Share'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _copySummary,
                        icon: const Icon(Icons.copy, size: 20),
                        label: const Text('Copy'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(color: AppColors.navy),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _SectionCard(
            icon: Icons.table_chart_outlined,
            title: 'Export CSV report',
            subtitle:
                'Inventory batches, sales and expenses, and the partner ledger, as spreadsheet files.',
            child: FilledButton.icon(
              onPressed: _exporting ? null : _exportCsv,
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.ios_share, size: 20),
              label: Text(_exporting ? 'Preparing...' : 'Export CSV report'),
            ),
          ),
          const SizedBox(height: 14),
          _SectionCard(
            icon: Icons.storage_outlined,
            title: 'Data on this phone',
            subtitle: 'Everything is saved on this device and works offline.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 24,
                  runSpacing: 8,
                  children: [
                    _Count('Batches', inv.batches.length),
                    _Count('Sales', sales.sales.length),
                    _Count('Expenses', sales.expenses.length),
                    _Count('Partner entries', partnership.entries.length),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _loadSample,
                  icon: const Icon(Icons.dataset_outlined, size: 20),
                  label: const Text('Load sample data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.navy),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('Reset / Clear all data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.navy),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle,
                style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final String label;
  final int value;
  const _Count(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        Text('$value',
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      ],
    );
  }
}
