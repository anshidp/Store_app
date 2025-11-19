import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddEditProductScreen extends StatefulWidget {
  final String? productId;
  final Map<String, dynamic>? productData;

  AddEditProductScreen({this.productId, this.productData});

  @override
  _AddEditProductScreenState createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.productData != null) {
      nameController.text = widget.productData!['name'] ?? '';
      categoryController.text = widget.productData!['category'] ?? '';
      priceController.text = widget.productData!['price']?.toString() ?? '';
      stockController.text = widget.productData!['stock']?.toString() ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.productId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Product' : 'Add Product', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: Center(
        child: Container(
          width: 600,
          padding: EdgeInsets.all(40),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.inventory_2, size: 60, color: Colors.indigo),
                SizedBox(height: 20),
                Text(
                  isEdit ? 'Edit Product Details' : 'Add New Product',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 30),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Price',
                    prefixText: '₹',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Stock',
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
                      backgroundColor: Colors.indigo,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _saveProduct,
                    child: Text(
                      isEdit ? 'Update Product' : 'Add Product',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (nameController.text.isEmpty || priceController.text.isEmpty || stockController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all required fields'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      final productData = {
        'name': nameController.text,
        'category': categoryController.text,
        'price': double.parse(priceController.text),
        'stock': int.parse(stockController.text),
      };

      if (widget.productId != null) {
        await FirebaseFirestore.instance.collection('products').doc(widget.productId).update(productData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Product updated successfully'), backgroundColor: Colors.green),
        );
      } else {
        await FirebaseFirestore.instance.collection('products').add(productData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Product added successfully'), backgroundColor: Colors.green),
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