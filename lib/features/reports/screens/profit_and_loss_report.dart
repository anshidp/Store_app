// lib/features/reports/screens/profit_loss_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProfitLossScreen extends StatefulWidget {
  const ProfitLossScreen({super.key});

  @override
  _ProfitLossScreenState createState() => _ProfitLossScreenState();
}

class _ProfitLossScreenState extends State<ProfitLossScreen> {
  DateTime fromDate = DateTime.now().subtract(Duration(days: 30));
  DateTime toDate = DateTime.now();

  double totalSales = 0;
  double totalPurchases = 0;
  double totalExpenses = 0;
  double grossProfit = 0;
  double netProfit = 0;
  double profitMargin = 0;

  Map<String, double> expenseBreakdown = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _generateReport();
  }

  Future<void> _generateReport() async {
    setState(() => isLoading = true);

    final startOfDay = DateTime(fromDate.year, fromDate.month, fromDate.day);
    final endOfDay = DateTime(
      toDate.year,
      toDate.month,
      toDate.day,
      23,
      59,
      59,
    );

    try {
      // Fetch Sales
      final salesSnapshot = await FirebaseFirestore.instance
          .collection('sales')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThanOrEqualTo: endOfDay)
          .get();

      double sales = 0;
      double purchases = 0;

      for (var doc in salesSnapshot.docs) {
        final data = doc.data();
        sales += (data['totalAmount'] ?? 0).toDouble();

        // // Calculate purchase cost from items
        // final items = data['items'] as List<dynamic>? ?? [];
        // for (var item in items) {
        //   // Assuming you have purchase price stored or you can set a default margin
        //   // For now, we'll estimate purchase as 60% of selling price
        //   purchases += (item['price'] * item['quantity'] * 0.6);
        // }
      }

      // Fetch Expenses
      final expensesSnapshot = await FirebaseFirestore.instance
          .collection('expenses')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThanOrEqualTo: endOfDay)
          .get();

      double expenses = 0;
      Map<String, double> categoryExpenses = {};

      for (var doc in expensesSnapshot.docs) {
        final data = doc.data();
        final amount = (data['amount'] ?? 0).toDouble();
        final category = data['category'] ?? 'Other';

        expenses += amount;
        categoryExpenses[category] = (categoryExpenses[category] ?? 0) + amount;
      }

      // Calculate P&L
      final gross = sales - purchases;
      final net = gross - expenses;
      final margin = sales > 0 ? (net / sales) * 100 : 0;

      setState(() {
        totalSales = sales;
        totalPurchases = 0;
        totalExpenses = expenses;
        grossProfit = gross;
        netProfit = net;
        profitMargin = margin.toDouble();
        expenseBreakdown = categoryExpenses;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error generating P&L report: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate,
      firstDate: DateTime(2020),
      lastDate: toDate,
    );
    if (picked != null && picked != fromDate) {
      setState(() {
        fromDate = picked;
      });
      _generateReport();
    }
  }

  Future<void> _selectToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: toDate,
      firstDate: fromDate,
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != toDate) {
      setState(() {
        toDate = picked;
      });
      _generateReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isProfitable = netProfit > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profit & Loss Report',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          // Date Filter Section
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _selectFromDate,
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 20,
                                color: Colors.purple,
                              ),
                              SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'From Date',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(fromDate),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: _selectToDate,
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 20,
                                color: Colors.purple,
                              ),
                              SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'To Date',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(toDate),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: Icon(Icons.analytics, color: Colors.white),
                        label: Text(
                          'Generate Report',
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: _generateReport,
                      ),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 20,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          fromDate = DateTime.now().subtract(
                            Duration(days: 30),
                          );
                          toDate = DateTime.now();
                        });
                        _generateReport();
                      },
                      child: Text(
                        'This Month',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (isLoading)
            Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Net Profit Card
                    Container(
                      margin: EdgeInsets.all(16),
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isProfitable
                              ? [Colors.green, Colors.green[700]!]
                              : [Colors.red, Colors.red[700]!],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: (isProfitable ? Colors.green : Colors.red)
                                .withOpacity(0.3),
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isProfitable
                                    ? Icons.trending_up
                                    : Icons.trending_down,
                                color: Colors.white,
                                size: 32,
                              ),
                              SizedBox(width: 12),
                              Text(
                                isProfitable ? 'Net Profit' : 'Net Loss',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Text(
                            '₹${netProfit.abs().toStringAsFixed(2)}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Profit Margin: ${profitMargin.toStringAsFixed(2)}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Summary Cards
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryCard(
                                  'Total Sales',
                                  '₹${totalSales.toStringAsFixed(2)}',
                                  Icons.shopping_cart,
                                  Colors.blue,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _buildSummaryCard(
                                  'Total Expenses',
                                  '₹${totalExpenses.toStringAsFixed(2)}',
                                  Icons.receipt,
                                  Colors.red,
                                ),
                              ),
                              // Expanded(
                              //   child: _buildSummaryCard(
                              //     'Total Purchases',
                              //     '₹${totalPurchases.toStringAsFixed(2)}',
                              //     Icons.shopping_bag,
                              //     Colors.orange,
                              //   ),
                              // ),
                            ],
                          ),
                          // SizedBox(height: 12),
                          // Row(
                          //   children: [
                          //     Expanded(
                          //       child: _buildSummaryCard(
                          //         'Total Expenses',
                          //         '₹${totalExpenses.toStringAsFixed(2)}',
                          //         Icons.receipt,
                          //         Colors.red,
                          //       ),
                          //     ),
                          //     SizedBox(width: 12),
                          //     Expanded(
                          //       child: _buildSummaryCard(
                          //         'Gross Profit',
                          //         '₹${grossProfit.toStringAsFixed(2)}',
                          //         Icons.attach_money,
                          //         Colors.green,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // Expense Breakdown
                    if (expenseBreakdown.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Expense Breakdown',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.deepOrange[50],
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            'Category',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            'Amount',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            '%',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...expenseBreakdown.entries.map((entry) {
                                    double percentage = totalExpenses > 0
                                        ? (entry.value / totalExpenses) * 100
                                        : 0;
                                    return Container(
                                      padding: EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.grey[200]!,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Row(
                                              children: [
                                                Text(
                                                  _getCategoryIcon(entry.key),
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    entry.key,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              '₹${entry.value.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.deepOrange,
                                              ),
                                              textAlign: TextAlign.right,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1,
                                            child: Text(
                                              '${percentage.toStringAsFixed(1)}%',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                              textAlign: TextAlign.right,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24),
                    ],

                    // P&L Statement
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profit & Loss Statement',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            padding: EdgeInsets.all(20),
                            child: Column(
                              children: [
                                _buildPLRow(
                                  'Revenue (Sales)',
                                  totalSales,
                                  Colors.blue,
                                ),
                                Divider(height: 24),
                                // _buildPLRow('Less: Cost of Goods Sold', -totalPurchases, Colors.orange),
                                // SizedBox(height: 12),
                                // _buildPLRow('Gross Profit', grossProfit, Colors.green, isBold: true),
                                // Divider(height: 24),
                                _buildPLRow(
                                  'Less: Operating Expenses',
                                  -totalExpenses,
                                  Colors.red,
                                ),
                                SizedBox(height: 12),
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isProfitable
                                        ? Colors.green[50]
                                        : Colors.red[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: _buildPLRow(
                                    'Net Profit/Loss',
                                    netProfit,
                                    isProfitable ? Colors.green : Colors.red,
                                    isBold: true,
                                    isLarge: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPLRow(
    String label,
    double amount,
    Color color, {
    bool isBold = false,
    bool isLarge = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isLarge ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          '₹${amount.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isLarge ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getCategoryIcon(String category) {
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
}
