// lib/features/expenses/screens/expenses_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  _ExpensesScreenState createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  DateTime selectedMonth = DateTime.now();
  String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final startOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endOfMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0, 23, 59, 59);

    return Scaffold(
      appBar: AppBar(
        title: Text('Expenses', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.deepOrange,
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddEditExpenseScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Month Selector & Filter
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.chevron_left),
                      onPressed: () {
                        setState(() {
                          selectedMonth = DateTime(
                            selectedMonth.year,
                            selectedMonth.month - 1,
                          );
                        });
                      },
                    ),
                    Expanded(
                      child: Text(
                        DateFormat('MMMM yyyy').format(selectedMonth),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right),
                      onPressed: selectedMonth.month == DateTime.now().month
                          ? null
                          : () {
                              setState(() {
                                selectedMonth = DateTime(
                                  selectedMonth.year,
                                  selectedMonth.month + 1,
                                );
                              });
                            },
                    ),
                  ],
                ),
                SizedBox(height: 12),
                // Category Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('All', null),
                      ..._expenseCategories.map((cat) => _buildCategoryChip(cat, cat)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Monthly Summary
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('expenses')
                .where('date', isGreaterThanOrEqualTo: startOfMonth)
                .where('date', isLessThanOrEqualTo: endOfMonth)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                );
              }

              double totalExpenses = 0;
              Map<String, double> categoryTotals = {};

              for (var doc in snapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final amount = (data['amount'] ?? 0).toDouble();
                final category = data['category'] ?? 'Other';

                totalExpenses += amount;
                categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
              }

              return Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepOrange, Colors.deepOrange[700]!],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'Total Expenses',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '₹${totalExpenses.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '${snapshot.data!.docs.length} transactions',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              );
            },
          ),

          // Expenses List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('expenses')
                  .where('date', isGreaterThanOrEqualTo: startOfMonth)
                  .where('date', isLessThanOrEqualTo: endOfMonth)
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
                        SizedBox(height: 16),
                        Text('No expenses found', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                        SizedBox(height: 8),
                        ElevatedButton.icon(
                          icon: Icon(Icons.add),
                          label: Text('Add Expense'),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => AddEditExpenseScreen()),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                var expenses = snapshot.data!.docs;
                
                // Filter by category if selected
                if (selectedCategory != null) {
                  expenses = expenses.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['category'] == selectedCategory;
                  }).toList();
                }

                if (expenses.isEmpty) {
                  return Center(
                    child: Text(
                      'No expenses in this category',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    final data = expense.data() as Map<String, dynamic>;
                    final date = (data['date'] as Timestamp).toDate();

                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.deepOrange[50],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              _getCategoryIcon(data['category']),
                              style: TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        title: Text(
                          data['description'] ?? 'No description',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 4),
                            Text(
                              data['category'] ?? 'Other',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                            SizedBox(height: 2),
                            Text(
                              DateFormat('dd MMM yyyy, hh:mm a').format(date),
                              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${data['amount'].toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddEditExpenseScreen(
                                        expenseId: expense.id,
                                        expenseData: data,
                                      ),
                                    ),
                                  ),
                                  child: Icon(Icons.edit, size: 18, color: Colors.blue),
                                ),
                                SizedBox(width: 12),
                                InkWell(
                                  onTap: () => _deleteExpense(context, expense.id, data['description']),
                                  child: Icon(Icons.delete, size: 18, color: Colors.red),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String? category) {
    final isSelected = selectedCategory == category;
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            selectedCategory = selected ? category : null;
          });
        },
        backgroundColor: Colors.grey[100],
        selectedColor: Colors.deepOrange[100],
        labelStyle: TextStyle(
          color: isSelected ? Colors.deepOrange[800] : Colors.grey[700],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  String _getCategoryIcon(String? category) {
    const icons = {
      'Rent': '🏠',
      'Electricity': '⚡',
      'Water': '💧',
      'Salaries': '👥',
      'Supplies': '📦',
      'Maintenance': '🔧',
      'Marketing': '📢',
      'Transportation': '🚚',
      'Internet & Phone': '📡',
      'Insurance': '🛡️',
      'Taxes & Fees': '📊',
      'Other': '📝',
    };
    return icons[category] ?? '📝';
  }

  Future<void> _deleteExpense(BuildContext context, String expenseId, String? description) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text('Are you sure you want to delete "${description ?? 'this expense'}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('expenses').doc(expenseId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Expense deleted successfully'), backgroundColor: Colors.green),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  final List<String> _expenseCategories = [
    'Rent',
    'Electricity',
    'Water',
    'Salaries',
    'Supplies',
    'Maintenance',
    'Marketing',
    'Transportation',
    'Internet & Phone',
    'Insurance',
    'Taxes & Fees',
    'Other',
  ];
}

// ADD/EDIT EXPENSE SCREEN
class AddEditExpenseScreen extends StatefulWidget {
  final String? expenseId;
  final Map<String, dynamic>? expenseData;

  const AddEditExpenseScreen({super.key, this.expenseId, this.expenseData});

  @override
  _AddEditExpenseScreenState createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  final notesController = TextEditingController();
  
  String selectedCategory = 'Other';
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.expenseData != null) {
      descriptionController.text = widget.expenseData!['description'] ?? '';
      amountController.text = widget.expenseData!['amount']?.toString() ?? '';
      notesController.text = widget.expenseData!['notes'] ?? '';
      selectedCategory = widget.expenseData!['category'] ?? 'Other';
      selectedDate = (widget.expenseData!['date'] as Timestamp).toDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.expenseId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Expense' : 'Add Expense',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.deepOrange,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Category', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: Icon(Icons.category),
                ),
                items: _expenseCategories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),
              SizedBox(height: 20),

              Text('Description', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              TextFormField(
                controller: descriptionController,
                decoration: InputDecoration(
                  hintText: 'Enter description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),

              Text('Amount', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Enter amount',
                  prefixText: '₹',
                  prefixIcon: Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter valid number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),

              Text('Date', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      selectedDate = picked;
                    });
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[50],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.grey[600]),
                      SizedBox(width: 12),
                      Text(
                        DateFormat('dd MMM yyyy').format(selectedDate),
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              Text('Notes (Optional)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add any additional notes',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _saveExpense,
                  child: Text(
                    isEditing ? 'Update Expense' : 'Add Expense',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      try {
        final expenseData = {
          'category': selectedCategory,
          'description': descriptionController.text.trim(),
          'amount': double.parse(amountController.text),
          'date': selectedDate,
          'notes': notesController.text.trim(),
          'updatedAt': DateTime.now(),
        };

        if (widget.expenseId == null) {
          expenseData['createdAt'] = DateTime.now();
          await FirebaseFirestore.instance.collection('expenses').add(expenseData);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Expense added successfully'), backgroundColor: Colors.green),
          );
        } else {
          await FirebaseFirestore.instance
              .collection('expenses')
              .doc(widget.expenseId)
              .update(expenseData);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Expense updated successfully'), backgroundColor: Colors.green),
          );
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    amountController.dispose();
    notesController.dispose();
    super.dispose();
  }

  final List<String> _expenseCategories = [
    'Rent',
    'Electricity',
    'Water',
    'Salaries',
    'Supplies',
    'Maintenance',
    'Marketing',
    'Transportation',
    'Internet & Phone',
    'Insurance',
    'Taxes & Fees',
    'Other',
  ];
}