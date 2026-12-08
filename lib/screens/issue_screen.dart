import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../utils.dart';

class IssueScreen extends StatelessWidget {
  const IssueScreen({super.key, required this.store});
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
                'Riwayat obat keluar',
                style: TextStyle(
                  color: Color(0xFF10243A),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: store.medicines.isEmpty
                  ? null
                  : () => _issueDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Catat Keluar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                minimumSize: const Size(150, 44),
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
                        Expanded(flex: 3, child: Text('OBAT')),
                        Expanded(flex: 2, child: Text('TANGGAL')),
                        Expanded(flex: 2, child: Text('JUMLAH')),
                        Expanded(flex: 2, child: Text('JENIS')),
                        Expanded(flex: 2, child: Text('HPP')),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (store.issues.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Belum ada transaksi keluar.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  else
                    for (final issue in store.issues)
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
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    issue.medicineName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    issue.recipient,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(formatDate(issue.date)),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text('${issue.quantity} unit'),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                issue.isSale ? 'Penjualan' : 'Pemakaian',
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(formatRupiah(issue.cogs)),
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

  Future<void> _issueDialog(BuildContext context) async {
    var medicineId = store.medicines.first.id;
    var isSale = true;
    final quantity = TextEditingController(text: '10');
    final recipient = TextEditingController();
    final price = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          title: const Text('Catat Obat Keluar'),
          content: SizedBox(
            width: MediaQuery.sizeOf(dialogContext).width < 600
                ? MediaQuery.sizeOf(dialogContext).width - 64
                : 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                            child: Text('${m.name} • stok ${m.stock}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => medicineId = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah unit',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: recipient,
                    decoration: const InputDecoration(
                      labelText: 'Penerima / Tujuan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Penjualan')),
                      ButtonSegment(value: false, label: Text('Pemakaian')),
                    ],
                    selected: {isSale},
                    onSelectionChanged: (values) =>
                        setState(() => isSale = values.first),
                  ),
                  if (isSale) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Harga jual/unit',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Pengeluaran menggunakan FEFO batch kedaluwarsa terdekat.',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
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
                final qty = int.tryParse(quantity.text) ?? 0;
                if (qty <= 0) return;
                try {
                  await store.addIssue(
                    medicineId: medicineId,
                    quantity: qty,
                    isSale: isSale,
                    recipient: recipient.text.trim().isEmpty
                        ? 'Penerima umum'
                        : recipient.text.trim(),
                    unitPrice:
                        double.tryParse(price.text) ?? medicine.sellingPrice,
                  );
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                } catch (error) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          error.toString().replaceAll('Exception: ', ''),
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
