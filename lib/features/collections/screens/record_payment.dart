import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RecordPaymentScreen extends StatefulWidget {
  final String saleId;
  final Map<String, dynamic> saleData;

  const RecordPaymentScreen({
    super.key,
    required this.saleId,
    required this.saleData,
  });

  @override
  _RecordPaymentScreenState createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final paymentController = TextEditingController();
  double paymentAmount = 0;
  String selectedPaymentMethod = 'cash';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Record Payment',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Center(
        child: Container(
          width: 500,
          padding: EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.payment, size: 60, color: Colors.green),
              SizedBox(height: 20),
              Text(
                widget.saleData['customerName'] ?? 'Unknown',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 40),

              // Pending Amount Display
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pending Amount:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '₹${widget.saleData['pendingAmount'].toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Payment Amount Input
              TextField(
                controller: paymentController,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 18),
                decoration: InputDecoration(
                  labelText: 'Payment Amount',
                  prefixText: '₹',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                onChanged: (value) {
                  setState(() {
                    paymentAmount = double.tryParse(value) ?? 0;
                  });
                },
              ),
              SizedBox(height: 30),

              // Payment Method Selection
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Method',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              selectedPaymentMethod = 'cash';
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: selectedPaymentMethod == 'cash'
                                  ? Colors.green
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selectedPaymentMethod == 'cash'
                                    ? Colors.green
                                    : Colors.grey[300]!,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.money,
                                  size: 32,
                                  color: selectedPaymentMethod == 'cash'
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Cash',
                                  style: TextStyle(
                                    color: selectedPaymentMethod == 'cash'
                                        ? Colors.white
                                        : Colors.grey[700],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              selectedPaymentMethod = 'g-pay';
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: selectedPaymentMethod == 'g-pay'
                                  ? Colors.blue
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selectedPaymentMethod == 'g-pay'
                                    ? Colors.blue
                                    : Colors.grey[300]!,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet,
                                  size: 32,
                                  color: selectedPaymentMethod == 'g-pay'
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'G-Pay',
                                  style: TextStyle(
                                    color: selectedPaymentMethod == 'g-pay'
                                        ? Colors.white
                                        : Colors.grey[700],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 30),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _submitPayment(),
                  child: Text(
                    'Submit Payment',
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

  Future<void> _submitPayment() async {
    if (paymentAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (paymentAmount > widget.saleData['pendingAmount']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment amount cannot exceed pending amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      double newPaidAmount = widget.saleData['paidAmount'] + paymentAmount;
      double newPendingAmount = widget.saleData['totalAmount'] - newPaidAmount;

      await FirebaseFirestore.instance
          .collection('sales')
          .doc(widget.saleId)
          .update({
            'paidAmount': newPaidAmount,
            'pendingAmount': newPendingAmount,
          });

      await FirebaseFirestore.instance.collection('collections').add({
        'saleId': widget.saleId,
        'customerId': widget.saleData['customerId'],
        'customerName': widget.saleData['customerName'],
        'amountPaid': paymentAmount,
        'paymentMode': selectedPaymentMethod,
        'date': DateTime.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment recorded successfully via ${selectedPaymentMethod == 'cash' ? 'Cash' : 'G-Pay'}',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}
