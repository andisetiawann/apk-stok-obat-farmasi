class MedicineBatch {
  MedicineBatch({
    required this.id,
    required this.batchNumber,
    required this.expiry,
    required this.quantity,
    required this.unitCost,
  });

  String id;
  String batchNumber;
  DateTime expiry;
  int quantity;
  double unitCost;

  Map<String, dynamic> toJson() => {
    'id': id,
    'batchNumber': batchNumber,
    'expiry': expiry.toIso8601String(),
    'quantity': quantity,
    'unitCost': unitCost,
  };

  factory MedicineBatch.fromJson(Map<String, dynamic> json) => MedicineBatch(
    id: json['id'],
    batchNumber: json['batchNumber'],
    expiry: DateTime.parse(json['expiry']),
    quantity: json['quantity'],
    unitCost: (json['unitCost'] as num).toDouble(),
  );
}

class Medicine {
  Medicine({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    this.supplier = '',
    required this.sellingPrice,
    required this.lowStock,
    required this.averageCost,
    required this.batches,
  });

  String id;
  String name;
  String category;
  String unit;
  String supplier;
  double sellingPrice;
  int lowStock;
  double averageCost;
  List<MedicineBatch> batches;

  int get stock => batches.fold(0, (sum, batch) => sum + batch.quantity);
  MedicineBatch? get nearestBatch {
    final available = batches.where((b) => b.quantity > 0).toList()
      ..sort((a, b) => a.expiry.compareTo(b.expiry));
    return available.isEmpty ? null : available.first;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'unit': unit,
    'supplier': supplier,
    'sellingPrice': sellingPrice,
    'lowStock': lowStock,
    'averageCost': averageCost,
    'batches': batches.map((b) => b.toJson()).toList(),
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'],
    name: json['name'],
    category: json['category'],
    unit: json['unit'],
    supplier: json['supplier'] ?? '',
    sellingPrice: (json['sellingPrice'] as num).toDouble(),
    lowStock: json['lowStock'],
    averageCost: (json['averageCost'] as num).toDouble(),
    batches: (json['batches'] as List)
        .map((b) => MedicineBatch.fromJson(Map<String, dynamic>.from(b)))
        .toList(),
  );
}

class ProcurementItem {
  ProcurementItem({
    required this.medicineId,
    required this.medicineName,
    required this.quantity,
    required this.unitCost,
    required this.batchNumber,
    required this.expiry,
  });

  String medicineId;
  String medicineName;
  int quantity;
  double unitCost;
  String batchNumber;
  DateTime expiry;

  Map<String, dynamic> toJson() => {
    'medicineId': medicineId,
    'medicineName': medicineName,
    'quantity': quantity,
    'unitCost': unitCost,
    'batchNumber': batchNumber,
    'expiry': expiry.toIso8601String(),
  };

  factory ProcurementItem.fromJson(Map<String, dynamic> json) =>
      ProcurementItem(
        medicineId: json['medicineId'],
        medicineName: json['medicineName'],
        quantity: json['quantity'],
        unitCost: (json['unitCost'] as num).toDouble(),
        batchNumber: json['batchNumber'],
        expiry: DateTime.parse(json['expiry']),
      );
}

class Procurement {
  Procurement({
    required this.id,
    required this.supplier,
    required this.date,
    required this.status,
    required this.items,
  });

  String id;
  String supplier;
  DateTime date;
  String status;
  List<ProcurementItem> items;
  double get total =>
      items.fold(0, (sum, item) => sum + item.quantity * item.unitCost);

  Map<String, dynamic> toJson() => {
    'id': id,
    'supplier': supplier,
    'date': date.toIso8601String(),
    'status': status,
    'items': items.map((i) => i.toJson()).toList(),
  };

  factory Procurement.fromJson(Map<String, dynamic> json) => Procurement(
    id: json['id'],
    supplier: json['supplier'],
    date: DateTime.parse(json['date']),
    status: json['status'],
    items: (json['items'] as List)
        .map((i) => ProcurementItem.fromJson(Map<String, dynamic>.from(i)))
        .toList(),
  );
}

class IssueAllocation {
  IssueAllocation(this.batchId, this.batchNumber, this.quantity, this.unitCost);
  String batchId;
  String batchNumber;
  int quantity;
  double unitCost;

  Map<String, dynamic> toJson() => {
    'batchId': batchId,
    'batchNumber': batchNumber,
    'quantity': quantity,
    'unitCost': unitCost,
  };

  factory IssueAllocation.fromJson(Map<String, dynamic> json) =>
      IssueAllocation(
        json['batchId'],
        json['batchNumber'],
        json['quantity'],
        (json['unitCost'] as num).toDouble(),
      );
}

class Issue {
  Issue({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.date,
    required this.quantity,
    required this.isSale,
    required this.recipient,
    required this.unitPrice,
    required this.cogs,
    required this.allocations,
  });

  String id;
  String medicineId;
  String medicineName;
  DateTime date;
  int quantity;
  bool isSale;
  String recipient;
  double unitPrice;
  double cogs;
  List<IssueAllocation> allocations;

  Map<String, dynamic> toJson() => {
    'id': id,
    'medicineId': medicineId,
    'medicineName': medicineName,
    'date': date.toIso8601String(),
    'quantity': quantity,
    'isSale': isSale,
    'recipient': recipient,
    'unitPrice': unitPrice,
    'cogs': cogs,
    'allocations': allocations.map((a) => a.toJson()).toList(),
  };

  factory Issue.fromJson(Map<String, dynamic> json) => Issue(
    id: json['id'],
    medicineId: json['medicineId'],
    medicineName: json['medicineName'],
    date: DateTime.parse(json['date']),
    quantity: json['quantity'],
    isSale: json['isSale'],
    recipient: json['recipient'],
    unitPrice: (json['unitPrice'] as num).toDouble(),
    cogs: (json['cogs'] as num).toDouble(),
    allocations: (json['allocations'] as List)
        .map((a) => IssueAllocation.fromJson(Map<String, dynamic>.from(a)))
        .toList(),
  );
}
