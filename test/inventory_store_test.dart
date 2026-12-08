import 'package:aplikasi_pertama/models.dart';
import 'package:aplikasi_pertama/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Medicine medicineWithBatches({
    int firstQuantity = 5,
    int secondQuantity = 5,
  }) {
    final now = DateTime.now();
    return Medicine(
      id: 'OBT-TEST',
      name: 'Obat Test',
      category: 'Uji',
      unit: 'Tablet',
      supplier: 'Supplier Test',
      sellingPrice: 200,
      lowStock: 2,
      averageCost: 100,
      batches: [
        MedicineBatch(
          id: 'B1',
          batchNumber: 'BATCH-1',
          expiry: now.add(const Duration(days: 30)),
          quantity: firstQuantity,
          unitCost: 100,
        ),
        MedicineBatch(
          id: 'B2',
          batchNumber: 'BATCH-2',
          expiry: now.add(const Duration(days: 60)),
          quantity: secondQuantity,
          unitCost: 100,
        ),
      ],
    );
  }

  test('FEFO issue spans multiple batches nearest expiry first', () async {
    final store = InventoryStore();
    final medicine = medicineWithBatches();
    store.medicines = [medicine];

    await store.addIssue(
      medicineId: medicine.id,
      quantity: 7,
      isSale: true,
      recipient: 'Kasir',
      unitPrice: 200,
    );

    expect(medicine.batches[0].quantity, 0);
    expect(medicine.batches[1].quantity, 3);
    expect(store.issues.length, 1);
    expect(store.issues.first.allocations[0].batchNumber, 'BATCH-1');
    expect(store.issues.first.allocations[0].quantity, 5);
    expect(store.issues.first.allocations[1].batchNumber, 'BATCH-2');
    expect(store.issues.first.allocations[1].quantity, 2);
  });

  test(
    'failed FEFO issue leaves stock and transaction history unchanged',
    () async {
      final store = InventoryStore();
      final medicine = medicineWithBatches(firstQuantity: 2, secondQuantity: 1);
      store.medicines = [medicine];

      var failedAsExpected = false;
      try {
        await store.addIssue(
          medicineId: medicine.id,
          quantity: 5,
          isSale: false,
          recipient: 'Gudang',
          unitPrice: 0,
        );
      } catch (_) {
        failedAsExpected = true;
      }
      expect(failedAsExpected, true);

      expect(medicine.batches[0].quantity, 2);
      expect(medicine.batches[1].quantity, 1);
      expect(store.issues.length, 0);
    },
  );

  test(
    'receipt-only action increases stock and weighted average cost',
    () async {
      final store = InventoryStore();
      final medicine = medicineWithBatches(firstQuantity: 5, secondQuantity: 0);
      store.medicines = [medicine];
      final now = DateTime.now();
      final procurement = Procurement(
        id: 'PGD-TEST',
        supplier: 'Supplier Test',
        date: now,
        status: 'Menunggu',
        items: [
          ProcurementItem(
            medicineId: medicine.id,
            medicineName: medicine.name,
            quantity: 10,
            unitCost: 200,
            batchNumber: 'RECEIPT-BATCH',
            expiry: now.add(const Duration(days: 180)),
          ),
        ],
      );
      store.procurements = [procurement];

      expect(medicine.stock, 5);
      await store.setProcurementStatus(procurement.id, 'Diterima');

      expect(medicine.stock, 15);
      expect((medicine.averageCost - 166.66666666666666).abs() < 0.001, true);
      expect(medicine.batches.last.quantity, 10);
    },
  );

  test('corrupted persistence surfaces failure without reseeding', () async {
    SharedPreferences.setMockInitialValues({
      'pharma_inventory_v1': '{not-valid-json',
    });
    final store = InventoryStore();

    await store.load();

    expect(store.loadError != null, true);
    expect(store.loadError!.startsWith('Data lokal tidak dapat dibaca'), true);
    expect(store.medicines, isEmpty);
  });
}
