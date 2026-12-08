import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../utils.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key, required this.store});
  final InventoryStore store;

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  String preset = '30 hari';
  DateTimeRange? customRange;

  DateTimeRange get range {
    if (preset == 'Kustom' && customRange != null) {
      return DateTimeRange(
        start: customRange!.start,
        end: customRange!.end.add(const Duration(days: 1)),
      );
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (preset == 'Semua') {
      return DateTimeRange(
        start: DateTime(2000),
        end: today.add(const Duration(days: 1)),
      );
    }
    final days = preset == '7 hari'
        ? 7
        : preset == '90 hari'
        ? 90
        : 30;
    return DateTimeRange(
      start: today.subtract(Duration(days: days - 1)),
      end: today.add(const Duration(days: 1)),
    );
  }

  bool _inRange(DateTime date) =>
      !date.isBefore(range.start) && date.isBefore(range.end);

  @override
  Widget build(BuildContext context) {
    final purchase = widget.store.procurements
        .where((p) => p.status == 'Diterima' && _inRange(p.date))
        .fold<double>(0, (sum, p) => sum + p.total);
    final periodIssues = widget.store.issues
        .where((issue) => _inRange(issue.date))
        .toList();
    final cogs = periodIssues.fold<double>(0, (sum, issue) => sum + issue.cogs);
    final revenue = periodIssues
        .where((issue) => issue.isSale)
        .fold<double>(
          0,
          (sum, issue) => sum + issue.quantity * issue.unitPrice,
        );
    final grossProfit = revenue - cogs;

    final ledger = <_LedgerEntry>[
      for (final p in widget.store.procurements)
        if (p.status == 'Diterima' && _inRange(p.date))
          _LedgerEntry(
            date: p.date,
            type: 'Pembelian',
            description: '${p.supplier} • ${p.items.length} item',
            amount: p.total,
          ),
      for (final i in periodIssues)
        _LedgerEntry(
          date: i.date,
          type: i.isSale ? 'Penjualan' : 'Obat keluar',
          description: i.medicineName,
          amount: i.isSale ? i.quantity * i.unitPrice : -i.cogs,
          cogs: i.cogs,
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ringkasan keuangan',
                style: TextStyle(
                  color: Color(0xFF10243A),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            SizedBox(
              width: 150,
              child: DropdownButtonFormField<String>(
                initialValue: preset,
                decoration: const InputDecoration(
                  labelText: 'Periode',
                  isDense: true,
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: const ['7 hari', '30 hari', '90 hari', 'Kustom', 'Semua']
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) async {
                  if (value == 'Kustom') {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDateRange:
                          customRange ??
                          DateTimeRange(
                            start: DateTime.now().subtract(
                              const Duration(days: 29),
                            ),
                            end: DateTime.now(),
                          ),
                    );
                    if (picked != null) {
                      setState(() {
                        preset = 'Kustom';
                        customRange = picked;
                      });
                    }
                  } else {
                    setState(() => preset = value ?? '30 hari');
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${formatDate(range.start)} – ${formatDate(range.end.subtract(const Duration(days: 1)))}',
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            final width = (constraints.maxWidth - (cols - 1) * 12) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _FinanceCard(
                  width,
                  'Pembelian',
                  purchase,
                  Icons.shopping_cart_outlined,
                  const Color(0xFF2563EB),
                ),
                _FinanceCard(
                  width,
                  'Nilai Inventori',
                  widget.store.inventoryValue,
                  Icons.inventory_2_outlined,
                  const Color(0xFF38BDF8),
                ),
                _FinanceCard(
                  width,
                  'HPP / COGS',
                  cogs,
                  Icons.outbox_outlined,
                  const Color(0xFFD99100),
                ),
                _FinanceCard(
                  width,
                  'Pendapatan',
                  revenue,
                  Icons.payments_outlined,
                  const Color(0xFF16A36A),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pembelian vs penjualan',
                  style: TextStyle(
                    color: Color(0xFF10243A),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                _ComparisonChart(purchases: purchase, sales: revenue),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Laba kotor',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(grossProfit),
                  style: TextStyle(
                    color: grossProfit >= 0
                        ? const Color(0xFF16A36A)
                        : const Color(0xFFD94B4B),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                _Formula('Pendapatan penjualan', formatRupiah(revenue)),
                _Formula('− HPP periode', formatRupiah(cogs)),
                const Divider(),
                _Formula('Laba kotor', formatRupiah(grossProfit), bold: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 16, 18, 10),
                child: Text(
                  'Ledger transaksi',
                  style: TextStyle(
                    color: Color(0xFF10243A),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const Divider(height: 1),
              if (ledger.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Tidak ada transaksi pada periode ini.',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                )
              else
                for (final entry in ledger)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFF0F3F7)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            formatDate(entry.date),
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            entry.type,
                            style: TextStyle(
                              color: entry.type == 'Pembelian'
                                  ? const Color(0xFF2563EB)
                                  : entry.type == 'Penjualan'
                                  ? const Color(0xFF16A36A)
                                  : const Color(0xFFD99100),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(flex: 4, child: Text(entry.description)),
                        Text(
                          entry.amount >= 0
                              ? formatRupiah(entry.amount)
                              : '-${formatRupiah(-entry.amount)}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Asumsi keuangan',
                  style: TextStyle(
                    color: Color(0xFF10243A),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '• Hanya penjualan dihitung sebagai pendapatan.\n'
                  '• Pemakaian dan tulis hapus tidak menghasilkan pendapatan, tetapi tetap menghitung HPP.\n'
                  '• Pembelian dihitung saat status pengadaan diterima.\n'
                  '• Laba kotor = pendapatan penjualan − HPP periode.',
                  style: TextStyle(color: Color(0xFF64748B), height: 1.7),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LedgerEntry {
  _LedgerEntry({
    required this.date,
    required this.type,
    required this.description,
    required this.amount,
    this.cogs = 0,
  });
  final DateTime date;
  final String type;
  final String description;
  final double amount;
  final double cogs;
}

class _ComparisonChart extends StatelessWidget {
  const _ComparisonChart({required this.purchases, required this.sales});
  final double purchases;
  final double sales;

  @override
  Widget build(BuildContext context) {
    final maxValue = purchases > sales
        ? (purchases == 0 ? 1 : purchases)
        : (sales == 0 ? 1 : sales);
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _ChartBar(
              label: 'Pembelian',
              value: purchases,
              height: 110 * purchases / maxValue,
              color: const Color(0xFF2563EB),
            ),
          ),
          Expanded(
            child: _ChartBar(
              label: 'Penjualan',
              value: sales,
              height: 110 * sales / maxValue,
              color: const Color(0xFF16A36A),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.label,
    required this.value,
    required this.height,
    required this.color,
  });
  final String label;
  final double value;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          formatRupiah(value),
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
      ],
    );
  }
}

class _FinanceCard extends StatelessWidget {
  const _FinanceCard(this.width, this.label, this.value, this.icon, this.color);
  final double width;
  final String label;
  final double value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                formatRupiah(value),
                style: const TextStyle(
                  color: Color(0xFF10243A),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Formula extends StatelessWidget {
  const _Formula(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: bold ? const Color(0xFF10243A) : const Color(0xFF64748B),
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: const Color(0xFF10243A),
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
