import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pk_store/features/collections/screens/collection.dart';
import 'package:pk_store/features/customers/screens/customers.dart';
import 'package:pk_store/features/dashboard/screens/today_sales.dart';
import 'package:pk_store/features/expenses/screens/expense_screen.dart';
import 'package:pk_store/features/products/screens/products.dart';
import 'package:pk_store/features/reports/screens/profit_and_loss_report.dart';
import 'package:pk_store/features/reports/screens/report_screen.dart';
import 'package:pk_store/features/sales/screens/sale_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double totalSales = 0;
  double pendingAmount = 0;
  int lowStockCount = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => isLoading = true);
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    try {
      final salesToday = await FirebaseFirestore.instance
          .collection('sales')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThanOrEqualTo: endOfDay)
          .get();

      double sales = 0;
      double pending = 0;
      for (var doc in salesToday.docs) {
        sales += (doc.data()['totalAmount'] ?? 0).toDouble();
        pending += (doc.data()['pendingAmount'] ?? 0).toDouble();
      }

      final lowStock = await FirebaseFirestore.instance
          .collection('products')
          .where('stock', isLessThanOrEqualTo: 5)
          .get();

      setState(() {
        totalSales = sales;
        pendingAmount = pending;
        lowStockCount = lowStock.docs.length;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error loading dashboard data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadDashboardData),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today\'s Overview',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (ctx) => TodaySalesScreen(),
                            ),
                          ),
                          child: _buildMetricCard(
                            'Total Sales',
                            '₹${totalSales.toStringAsFixed(2)}',
                            Icons.trending_up,
                            Colors.green,
                            Colors.green[50]!,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: _buildMetricCard(
                          'Pending',
                          '₹${pendingAmount.toStringAsFixed(2)}',
                          Icons.schedule,
                          Colors.orange,
                          Colors.orange[50]!,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  _buildMetricCard(
                    'Low Stock Alert',
                    '$lowStockCount Products',
                    Icons.warning_amber,
                    Colors.red,
                    Colors.red[50]!,
                  ),
                  SizedBox(height: 40),
                  Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 20),
                  _buildActionButton(
                    context,
                    'New Sale',
                    'Create a new sale transaction',
                    Icons.point_of_sale,
                    Colors.indigo,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SalesScreen()),
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildActionButton(
                    context,
                    'Collections',
                    'Manage pending payments',
                    Icons.payment,
                    Colors.teal,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CollectionScreen(),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildActionButton(
                    context,
                    'Products',
                    'Manage inventory and stock',
                    Icons.inventory_2,
                    Colors.purple,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProductsScreen()),
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildActionButton(
                    context,
                    'Customers',
                    'View and manage customers',
                    Icons.people,
                    Colors.blue,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CustomersScreen(),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildActionButton(
                    context,
                    'Reports',
                    'View sales reports and analytics',
                    Icons.assessment,
                    Colors.deepOrange,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ReportsPage()),
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildActionButton(
                    context,
                    'Expenses',
                    'Track daily business expenses',
                    Icons.receipt_long,
                    Colors.deepOrange,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ExpensesScreen()),
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildActionButton(
                    context,
                    'Profit & Loss',
                    'View profit and loss analysis',
                    Icons.analytics,
                    Colors.purple,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfitLossScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
