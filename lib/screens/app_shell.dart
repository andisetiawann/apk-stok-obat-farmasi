import 'package:material_ui/material_ui.dart';

import '../store.dart';
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'procurement_screen.dart';
import 'issue_screen.dart';
import 'finance_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});
  final InventoryStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;

  static const titles = [
    'Beranda',
    'Pengadaan',
    'Stok Obat',
    'Obat Keluar',
    'Keuangan',
  ];
  static const icons = [
    Icons.grid_view_rounded,
    Icons.local_shipping_outlined,
    Icons.medication_outlined,
    Icons.outbox_outlined,
    Icons.account_balance_wallet_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    final content = [
      DashboardScreen(store: widget.store),
      ProcurementScreen(store: widget.store),
      InventoryScreen(store: widget.store),
      IssueScreen(store: widget.store),
      FinanceScreen(store: widget.store),
    ][selected];

    return Scaffold(
      drawer: wide
          ? null
          : Drawer(
              child: _Sidebar(
                selected: selected,
                onSelect: (i) {
                  setState(() => selected = i);
                  Navigator.pop(context);
                },
                store: widget.store,
              ),
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              _Sidebar(
                selected: selected,
                onSelect: (i) => setState(() => selected = i),
                store: widget.store,
              ),
            Expanded(
              child: Column(
                children: [
                  _Topbar(
                    title: titles[selected],
                    showMenu: !wide,
                    onMenu: () => Scaffold.of(context).openDrawer(),
                    store: widget.store,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: content,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selected,
    required this.onSelect,
    required this.store,
  });
  final int selected;
  final ValueChanged<int> onSelect;
  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 232,
      color: const Color(0xFF10243A),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Row(
                children: [
                  Icon(
                    Icons.health_and_safety_rounded,
                    color: Color(0xFF38BDF8),
                    size: 30,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Pharmora',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < _AppShellState.titles.length; i++)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                child: Material(
                  color: i == selected
                      ? const Color(0xFF2563EB)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(i),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(
                            _AppShellState.icons[i],
                            size: 21,
                            color: i == selected
                                ? Colors.white
                                : const Color(0xFFBBC8D8),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _AppShellState.titles[i],
                            style: TextStyle(
                              color: i == selected
                                  ? Colors.white
                                  : const Color(0xFFE6EDF5),
                              fontWeight: i == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF173553),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF38BDF8),
                    child: Text(
                      'AP',
                      style: TextStyle(
                        color: Color(0xFF10243A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Apoteker',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Petugas gudang',
                          style: TextStyle(
                            color: Color(0xFFBBC8D8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar({
    required this.title,
    required this.showMenu,
    required this.onMenu,
    required this.store,
  });
  final String title;
  final bool showMenu;
  final VoidCallback onMenu;
  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5EAF1))),
      ),
      child: Row(
        children: [
          if (showMenu)
            IconButton(
              onPressed: onMenu,
              icon: const Icon(Icons.menu_rounded),
              tooltip: 'Menu',
            ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              color: Color(0xFF10243A),
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          if (MediaQuery.of(context).size.width >= 700)
            Text(
              '${now.day} ${months[now.month - 1]} ${now.year}',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(width: 16),
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFEAF2FF),
            child: Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF2563EB),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
