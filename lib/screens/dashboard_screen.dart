import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../utils.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.store});
  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final low = store.medicines.where((m) => m.stock <= m.lowStock).length;
    final expired = store.medicines
        .where(
          (m) =>
              m.batches.any((b) => b.quantity > 0 && b.expiry.isBefore(today)),
        )
        .toList();
    final expiring = store.medicines.where((m) {
      return m.batches.any((b) {
        final days = b.expiry.difference(today).inDays;
        return b.quantity > 0 && days >= 0 && days <= 90;
      });
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ringkasan operasional',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF10243A),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'DUMMY DATA',
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Reset data dummy',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Reset data?'),
                    content: const Text(
                      'Seluruh perubahan lokal akan diganti dengan data dummy awal.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) await store.reset();
              },
              icon: const Icon(
                Icons.restart_alt_rounded,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final cols = width >= 1000
                ? 4
                : width >= 620
                ? 2
                : 1;
            final cardWidth = (width - (cols - 1) * 12) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _Metric(
                  cardWidth,
                  'Nilai Inventori',
                  formatRupiah(store.inventoryValue),
                  Icons.inventory_2_outlined,
                  const Color(0xFF2563EB),
                ),
                _Metric(
                  cardWidth,
                  'Total Stok',
                  '${store.stockUnits}',
                  Icons.medication_outlined,
                  const Color(0xFF38BDF8),
                ),
                _Metric(
                  cardWidth,
                  'Stok Rendah',
                  '$low',
                  Icons.warning_amber_rounded,
                  const Color(0xFFD99100),
                ),
                _Metric(
                  cardWidth,
                  'Akan Kedaluwarsa',
                  '${expiring.length}',
                  Icons.event_available_outlined,
                  const Color(0xFFD99100),
                ),
                _Metric(
                  cardWidth,
                  'Sudah Kedaluwarsa',
                  '${expired.length}',
                  Icons.event_busy_outlined,
                  const Color(0xFFD94B4B),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 760) {
              return Column(
                children: [
                  _InventoryChart(store: store),
                  const SizedBox(height: 16),
                  _AlertList(store: store, expiring: expiring),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _InventoryChart(store: store)),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: _AlertList(store: store, expiring: expiring),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _TransactionTrend(store: store),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aktivitas terbaru',
                  style: TextStyle(
                    color: Color(0xFF10243A),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                if (store.issues.isEmpty)
                  const Text(
                    'Belum ada aktivitas obat keluar.',
                    style: TextStyle(color: Color(0xFF64748B)),
                  )
                else
                  ...store.issues
                      .take(5)
                      .map(
                        (issue) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: issue.isSale
                                ? const Color(0xFFE8F7EF)
                                : const Color(0xFFFFF4DE),
                            child: Icon(
                              issue.isSale
                                  ? Icons.payments_outlined
                                  : Icons.move_up_rounded,
                              color: issue.isSale
                                  ? const Color(0xFF16A36A)
                                  : const Color(0xFFD99100),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            issue.medicineName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${issue.quantity} unit • ${issue.isSale ? 'Penjualan' : 'Pemakaian'} • ${formatDate(issue.date)}',
                          ),
                          trailing: Text(
                            issue.isSale
                                ? formatRupiah(issue.quantity * issue.unitPrice)
                                : 'Non-pendapatan',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TransactionTrend extends StatelessWidget {
  const _TransactionTrend({required this.store});
  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (index) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - index));
      return date;
    });
    final purchases = days.map((day) {
      return store.procurements
          .where(
            (p) =>
                p.status == 'Diterima' &&
                p.date.year == day.year &&
                p.date.month == day.month &&
                p.date.day == day.day,
          )
          .fold<int>(
            0,
            (sum, p) =>
                sum +
                p.items.fold<int>(
                  0,
                  (itemSum, item) => itemSum + item.quantity,
                ),
          )
          .toDouble();
    }).toList();
    final issues = days.map((day) {
      return store.issues
          .where(
            (i) =>
                i.date.year == day.year &&
                i.date.month == day.month &&
                i.date.day == day.day,
          )
          .fold<double>(0, (sum, i) => sum + i.quantity);
    }).toList();
    final maxValue = [
      ...purchases,
      ...issues,
    ].fold<double>(1, (max, value) => value > max ? value : max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tren transaksi 7 hari',
              style: TextStyle(
                color: Color(0xFF10243A),
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pembelian diterima dan semua obat keluar (unit)',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < days.length; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: 10,
                                height: 110 * purchases[i] / maxValue,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                width: 10,
                                height: 110 * issues[i] / maxValue,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF38BDF8),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${days[i].day}/${days[i].month}',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.square_rounded, size: 10, color: Color(0xFF2563EB)),
                SizedBox(width: 5),
                Text(
                  'Pembelian',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
                SizedBox(width: 16),
                Icon(Icons.square_rounded, size: 10, color: Color(0xFF38BDF8)),
                SizedBox(width: 5),
                Text(
                  'Obat keluar',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.width, this.label, this.value, this.icon, this.color);
  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      style: const TextStyle(
                        color: Color(0xFF10243A),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InventoryChart extends StatelessWidget {
  const _InventoryChart({required this.store});
  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    final values = store.medicines.map((m) => m.stock.toDouble()).toList();
    final maxValue = values.isEmpty
        ? 1
        : values.reduce((a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Distribusi stok',
              style: TextStyle(
                color: Color(0xFF10243A),
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Jumlah unit per obat',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < store.medicines.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              store.medicines[i].stock.toString(),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height:
                                  130 * (store.medicines[i].stock / maxValue),
                              decoration: BoxDecoration(
                                color: i == 0
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF38BDF8),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              store.medicines[i].name.split(' ').first,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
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

class _AlertList extends StatelessWidget {
  const _AlertList({required this.store, required this.expiring});
  final InventoryStore store;
  final List expiring;

  @override
  Widget build(BuildContext context) {
    final low = store.medicines
        .where((m) => m.stock <= m.lowStock)
        .take(4)
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perlu perhatian',
              style: TextStyle(
                color: Color(0xFF10243A),
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            if (low.isEmpty)
              const Text(
                'Tidak ada stok rendah',
                style: TextStyle(color: Color(0xFF64748B)),
              )
            else
              for (final medicine in low) ...[
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4DE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: Color(0xFFD99100),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medicine.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Sisa ${medicine.stock} ${medicine.unit}',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
              ],
            if (expiring.isNotEmpty)
              Text(
                'Kedaluwarsa 90 hari: ${expiring.length} jenis',
                style: const TextStyle(
                  color: Color(0xFFD94B4B),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
