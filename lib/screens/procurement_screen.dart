import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../utils.dart';

class ProcurementScreen extends StatelessWidget {
  const ProcurementScreen({super.key, required this.store});
  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Riwayat pengadaan',
                style: TextStyle(
                  color: Color(0xFF10243A),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _addDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Pengadaan Baru'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                minimumSize: const Size(170, 44),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 760,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 14, 18, 10),
                    child: Row(
                      children: [
                        Expanded(flex: 2, child: Text('ID / TANGGAL')),
                        Expanded(flex: 3, child: Text('SUPPLIER')),
                        Expanded(flex: 2, child: Text('TOTAL')),
                        Expanded(flex: 2, child: Text('STATUS')),
                        SizedBox(width: 180),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (store.procurements.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Belum ada pengadaan.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  else
                    for (final p in store.procurements)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.id,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    formatDate(p.date),
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(flex: 3, child: Text(p.supplier)),
                            Expanded(
                              flex: 2,
                              child: Text(
                                formatRupiah(p.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(flex: 2, child: Text(p.status)),
                            SizedBox(
                              width: 180,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () => _detailDialog(context, p),
                                    child: const Text('Detail'),
                                  ),
                                  if (p.status == 'Menunggu')
                                    PopupMenuButton<String>(
                                      onSelected: (value) async {
                                        await store.setProcurementStatus(
                                          p.id,
                                          value,
                                        );
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'Diterima',
                                          child: Text('Terima & buat batch'),
                                        ),
                                        PopupMenuItem(
                                          value: 'Dibatalkan',
                                          child: Text('Batalkan'),
                                        ),
                                      ],
                                      icon: const Icon(
                                        Icons.more_horiz_rounded,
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
          ),
        ),
      ],
    );
  }

  void _detailDialog(BuildContext context, Procurement p) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: Text('Detail ${p.id}'),
        content: SizedBox(
          width: MediaQuery.sizeOf(context).width < 600
              ? MediaQuery.sizeOf(context).width - 64
              : 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in p.items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.medicineName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${item.quantity} unit • Batch ${item.batchNumber} • ED ${formatDate(item.expiry)}',
                  ),
                  trailing: Text(formatRupiah(item.quantity * item.unitCost)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _addDialog(BuildContext context) async {
    if (store.medicines.isEmpty) return;
    final supplier = TextEditingController();
    var medicineId = store.medicines.first.id;
    final qty = TextEditingController(text: '100');
    final cost = TextEditingController(text: '1000');
    final batch = TextEditingController();
    var expiry = DateTime.now().add(const Duration(days: 365));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          title: const Text('Pengadaan Baru'),
          content: SizedBox(
            width: MediaQuery.sizeOf(dialogContext).width < 600
                ? MediaQuery.sizeOf(dialogContext).width - 64
                : 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: supplier,
                    decoration: const InputDecoration(
                      labelText: 'Nama supplier',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: medicineId,
                    decoration: const InputDecoration(
                      labelText: 'Obat',
                      border: OutlineInputBorder(),
                    ),
                    items: store.medicines
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(m.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => medicineId = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qty,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cost,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga beli/unit',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: batch,
                    decoration: const InputDecoration(
                      labelText: 'Nomor batch',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final medicine = store.medicines.firstWhere(
                  (m) => m.id == medicineId,
                );
                final quantity = int.tryParse(qty.text) ?? 0;
                final unitCost = double.tryParse(cost.text) ?? 0;
                if (supplier.text.trim().isEmpty ||
                    quantity <= 0 ||
                    unitCost <= 0) {
                  return;
                }
                await store.addProcurement(
                  Procurement(
                    id: store.nextId('PGD', store.procurements.length),
                    supplier: supplier.text.trim(),
                    date: DateTime.now(),
                    status: 'Menunggu',
                    items: [
                      ProcurementItem(
                        medicineId: medicine.id,
                        medicineName: medicine.name,
                        quantity: quantity,
                        unitCost: unitCost,
                        batchNumber: batch.text.trim().isEmpty
                            ? 'BAT-${DateTime.now().millisecondsSinceEpoch}'
                            : batch.text.trim(),
                        expiry: expiry,
                      ),
                    ],
                  ),
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
