import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pk_store/features/customers/screens/customers.dart';
import 'package:pk_store/features/sales/screens/invoice_screen.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  _SalesScreenState createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String customerType = 'walk-in';
  String? selectedCustomerId;
  String? selectedCustomerName;
  List<Map<String, dynamic>> cartItems = [];
  double discount = 0;
  double paidAmount = 0;
  final discountController = TextEditingController();
  final paidController = TextEditingController();

  String generateInvoiceId() {
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    String last8 = timestamp.toString().substring(
      timestamp.toString().length - 8,
    );
    return 'INV-$last8';
  }

  @override
  Widget build(BuildContext context) {
    double total = cartItems.fold(
      0,
      (sum, item) => sum + (item['price'] * item['quantity']),
    );
    double finalTotal = total - discount;
    double pendingAmount = finalTotal - paidAmount;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text('New Sale', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Customer Selection Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer Type',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                customerType = 'walk-in';
                                selectedCustomerId = null;
                                selectedCustomerName = null;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: customerType == 'walk-in'
                                    ? Colors.indigo
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: customerType == 'walk-in'
                                      ? Colors.indigo
                                      : Colors.grey[300]!,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Walk-in',
                                  style: TextStyle(
                                    color: customerType == 'walk-in'
                                        ? Colors.white
                                        : Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                customerType = 'daily';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: customerType == 'daily'
                                    ? Colors.indigo
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: customerType == 'daily'
                                      ? Colors.indigo
                                      : Colors.grey[300]!,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Daily Customer',
                                  style: TextStyle(
                                    color: customerType == 'daily'
                                        ? Colors.white
                                        : Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (customerType == 'daily') ...[
                      SizedBox(height: 12),
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SelectCustomerScreen(
                              onSelect: (id, name) {
                                setState(() {
                                  selectedCustomerId = id;
                                  selectedCustomerName = name;
                                });
                              },
                            ),
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.person, color: Colors.indigo),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  selectedCustomerName ?? 'Select Customer',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 14,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Add Product Button
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(
                          Icons.add_shopping_cart,
                          size: 24,
                          color: Colors.white,
                        ),
                        label: Text(
                          'Add Products',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SelectProductScreen(
                              onProductSelected: (productId, data, quantity) {
                                setState(() {
                                  cartItems.add({
                                    'productId': productId,
                                    'name': data['name'],
                                    'price': data['price'].toDouble(),
                                    'quantity': quantity,
                                    'unit': data['unit'] ?? 'qty',
                                  });
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade400,
                    ),
                    label: Text(
                      "Add customer",
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditCustomerScreen(),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
              ],
            ),

            // Cart Items
            Expanded(
              child: cartItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Cart is empty',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Tap "Add Products" to get started',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        String unit = item['unit'] ?? 'qty';
                        String quantityDisplay = unit == 'qty'
                            ? '${item['quantity'].toInt()}'
                            : '${item['quantity']} kg';

                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'],
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '₹${item['price']} × $quantityDisplay',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(width: 12),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    cartItems.removeAt(index);
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            // Total Section
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtotal:', style: TextStyle(fontSize: 15)),
                      Text(
                        '₹${total.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Discount:', style: TextStyle(fontSize: 15)),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          controller: discountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.right,
                          decoration: InputDecoration(
                            hintText: '0',
                            prefixText: '₹',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              discount = double.tryParse(value) ?? 0;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '₹${finalTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Paid:', style: TextStyle(fontSize: 15)),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          controller: paidController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.right,
                          decoration: InputDecoration(
                            hintText: '0',
                            prefixText: '₹',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              paidAmount = double.tryParse(value) ?? 0;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  if (pendingAmount > 0) ...[
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pending:',
                          style: TextStyle(fontSize: 15, color: Colors.red),
                        ),
                        Text(
                          '₹${pendingAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 20),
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
                      onPressed: cartItems.isEmpty
                          ? null
                          : () => _completeSale(finalTotal, pendingAmount),
                      child: Text(
                        'Complete Sale',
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
          ],
        ),
      ),
    );
  }

  Future<void> _completeSale(double finalTotal, double pendingAmount) async {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add items to cart'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    String invoiceId = 'INV-${DateTime.now().millisecondsSinceEpoch}';
    try {
      final doc = FirebaseFirestore.instance.collection('sales').doc();

      doc.set({
        'invoiceId': invoiceId,
        'customerId': selectedCustomerId,
        'customerName': selectedCustomerName ?? 'Walk-in',
        'totalAmount': finalTotal,
        'paidAmount': paidAmount,
        'pendingAmount': pendingAmount,
        'items': cartItems,
        'date': DateTime.now(),
      });

      for (var item in cartItems) {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(item['productId'])
            .update({'stock': FieldValue.increment(-item['quantity'])});
      }

      if (paidAmount > 0) {
        await FirebaseFirestore.instance.collection('collections').add({
          'customerId': selectedCustomerId,
          'amountPaid': paidAmount,
          'paymentMode': 'cash',
          'date': DateTime.now(),
        });
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => InvoiceDetailsScreen(
            saleId: doc.id,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sale completed successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}

// SELECT PRODUCT SCREEN
class SelectProductScreen extends StatefulWidget {
  final Function(String productId, Map<String, dynamic> data, double quantity)
  onProductSelected;

  const SelectProductScreen({super.key, required this.onProductSelected});

  @override
  _SelectProductScreenState createState() => _SelectProductScreenState();
}

class _SelectProductScreenState extends State<SelectProductScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Product',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20),
            color: Colors.white,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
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
                          Icons.inventory_2_outlined,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final products = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toLowerCase();
                  return searchQuery.isEmpty || name.contains(searchQuery);
                }).toList();

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No products match your search',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: EdgeInsets.all(20),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 13,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final data = product.data() as Map<String, dynamic>;
                    bool isLowStock = (data['stock'] ?? 0) <= 5;
                    String unit = data['unit'] ?? 'qty';
                    String unitLabel = unit == 'qty' ? 'pcs' : 'kg';

                    return InkWell(
                      onTap: () => _selectProduct(product.id, data),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isLowStock
                                ? Colors.red[300]!
                                : Colors.grey[300]!,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: isLowStock
                                    ? Colors.red[50]
                                    : Colors.indigo[50],
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  unit == 'weight'
                                      ? Icons.scale
                                      : Icons.inventory_2,
                                  size: 50,
                                  color: isLowStock
                                      ? Colors.red[300]
                                      : Colors.indigo[300],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['name'] ?? 'Unknown',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      data['category'] ?? 'N/A',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                    ),

                                    Text(
                                      '₹${data['price']}/${unit == 'weight' ? 'kg' : 'pc'}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isLowStock
                                            ? Colors.red[50]
                                            : Colors.green[50],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Stock: ${data['stock']} $unitLabel',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isLowStock
                                                  ? Colors.red
                                                  : Colors.green[800],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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

  void _selectProduct(String productId, Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddQuantityScreen(
          productName: data['name'],
          price: data['price'].toDouble(),
          unit: data['unit'] ?? 'qty',
          onAdd: (quantity) {
            widget.onProductSelected(productId, data, quantity);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}

// ADD QUANTITY SCREEN WITH WEIGHT SUPPORT
class AddQuantityScreen extends StatefulWidget {
  final String productName;
  final double price;
  final String unit;
  final Function(double quantity) onAdd;

  const AddQuantityScreen({
    super.key,
    required this.productName,
    required this.price,
    required this.unit,
    required this.onAdd,
  });

  @override
  _AddQuantityScreenState createState() => _AddQuantityScreenState();
}

class _AddQuantityScreenState extends State<AddQuantityScreen> {
  double quantity = 1.0;
  final TextEditingController quantityController = TextEditingController(
    text: '1.0',
  );

  @override
  void initState() {
    super.initState();
    if (widget.unit == 'qty') {
      quantity = 1.0;
      quantityController.text = '1';
    } else {
      quantity = 0.5;
      quantityController.text = '0.5';
    }
  }

  void _incrementQuantity() {
    setState(() {
      if (widget.unit == 'qty') {
        quantity += 1;
        quantityController.text = quantity.toInt().toString();
      } else {
        quantity += 0.25;
        quantityController.text = quantity.toStringAsFixed(2);
      }
    });
  }

  void _decrementQuantity() {
    setState(() {
      if (widget.unit == 'qty') {
        if (quantity > 1) {
          quantity -= 1;
          quantityController.text = quantity.toInt().toString();
        }
      } else {
        if (quantity > 0.25) {
          quantity -= 0.25;
          quantityController.text = quantity.toStringAsFixed(2);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isWeight = widget.unit == 'weight';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add ${isWeight ? 'Weight' : 'Quantity'}',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.productName,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '₹${widget.price.toStringAsFixed(2)} per ${isWeight ? 'kg' : 'piece'}',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            SizedBox(height: 40),
            Text(
              isWeight ? 'Weight (kg)' : 'Quantity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(Icons.remove_circle_outline, size: 40),
                  color: Colors.indigo,
                  onPressed: _decrementQuantity,
                ),
                SizedBox(width: 20),
                Container(
                  width: 150,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.indigo[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: quantityController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: isWeight,
                    ),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      suffix: Text(
                        isWeight ? ' kg' : '',
                        style: TextStyle(fontSize: 20, color: Colors.indigo),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        if (isWeight) {
                          quantity = double.tryParse(value) ?? 0.25;
                          if (quantity < 0.25) quantity = 0.25;
                        } else {
                          quantity = (int.tryParse(value) ?? 1).toDouble();
                          if (quantity < 1) quantity = 1;
                        }
                      });
                    },
                  ),
                ),
                SizedBox(width: 20),
                IconButton(
                  icon: Icon(Icons.add_circle_outline, size: 40),
                  color: Colors.indigo,
                  onPressed: _incrementQuantity,
                ),
              ],
            ),
            if (isWeight) ...[
              SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _quickWeightButton('250g', 0.25),
                  _quickWeightButton('500g', 0.5),
                  _quickWeightButton('1kg', 1.0),
                  _quickWeightButton('2kg', 2.0),
                  _quickWeightButton('5kg', 5.0),
                ],
              ),
            ],
            SizedBox(height: 40),
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '₹${(widget.price * quantity).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  widget.onAdd(quantity);
                },
                child: Text(
                  'Add to Cart',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickWeightButton(String label, double value) {
    bool isSelected = (quantity - value).abs() < 0.01;
    return InkWell(
      onTap: () {
        setState(() {
          quantity = value;
          quantityController.text = value.toString();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.indigo : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.indigo : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// SELECT CUSTOMER SCREEN (Placeholder - implement based on your needs)
class SelectCustomerScreen extends StatefulWidget {
  final Function(String id, String name) onSelect;

  const SelectCustomerScreen({super.key, required this.onSelect});

  @override
  _SelectCustomerScreenState createState() => _SelectCustomerScreenState();
}

class _SelectCustomerScreenState extends State<SelectCustomerScreen> {
  String searchQuery = '';
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9FAFB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Select Customer',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Color(0xFF1F2937),
          ),
        ),
        iconTheme: IconThemeData(color: Color(0xFF1F2937)),
      ),
      body: Column(
        children: [
          // Modern Search Bar
          Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: searchController,
                style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
                decoration: InputDecoration(
                  hintText: 'Search by name or phone...',
                  hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 15),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Color(0xFF6B7280),
                    size: 22,
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: Color(0xFF9CA3AF),
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              searchController.clear();
                              searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
              ),
            ),
          ),
          // Customer List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('customers')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF6366F1),
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Color(0xFFF3F4F6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.people_outline_rounded,
                            size: 60,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'No customers found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add your first customer to get started',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Filter customers based on search query
                final filteredCustomers = snapshot.data!.docs.where((customer) {
                  final data = customer.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toLowerCase();
                  final phone = (data['phone'] ?? '').toLowerCase();
                  return searchQuery.isEmpty ||
                      name.contains(searchQuery) ||
                      phone.contains(searchQuery);
                }).toList();

                if (filteredCustomers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Color(0xFFF3F4F6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.search_off_rounded,
                            size: 60,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'No results found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Try searching with a different term',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  itemCount: filteredCustomers.length,
                  itemBuilder: (context, index) {
                    final customer = filteredCustomers[index];
                    final data = customer.data() as Map<String, dynamic>;
                    final name = data['name'] ?? 'Unknown';
                    final phone = data['phone'];

                    // Generate consistent color based on name
                    final colors = [
                      [
                        Color(0xFF6366F1),
                        Color(0xFF8B5CF6),
                      ], // Indigo to Purple
                      [Color(0xFF3B82F6), Color(0xFF06B6D4)], // Blue to Cyan
                      [Color(0xFFEC4899), Color(0xFFF43F5E)], // Pink to Rose
                      [Color(0xFF10B981), Color(0xFF14B8A6)], // Green to Teal
                      [Color(0xFFF59E0B), Color(0xFFF97316)], // Amber to Orange
                    ];
                    final colorPair =
                        colors[name.hashCode.abs() % colors.length];

                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20,
                            offset: Offset(0, 4),
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            widget.onSelect(customer.id, name);
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Row(
                              children: [
                                // Modern Avatar with Initial
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: colorPair,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorPair[0].withOpacity(0.3),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      name.isNotEmpty
                                          ? name[0].toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),

                                // Text Content
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 17,
                                          color: Color(0xFF1F2937),
                                          letterSpacing: 0.1,
                                        ),
                                      ),
                                     
                                    ],
                                  ),
                                ),

                                // Modern chevron with subtle background
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF3F4F6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: Color(0xFF9CA3AF),
                                    size: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
}
