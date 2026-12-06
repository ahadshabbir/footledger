import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/app_data.dart';
import 'providers/inventory_provider.dart';
import 'providers/partnership_provider.dart';
import 'providers/sales_provider.dart';
import 'screens/app_shell.dart';
import 'services/persistence_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final persistence = await PersistenceService.create();
  final data = persistence.load(); // never throws; empty if nothing usable
  runApp(FootLedgerApp(persistence: persistence, initialData: data));
}

class FootLedgerApp extends StatefulWidget {
  final PersistenceService persistence;
  final AppData initialData;

  const FootLedgerApp({
    super.key,
    required this.persistence,
    required this.initialData,
  });

  @override
  State<FootLedgerApp> createState() => _FootLedgerAppState();
}

class _FootLedgerAppState extends State<FootLedgerApp>
    with WidgetsBindingObserver {
  late final InventoryProvider _inventory;
  late final SalesProvider _sales;
  late final PartnershipProvider _partnership;

  @override
  void initState() {
    super.initState();
    final d = widget.initialData;
    _inventory = InventoryProvider(seed: d.batches);
    _sales = SalesProvider()
      ..replaceAll(sales: d.sales, expenses: d.standaloneExpenses);
    _partnership = PartnershipProvider(sales: _sales)
      ..replaceAll(config: d.partnerConfig, entries: d.partnerLedger);

    // Attach after loading so the first load does not trigger a save.
    widget.persistence.attach(
      inventory: _inventory,
      sales: _sales,
      partnership: _partnership,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Flush right away when the app leaves the foreground.
    if (state != AppLifecycleState.resumed) {
      widget.persistence.saveNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.persistence.detach();
    _partnership.dispose();
    _sales.dispose();
    _inventory.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PersistenceService>.value(value: widget.persistence),
        ChangeNotifierProvider<InventoryProvider>.value(value: _inventory),
        ChangeNotifierProvider<SalesProvider>.value(value: _sales),
        ChangeNotifierProvider<PartnershipProvider>.value(value: _partnership),
      ],
      child: MaterialApp(
        title: 'FootLedger',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AppShell(),
      ),
    );
  }
}
