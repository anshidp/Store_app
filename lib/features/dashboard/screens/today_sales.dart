import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TodaySalesScreen extends StatelessWidget {
  const TodaySalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Today\'s Sales',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sales')
            .where('date', isGreaterThanOrEqualTo: startOfDay)
            .where('date', isLessThanOrEqualTo: endOfDay)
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
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No sales today',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final sales = snapshot.data!.docs;
          double totalAmount = 0;
          double totalPaid = 0;
          double totalPending = 0;

          for (var sale in sales) {
            final data = sale.data() as Map<String, dynamic>;
            totalAmount += (data['totalAmount'] ?? 0).toDouble();
            totalPaid += (data['paidAmount'] ?? 0).toDouble();
            totalPending += (data['pendingAmount'] ?? 0).toDouble();
          }

          return Column(
            children: [
              // Summary Header
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green, Colors.green[700]!],
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('EEEE, MMMM dd, yyyy').format(now),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeaderSummary(
                            'Total Sales',
                            '₹${totalAmount.toStringAsFixed(2)}',
                          ),
                        ),
                        Container(width: 1, height: 40, color: Colors.white30),
                        Expanded(
                          child: _buildHeaderSummary(
                            'Collected',
                            '₹${totalPaid.toStringAsFixed(2)}',
                          ),
                        ),
                        Container(width: 1, height: 40, color: Colors.white30),
                        Expanded(
                          child: _buildHeaderSummary(
                            'Pending',
                            '₹${totalPending.toStringAsFixed(2)}',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${sales.length} ${sales.length == 1 ? "Transaction" : "Transactions"}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Sales Table
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(15),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          padding: EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Expanded(
                              //   flex: 1,
                              //   child: Text(
                              //     'Time',
                              //     style: TextStyle(
                              //       fontWeight: FontWeight.bold,
                              //       fontSize: 13,
                              //     ),
                              //   ),
                              // ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Customer',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Items',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Total',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Paid',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Pending',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                              
                            ],
                          ),
                        ),
                        // Table Rows
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: sales.length,
                          itemBuilder: (context, index) {
                            final sale = sales[index];
                            final data = sale.data() as Map<String, dynamic>;
                            final date = (data['date'] as Timestamp).toDate();
                            final items = data['items'] as List<dynamic>? ?? [];

                            return Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: index < sales.length - 1
                                      ? BorderSide(color: Colors.grey[200]!)
                                      : BorderSide.none,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Expanded(
                                  //   flex: 1,
                                  //   child: Text(
                                  //     DateFormat('hh:mm a').format(date),
                                  //     style: TextStyle(fontSize: 13),
                                  //   ),
                                  // ),
                                  Expanded(
                                    flex: 1,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data['customerName'] ?? 'Walk-in',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      items
                                          .map(
                                            (item) =>
                                                '${item['name']} (${item['quantity']})',
                                          )
                                          .join(', '),
                                      style: TextStyle(fontSize: 12),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      '₹${data['totalAmount'].toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      '₹${data['paidAmount'].toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.green,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      '₹${data['pendingAmount'].toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: data['pendingAmount'] > 0
                                            ? Colors.red
                                            : Colors.grey,
                                        fontWeight: data['pendingAmount'] > 0
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  // SizedBox(
                                  //   width: 50,
                                  //   child: IconButton(
                                  //     icon: Icon(
                                  //       Icons.info_outline,
                                  //       size: 18,
                                  //       color: Colors.indigo,
                                  //     ),
                                  //     onPressed: () =>
                                  //         _showSaleDetails(context, data),
                                  //   ),
                                  // ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderSummary(String title, String value) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.white70, fontSize: 13)),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showSaleDetails(BuildContext context, Map<String, dynamic> data) {
    final items = data['items'] as List<dynamic>? ?? [];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sale Details'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Customer: ${data['customerName'] ?? 'Walk-in'}',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 16),
              Text('Items:', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              ...items.map(
                (item) => Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${item['name']} - ₹${item['price']} × ${item['quantity']} = ₹${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                  ),
                ),
              ),
              Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '₹${data['totalAmount'].toStringAsFixed(2)}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Paid Amount:'),
                  Text(
                    '₹${data['paidAmount'].toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pending Amount:'),
                  Text(
                    '₹${data['pendingAmount'].toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
