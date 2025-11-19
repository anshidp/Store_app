// lib/models/expense_model.dart

class Expense {
  final String? id;
  final String category;
  final double amount;
  final String description;
  final DateTime date;
  final String? notes;

  Expense({
    this.id,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    this.notes,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'amount': amount,
      'description': description,
      'date': date,
      'notes': notes,
      'createdAt': DateTime.now(),
    };
  }

  // Create from Firestore document
  factory Expense.fromMap(Map<String, dynamic> map, String id) {
    return Expense(
      id: id,
      category: map['category'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      date: (map['date'] as dynamic).toDate(),
      notes: map['notes'],
    );
  }
}

// Expense Categories
class ExpenseCategory {
  static const String rent = 'Rent';
  static const String electricity = 'Electricity';
  static const String water = 'Water';
  static const String salaries = 'Salaries';
  static const String supplies = 'Supplies';
  static const String maintenance = 'Maintenance';
  static const String marketing = 'Marketing';
  static const String transportation = 'Transportation';
  static const String internet = 'Internet & Phone';
  static const String insurance = 'Insurance';
  static const String taxes = 'Taxes & Fees';
  static const String other = 'Other';

  static List<String> get all => [
        rent,
        electricity,
        water,
        salaries,
        supplies,
        maintenance,
        marketing,
        transportation,
        internet,
        insurance,
        taxes,
        other,
      ];

  static Map<String, String> categoryIcons = {
    rent: '🏠',
    electricity: '⚡',
    water: '💧',
    salaries: '👥',
    supplies: '📦',
    maintenance: '🔧',
    marketing: '📢',
    transportation: '🚚',
    internet: '📡',
    insurance: '🛡️',
    taxes: '📊',
    other: '📝',
  };
}