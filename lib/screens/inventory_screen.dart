import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../utils.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.store});
  final InventoryStore store;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String search = '';
  String categoryFilter = 'Semua';
  String stockFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final categories = {
      'Semua',
      ...widget.store.medicines.map((m) => m.category),
    }.toList();
    var medicines = widget.store.medicines.where((m) {
      final matchesSearch =
          m.name.toLowerCase().contains(search.toLowerCase()) ||
          m.category.toLowerCase().contains(search.toLowerCase()) ||
          m.supplier.toLowerCase().contains(search.toLowerCase());
      final matchesCategory =
          categoryFilter == 'Semua' || m.category == categoryFilter;
      final matchesStock =
          stockFilter == 'Semua' ||
          (stockFilter == 'Habis' && m.stock == 0) ||
          (stockFilter == 'Stok Rendah' &&
              m.stock > 0 &&
              m.stock <= m.lowStock) ||
          (stockFilter == 'Aman' && m.stock > m.lowStock);
      return matchesSearch && matchesCategory && matchesStock;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final searchField = SizedBox(
              height: 44,
              width: constraints.maxWidth < 600
                  ? constraints.maxWidth
                  : constraints.maxWidth - 162,
              child: TextField(
                onChanged: (value) => setState(() => search = value),
                decoration: const InputDecoration(
                  hintText: 'Cari nama, kategori, atau supplier...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            );
            final addButton = ElevatedButton.icon(
              onPressed: () => _medicineDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah Obat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                minimumSize: const Size(150, 44),
              ),
            );
            if (constraints.maxWidth < 600) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [searchField, const SizedBox(height: 8), addButton],
              );
            }
            return Row(
              children: [
                Expanded(child: searchField),
                const SizedBox(width: 12),
                addButton,
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final category = SizedBox(
              width: constraints.maxWidth < 600
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 12) / 2,
              child: DropdownButtonFormField<String>(
                initialValue: categoryFilter,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: categories
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => categoryFilter = v ?? 'Semua'),
              ),
            );
            final stock = SizedBox(
              width: constraints.maxWidth < 600
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 12) / 2,
              child: DropdownButtonFormField<String>(
                initialValue: stockFilter,
                decoration: const InputDecoration(
                  labelText: 'Status stok',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const ['Semua', 'Habis', 'Stok Rendah', 'Aman']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => stockFilter = v ?? 'Semua'),
              ),
            );
            return constraints.maxWidth < 600
                ? Column(
                    children: [category, const SizedBox(height: 12), stock],
                  )
                : Row(children: [category, const SizedBox(width: 12), stock]);
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 700) {
              return Card(
                child: medicines.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Tidak ada obat sesuai filter.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : Column(
                        children: medicines
                            .map(
                              (medicine) => _mobileMedicine(context, medicine),
                            )
                            .toList(),
                      ),
              );
            }
            return Card(
              child: Column(
                children: [
                  _desktopHeader(),
                  const Divider(height: 1),
                  if (medicines.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Tidak ada obat sesuai filter.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  else
                    for (final medicine in medicines)
                      _desktopMedicine(context, medicine),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _mobileMedicine(BuildContext context, Medicine medicine) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F3F7))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            medicine.name,
            style: const TextStyle(
              color: Color(0xFF10243A),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${medicine.category} • ${medicine.unit}',
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
          if (medicine.supplier.isNotEmpty)
            Text(
              'Supplier: ${medicine.supplier}',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Text(
                'Stok ${medicine.stock} ${medicine.unit}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(formatRupiah(medicine.sellingPrice)),
              Text(
                medicine.nearestBatch == null
                    ? 'Tanpa batch'
                    : 'ED ${formatDate(medicine.nearestBatch!.expiry)}',
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => _medicineDialog(context, medicine),
                icon: const Icon(Icons.edit_outlined, color: Color(0xFF2563EB)),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: () => _deleteMedicine(context, medicine),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFFD94B4B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _desktopHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(18, 14, 18, 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'OBAT',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'STOK',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'HARGA JUAL',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'KEDALUWARSA',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: 72),
        ],
      ),
    );
  }

  Widget _desktopMedicine(BuildContext context, Medicine medicine) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F3F7))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.name,
                  style: const TextStyle(
                    color: Color(0xFF10243A),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${medicine.category} • ${medicine.unit}',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                if (medicine.supplier.isNotEmpty)
                  Text(
                    'Supplier: ${medicine.supplier}',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${medicine.stock} ${medicine.unit}',
              style: TextStyle(
                color: medicine.stock <= medicine.lowStock
                    ? const Color(0xFFD99100)
                    : const Color(0xFF172B4D),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(flex: 2, child: Text(formatRupiah(medicine.sellingPrice))),
          Expanded(
            flex: 2,
            child: Text(
              medicine.nearestBatch == null
                  ? '-'
                  : formatDate(medicine.nearestBatch!.expiry),
            ),
          ),
          SizedBox(
            width: 72,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () => _medicineDialog(context, medicine),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: Color(0xFF2563EB),
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: () => _deleteMedicine(context, medicine),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Color(0xFFD94B4B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _medicineDialog(
    BuildContext context, [
    Medicine? existing,
  ]) async {
    final name = TextEditingController(text: existing?.name);
    final category = TextEditingController(text: existing?.category);
    final unit = TextEditingController(text: existing?.unit);
    final supplier = TextEditingController(text: existing?.supplier);
    final price = TextEditingController(
      text: existing?.sellingPrice.round().toString(),
    );
    final low = TextEditingController(text: existing?.lowStock.toString());
    final batchNumber = TextEditingController();
    final batchQty = TextEditingController();
    final batchCost = TextEditingController();
    DateTime expiry = DateTime.now().add(const Duration(days: 365));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: Text(existing == null ? 'Tambah Obat' : 'Edit Obat'),
        content: SizedBox(
          width: MediaQuery.sizeOf(dialogContext).width < 600
              ? MediaQuery.sizeOf(dialogContext).width - 64
              : 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(name, 'Nama obat'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field(category, 'Kategori')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(unit, 'Satuan')),
                  ],
                ),
                const SizedBox(height: 12),
                _field(supplier, 'Supplier'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _field(price, 'Harga jual', number: true)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(low, 'Batas stok rendah', number: true),
                    ),
                  ],
                ),
                if (existing == null) ...[
                  const Divider(height: 28),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Batch awal',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _field(batchNumber, 'Nomor batch')),
                      const SizedBox(width: 12),
                      Expanded(child: _field(batchQty, 'Jumlah', number: true)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _field(batchCost, 'HPP awal', number: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: expiry,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(
                                const Duration(days: 3650),
                              ),
                            );
                            if (picked != null) expiry = picked;
                          },
                          icon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                          ),
                          label: Text(formatDate(expiry)),
                        ),
                      ),
                    ],
                  ),
                ],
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
              if (name.text.trim().isEmpty) return;
              final quantity = int.tryParse(batchQty.text) ?? 0;
              final cost = double.tryParse(batchCost.text) ?? 0;
              final batches = existing?.batches.toList() ?? <MedicineBatch>[];
              if (existing == null &&
                  batchNumber.text.isNotEmpty &&
                  quantity > 0) {
                batches.add(
                  MedicineBatch(
                    id: 'B-${DateTime.now().millisecondsSinceEpoch}',
                    batchNumber: batchNumber.text,
                    expiry: expiry,
                    quantity: quantity,
                    unitCost: cost,
                  ),
                );
              }
              await widget.store.addOrUpdateMedicine(
                Medicine(
                  id:
                      existing?.id ??
                      widget.store.nextId('OBT', widget.store.medicines.length),
                  name: name.text.trim(),
                  category: category.text.trim().isEmpty
                      ? 'Umum'
                      : category.text.trim(),
                  unit: unit.text.trim().isEmpty ? 'Unit' : unit.text.trim(),
                  supplier: supplier.text.trim(),
                  sellingPrice: double.tryParse(price.text) ?? 0,
                  lowStock: int.tryParse(low.text) ?? 0,
                  averageCost: existing?.averageCost ?? cost,
                  batches: batches,
                ),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: Text(existing == null ? 'Tambah' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMedicine(BuildContext context, Medicine medicine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus obat?'),
        content: Text('${medicine.name} beserta data batch-nya akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD94B4B),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.store.deleteMedicine(medicine.id);
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
