import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// COLLECTION REPORT SCREEN
class CollectionReportScreen extends StatefulWidget {
  @override
  _CollectionReportScreenState createState() => _CollectionReportScreenState();
}

class _CollectionReportScreenState extends State<CollectionReportScreen> {
  DateTime fromDate = DateTime.now().subtract(Duration(days: 7));
  DateTime toDate = DateTime.now();
  double totalCollected = 0;
  int numberOfCollections = 0;
  List<Map<String, dynamic>> collections = [];
  Map<String, double> customerWiseCollections = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _generateReport();
  }

  Future<void> _generateReport() async {
    setState(() => isLoading = true);
    
    final startOfDay = DateTime(fromDate.year, fromDate.month, fromDate.day);
    final endOfDay = DateTime(toDate.year, toDate.month, toDate.day, 23, 59, 59);

    try {
      final collectionsSnapshot = await FirebaseFirestore.instance
          .collection('collections')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThanOrEqualTo: endOfDay)
          .orderBy('date', descending: true)
          .get();

      double total = 0;
      List<Map<String, dynamic>> collectionList = [];
      Map<String, double> customerMap = {};

      for (var doc in collectionsSnapshot.docs) {
        final data = doc.data();
        final amount = (data['amountPaid'] ?? 0).toDouble();
        total += amount;

        // Get customer name from sales collection if customerId exists
        String customerName = 'Walk-in';
        if (data['customerId'] != null) {
          final customerDoc = await FirebaseFirestore.instance
              .collection('customers')
              .doc(data['customerId'])
              .get();
          if (customerDoc.exists) {
            customerName = customerDoc.data()?['name'] ?? 'Unknown';
          }
        }

        collectionList.add({
          'date': (data['date'] as Timestamp).toDate(),
          'customerName': customerName,
          'amountPaid': amount,
          'paymentMode': data['paymentMode'] ?? 'cash',
        });

        // Customer-wise collection
        customerMap[customerName] = (customerMap[customerName] ?? 0) + amount;
      }

      setState(() {
        totalCollected = total;
        numberOfCollections = collectionList.length;
        collections = collectionList;
        customerWiseCollections = customerMap;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error generating collection report: $e');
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Collection Report', style: TextStyle(fontWeight: FontWeight.w600,color: Colors.white)),
        backgroundColor: Colors.green,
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
                              Icon(Icons.calendar_today, size: 20, color: Colors.green),
                              SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('From Date', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                  SizedBox(height: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(fromDate),
                                    style: TextStyle(fontWeight: FontWeight.w600),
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
                              Icon(Icons.calendar_today, size: 20, color: Colors.green),
                              SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('To Date', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                  SizedBox(height: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(toDate),
                                    style: TextStyle(fontWeight: FontWeight.w600),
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
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: Icon(Icons.search,color: Colors.white,),
                    label: Text('Generate Report',style: TextStyle(color: Colors.white),),
                    onPressed: _generateReport,
                  ),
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
                    // Summary Cards
                    Container(
                      padding: EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSummaryCard(
                              'Total Collected',
                              '₹${totalCollected.toStringAsFixed(2)}',
                              Icons.payments,
                              Colors.green,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: _buildSummaryCard(
                              'Collections',
                              '$numberOfCollections',
                              Icons.receipt_long,
                              Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Customer-wise Collections
                    if (customerWiseCollections.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customer-wise Collections',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                                      color: Colors.green[50],
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text('Customer', style: TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...customerWiseCollections.entries.map((entry) {
                                    return Container(
                                      padding: EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Text(entry.key, style: TextStyle(fontWeight: FontWeight.w500)),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              '₹${entry.value.toStringAsFixed(2)}',
                                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                              textAlign: TextAlign.right,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24),
                    ],

                    // All Collections Table
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'All Collections',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: collections.isEmpty
                                ? Padding(
                                    padding: EdgeInsets.all(40),
                                    child: Center(
                                      child: Text('No collections found', style: TextStyle(color: Colors.grey[600])),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(flex: 2, child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                            Expanded(flex: 2, child: Text('Customer', style: TextStyle(fontWeight: FontWeight.bold))),
                                            Expanded(flex: 2, child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                                            Expanded(flex: 2, child: Text('Mode', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                                          ],
                                        ),
                                      ),
                                      ...collections.map((collection) {
                                        return Container(
                                          padding: EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 2,
                                                child: Text(
                                                  DateFormat('dd MMM yyyy').format(collection['date']),
                                                  style: TextStyle(fontSize: 13),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Text(collection['customerName'], style: TextStyle(fontSize: 13)),
                                              ),
                                              Expanded(
                                                flex: 2,
                                                child: Text(
                                                  '₹${collection['amountPaid'].toStringAsFixed(2)}',
                                                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green),
                                                  textAlign: TextAlign.right,
                                                ),
                                              ),
                                              Padding(padding: EdgeInsets.only(left: 10)),
                                              Expanded(
                                                flex: 2,
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue[50],
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    collection['paymentMode'].toString().toUpperCase(),
                                                    style: TextStyle(fontSize: 11, color: Colors.blue[800], fontWeight: FontWeight.w600),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}