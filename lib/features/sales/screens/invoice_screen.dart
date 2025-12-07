import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

// INVOICE DETAILS SCREEN
class InvoiceDetailsScreen extends StatefulWidget {
  final String saleId;
  final Map<String, dynamic> saleData;

  const InvoiceDetailsScreen({
    super.key,
    required this.saleId,
    required this.saleData,
  });

  @override
  _InvoiceDetailsScreenState createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  bool isConnected = false;
  String connectedDevice = '';

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    try {
      final bool connected = await PrintBluetoothThermal.connectionStatus;
      setState(() {
        isConnected = connected;
      });
    } catch (e) {
      print('Error checking connection: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.saleData['items'] as List<dynamic>? ?? [];
    print(items);
    final date = (widget.saleData['date'] as Timestamp).toDate();
    final invoiceNumber =
        widget.saleData['invoiceId'] ??
        widget.saleId.substring(0, 8).toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Invoice Details',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: Icon(Icons.bluetooth),
            onPressed: () => _showBluetoothDevices(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Invoice Preview
            Container(
              margin: EdgeInsets.all(20),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Store Header
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'PK STORE',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Areechola',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Ph: +91 9645260526',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Divider(height: 24, thickness: 2),
                      ],
                    ),
                  ),

                  // Invoice Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Invoice #:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          Text(
                            invoiceNumber,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Date:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          Text(
                            DateFormat('dd MMM yyyy, hh:mm a').format(date),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Customer: ',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      Text(
                        widget.saleData['customerName'] ?? 'Walk-in',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 24),

                  // Items Table Header
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Item',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            'Qty',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Price',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Total',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),

                  // Items List
                  ...items.map((item) {
                    String unit = item['unit'] ?? 'qty';
                    String qtyDisplay = unit == 'qty'
                        ? '${item['quantity'].toInt()}'
                        : '${item['quantity']}kg';

                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              item['name'],
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              qtyDisplay,
                              style: TextStyle(fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '₹${item['price']}',
                              style: TextStyle(fontSize: 13),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '₹${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  Divider(height: 24, thickness: 1.5),

                  // Totals
                  _buildTotalRow(
                    'Subtotal:',
                    '₹${_calculateSubtotal(items).toStringAsFixed(2)}',
                    false,
                  ),
                  SizedBox(height: 8),
                  if (widget.saleData['totalAmount'] -
                          _calculateSubtotal(items) <
                      0) ...[
                    _buildTotalRow(
                      'Discount:',
                      '-₹${(_calculateSubtotal(items) - widget.saleData['totalAmount']).toStringAsFixed(2)}',
                      false,
                      color: Colors.red,
                    ),
                    SizedBox(height: 8),
                  ],
                  _buildTotalRow(
                    'Total:',
                    '₹${widget.saleData['totalAmount'].toStringAsFixed(2)}',
                    true,
                  ),
                  SizedBox(height: 8),
                  _buildTotalRow(
                    'Paid:',
                    '₹${widget.saleData['paidAmount'].toStringAsFixed(2)}',
                    false,
                    color: Colors.green,
                  ),

                  if (widget.saleData['pendingAmount'] > 0) ...[
                    SizedBox(height: 8),
                    _buildTotalRow(
                      'Pending:',
                      '₹${widget.saleData['pendingAmount'].toStringAsFixed(2)}',
                      false,
                      color: Colors.red,
                    ),
                  ],

                  Divider(height: 24, thickness: 2),

                  // Footer
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Thank You! Visit Again',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Powered by PK Store POS',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Print Button
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  if (isConnected)
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green[300]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Printer Connected',
                            style: TextStyle(
                              color: Colors.green[800],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange[300]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.bluetooth_disabled,
                            color: Colors.orange,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No Printer Connected',
                              style: TextStyle(
                                color: Colors.orange[800],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showBluetoothDevices(),
                            child: Text('Connect'),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.print, color: Colors.white),
                      label: Text(
                        'Print Invoice',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: isConnected ? () => _printInvoice() : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    String value,
    bool isBold, {
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? (isBold ? Colors.indigo : Colors.black),
          ),
        ),
      ],
    );
  }

  double _calculateSubtotal(List<dynamic> items) {
    return items.fold(
      0.0,
      (sum, item) => sum + (item['price'] * item['quantity']).toDouble(),
    );
  }

  Future<void> requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  Future<void> _showBluetoothDevices() async {
    try {
      await requestPermissions();
      final List<BluetoothInfo> devices =
          await PrintBluetoothThermal.pairedBluetooths;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Select Printer'),
          content: SizedBox(
            width: double.maxFinite,
            child: devices.isEmpty
                ? Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No paired Bluetooth devices found'),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: Icon(Icons.print, color: Colors.indigo),
                        title: Text(devices[index].name),
                        subtitle: Text(devices[index].macAdress),
                        onTap: () async {
                          Navigator.pop(context);
                          await _connectToDevice(devices[index]);
                        },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _connectToDevice(BluetoothInfo device) async {
    try {
      final bool connected = await PrintBluetoothThermal.connect(
        macPrinterAddress: device.macAdress,
      );

      setState(() {
        isConnected = connected;
        connectedDevice = device.name;
      });

      if (connected) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connected to ${device.name}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to connect'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _printInvoice() async {
    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please connect to a printer first'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      List<int> bytes = [];
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm58, profile);
      final int lineWidth = 32;

      final items = widget.saleData['items'] as List<dynamic>? ?? [];
      final date = (widget.saleData['date'] as Timestamp).toDate();
      final invoiceNumber =
          widget.saleData['invoiceId'] ??
          widget.saleId.substring(0, 8).toUpperCase();
      final currentDate = DateFormat('dd-MM-yyyy hh:mm a').format(date);

      // Helper function to add text
      Future<void> addText(String text, {bool center = false}) async {
        if (center) {
          int padding = ((lineWidth - text.length) / 2).floor();
          text = ' ' * padding + text;
        }
        bytes += generator.text(text);
      }

      // Header
      await addText('PK STORE', center: true);
      await addText('Areechola', center: true);
      await addText('Ph: +91 9645260526', center: true);
      await addText('');
      await addText('--------------------------------');
      await addText('TAX INVOICE', center: true);
      await addText('--------------------------------');

      // Invoice Details
      await addText('Invoice No: $invoiceNumber');
      await addText('Date: $currentDate');
      await addText(
        'Customer: ${widget.saleData['customerName'] ?? 'Walk-in'}',
      );

      await addText('');
      await addText('');
      await addText('--------------------------------');
      await addText('');
      await addText('Sl  Item     Rate    Qty  Total');
      await addText('--------------------------------');
      await addText('');

      // Items
      int slNo = 1;
      for (var item in items) {
        String fullName = item['name'] ?? '-';
        String unit = item['unit'] ?? 'qty';

        double rateValue = (item['price'] ?? 0).toDouble();
        double qtyValue = (item['quantity'] ?? 0).toDouble();
        double totalValue = rateValue * qtyValue;

        String rate = rateValue.toStringAsFixed(2).padLeft(6);
        String qty = unit == 'qty'
            ? qtyValue.toInt().toString().padLeft(5)
            : qtyValue.toStringAsFixed(2).padLeft(5);
        String total = totalValue.toStringAsFixed(2).padLeft(8);

        // Calculate column widths
        int slWidth = 3;
        int nameWidth = 10;

        // Split long names
        List<String> nameParts = [];
        String remainingName = fullName;

        while (remainingName.length > nameWidth) {
          int splitPos = remainingName.substring(0, nameWidth).lastIndexOf(' ');
          if (splitPos <= 0) splitPos = nameWidth;
          nameParts.add(remainingName.substring(0, splitPos));
          remainingName = remainingName.substring(splitPos).trim();
        }
        nameParts.add(remainingName);

        // First line with SL, name, and values
        String sl = slNo.toString().padRight(slWidth);
        String firstLine =
            '$sl${nameParts[0].padRight(nameWidth)}$rate$qty$total';
        await addText(firstLine);

        // Additional lines for wrapped names
        for (int i = 1; i < nameParts.length; i++) {
          String continuationLine = ' '.padRight(slWidth) + nameParts[i];
          await addText(continuationLine);
        }

        slNo++;
      }

      await addText('');
      await addText('--------------------------------');

      // Totals
      double subtotal = _calculateSubtotal(items);
      double discount = subtotal - widget.saleData['totalAmount'];

      String subtotalStr =
          'Subtotal:'.padRight(20) + subtotal.toStringAsFixed(2).padLeft(12);
      await addText(subtotalStr);

      if (discount > 0) {
        String discountStr =
            'Discount:'.padRight(20) +
            '(-) ${discount.toStringAsFixed(2)}'.padLeft(12);
        await addText(discountStr);
      }

      String totalStr =
          'Total:'.padRight(20) +
          widget.saleData['totalAmount'].toStringAsFixed(2).padLeft(12);
      await addText(totalStr);

      // String paidStr =
      //     'Paid:'.padRight(20) +
      //     widget.saleData['paidAmount'].toStringAsFixed(2).padLeft(12);
      // await addText(paidStr);

      // if (widget.saleData['pendingAmount'] > 0) {
      //   String pendingStr =
      //       'Pending:'.padRight(20) +
      //       widget.saleData['pendingAmount'].toStringAsFixed(2).padLeft(12);
      //   await addText(pendingStr);
      // }

      await addText('--------------------------------');

      // Footer
      await addText('');
      await addText('Thank You! Visit Again', center: true);

      

      bytes += generator.cut();

      // Print
      await PrintBluetoothThermal.writeBytes(bytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice printed successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Print error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}

// Update SalesScreen to navigate to InvoiceDetailsScreen after sale
// Add this in the _completeSale method after successful sale:
/*
Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => InvoiceDetailsScreen(
      saleId: docRef.id,
      saleData: {
        'invoiceId': invoiceId,
        'customerId': selectedCustomerId,
        'customerName': selectedCustomerName ?? 'Walk-in',
        'totalAmount': finalTotal,
        'paidAmount': paidAmount,
        'pendingAmount': pendingAmount,
        'items': cartItems,
        'date': Timestamp.now(),
      },
    ),
  ),
);
*/
