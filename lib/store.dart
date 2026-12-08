import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

abstract class InventoryService {
  Future<void> load();
  Future<void> save();
}

class InventoryStore extends ChangeNotifier implements InventoryService {
  InventoryStore();

  static const _key = 'pharma_inventory_v1';
  bool loaded = false;
  String? loadError;
  List<Medicine> medicines = [];
  List<Procurement> procurements = [];
  List<Issue> issues = [];

  int get stockUnits =>
      medicines.fold(0, (sum, medicine) => sum + medicine.stock);
  double get inventoryValue => medicines.fold(
    0,
    (sum, medicine) =>
        sum +
        medicine.batches.fold(
          0,
          (batchSum, batch) => batchSum + batch.quantity * batch.unitCost,
        ),
  );
  double get totalPurchases => procurements
      .where((p) => p.status == 'Diterima')
      .fold(0, (sum, p) => sum + p.total);
  double get cogs => issues.fold(0, (sum, issue) => sum + issue.cogs);
  double get revenue => issues
      .where((issue) => issue.isSale)
      .fold(0, (sum, issue) => sum + issue.quantity * issue.unitPrice);

  @override
  Future<void> load() async {
    loadError = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) {
        _seed();
      } else {
        final data = Map<String, dynamic>.from(jsonDecode(raw));
        medicines = (data['medicines'] as List)
            .map((m) => Medicine.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        procurements = (data['procurements'] as List)
            .map((p) => Procurement.fromJson(Map<String, dynamic>.from(p)))
            .toList();
        issues = (data['issues'] as List)
            .map((i) => Issue.fromJson(Map<String, dynamic>.from(i)))
            .toList();
      }
    } catch (error) {
      loadError =
          'Data lokal tidak dapat dibaca. Perubahan tidak ditulis agar data rusak tidak tertimpa.\nKesalahan: $error';
    }
    loaded = true;
    notifyListeners();
  }

  @override
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'medicines': medicines.map((m) => m.toJson()).toList(),
        'procurements': procurements.map((p) => p.toJson()).toList(),
        'issues': issues.map((i) => i.toJson()).toList(),
      }),
    );
  }

  Future<void> reset() async {
    _seed();
    await save();
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    medicines = [
      Medicine(
        id: 'OBT-001',
        name: 'Paracetamol 500 mg',
        category: 'Analgesik',
        unit: 'Tablet',
        supplier: 'PT Farma Sejahtera',
        sellingPrice: 1500,
        lowStock: 100,
        averageCost: 900,
        batches: [
          MedicineBatch(
            id: 'B-001',
            batchNumber: 'PCM-2401',
            expiry: DateTime(now.year + 1, 3, 20),
            quantity: 420,
            unitCost: 900,
          ),
          MedicineBatch(
            id: 'B-002',
            batchNumber: 'PCM-2408',
            expiry: DateTime(now.year + 2, 8, 10),
            quantity: 180,
            unitCost: 920,
          ),
        ],
      ),
      Medicine(
        id: 'OBT-002',
        name: 'Amoxicillin 500 mg',
        category: 'Antibiotik',
        unit: 'Kapsul',
        supplier: 'PT Farma Sejahtera',
        sellingPrice: 3500,
        lowStock: 80,
        averageCost: 2100,
        batches: [
          MedicineBatch(
            id: 'B-003',
            batchNumber: 'AMX-2311',
            expiry: DateTime(now.year, now.month + 2, 5),
            quantity: 65,
            unitCost: 2100,
          ),
        ],
      ),
      Medicine(
        id: 'OBT-003',
        name: 'Omeprazole 20 mg',
        category: 'Lambung',
        unit: 'Kapsul',
        supplier: 'CV Medika Prima',
        sellingPrice: 2800,
        lowStock: 60,
        averageCost: 1800,
        batches: [
          MedicineBatch(
            id: 'B-004',
            batchNumber: 'OMP-2403',
            expiry: DateTime(now.year + 1, 1, 15),
            quantity: 150,
            unitCost: 1800,
          ),
        ],
      ),
      Medicine(
        id: 'OBT-004',
        name: 'Cetirizine 10 mg',
        category: 'Antihistamin',
        unit: 'Tablet',
        supplier: 'CV Medika Prima',
        sellingPrice: 2200,
        lowStock: 50,
        averageCost: 1400,
        batches: [
          MedicineBatch(
            id: 'B-005',
            batchNumber: 'CTZ-2312',
            expiry: DateTime(now.year, now.month + 1, 22),
            quantity: 34,
            unitCost: 1400,
          ),
        ],
      ),
    ];
    procurements = [
      Procurement(
        id: 'PGD-001',
        supplier: 'PT Farma Sejahtera',
        date: now.subtract(const Duration(days: 3)),
        status: 'Diterima',
        items: [
          ProcurementItem(
            medicineId: 'OBT-002',
            medicineName: 'Amoxicillin 500 mg',
            quantity: 65,
            unitCost: 2100,
            batchNumber: 'AMX-2311',
            expiry: DateTime(now.year, now.month + 2, 5),
          ),
        ],
      ),
      Procurement(
        id: 'PGD-002',
        supplier: 'CV Medika Prima',
        date: now.subtract(const Duration(days: 1)),
        status: 'Menunggu',
        items: [
          ProcurementItem(
            medicineId: 'OBT-001',
            medicineName: 'Paracetamol 500 mg',
            quantity: 300,
            unitCost: 880,
            batchNumber: 'PCM-2501',
            expiry: DateTime(now.year + 2, 2, 28),
          ),
        ],
      ),
    ];
    issues = [
      Issue(
        id: 'KLR-001',
        medicineId: 'OBT-001',
        medicineName: 'Paracetamol 500 mg',
        date: now.subtract(const Duration(days: 1)),
        quantity: 20,
        isSale: true,
        recipient: 'Kasir 01',
        unitPrice: 1500,
        cogs: 18000,
        allocations: [IssueAllocation('B-001', 'PCM-2401', 20, 900)],
      ),
    ];
  }

  Future<void> addOrUpdateMedicine(Medicine medicine) async {
    final index = medicines.indexWhere((m) => m.id == medicine.id);
    if (index >= 0) {
      medicines[index] = medicine;
    } else {
      medicines.add(medicine);
    }
    await save();
    notifyListeners();
  }

  Future<void> deleteMedicine(String id) async {
    medicines.removeWhere((m) => m.id == id);
    await save();
    notifyListeners();
  }

  String nextId(String prefix, int count) =>
      '$prefix-${(count + 1).toString().padLeft(3, '0')}';

  Future<void> addProcurement(Procurement procurement) async {
    procurements.insert(0, procurement);
    await save();
    notifyListeners();
  }

  Future<void> setProcurementStatus(String id, String status) async {
    final procurement = procurements.firstWhere((p) => p.id == id);
    if (procurement.status == 'Diterima' ||
        procurement.status == 'Dibatalkan') {
      return;
    }
    procurement.status = status;
    if (status == 'Diterima') {
      for (final item in procurement.items) {
        final medicine = medicines.firstWhere((m) => m.id == item.medicineId);
        final oldStock = medicine.stock;
        final oldValue = oldStock * medicine.averageCost;
        medicine.batches.add(
          MedicineBatch(
            id: 'B-${DateTime.now().millisecondsSinceEpoch}-${item.medicineId}',
            batchNumber: item.batchNumber,
            expiry: item.expiry,
            quantity: item.quantity,
            unitCost: item.unitCost,
          ),
        );
        final newStock = medicine.stock;
        medicine.averageCost = newStock == 0
            ? 0
            : (oldValue + item.quantity * item.unitCost) / newStock;
      }
    }
    await save();
    notifyListeners();
  }

  Future<void> cancelProcurement(String id) async =>
      setProcurementStatus(id, 'Dibatalkan');

  Future<void> addIssue({
    required String medicineId,
    required int quantity,
    required bool isSale,
    required String recipient,
    required double unitPrice,
  }) async {
    final medicine = medicines.firstWhere((m) => m.id == medicineId);
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final eligible =
        medicine.batches
            .where((b) => b.quantity > 0 && !b.expiry.isBefore(today))
            .toList()
          ..sort((a, b) => a.expiry.compareTo(b.expiry));
    final available = eligible.fold(0, (sum, b) => sum + b.quantity);
    if (available < quantity) {
      throw Exception(
        'Stok FEFO yang tersedia ($available) lebih kecil dari permintaan ($quantity).',
      );
    }

    var remaining = quantity;
    var cogs = 0.0;
    final allocations = <IssueAllocation>[];
    for (final batch in eligible) {
      if (remaining == 0) break;
      final taken = remaining < batch.quantity ? remaining : batch.quantity;
      batch.quantity -= taken;
      remaining -= taken;
      cogs += taken * medicine.averageCost;
      allocations.add(
        IssueAllocation(
          batch.id,
          batch.batchNumber,
          taken,
          medicine.averageCost,
        ),
      );
    }

    issues.insert(
      0,
      Issue(
        id: nextId('KLR', issues.length),
        medicineId: medicine.id,
        medicineName: medicine.name,
        date: DateTime.now(),
        quantity: quantity,
        isSale: isSale,
        recipient: recipient,
        unitPrice: isSale ? unitPrice : 0,
        cogs: cogs,
        allocations: allocations,
      ),
    );
    await save();
    notifyListeners();
  }
}
