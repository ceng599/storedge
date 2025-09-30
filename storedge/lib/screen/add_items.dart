import 'dart:io';
import 'package:flutter/foundation.dart' show Uint8List, kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';
import 'package:storedge/firebase/cart_model.dart';

class AddItemsPage extends StatefulWidget {
  const AddItemsPage({super.key});

  @override
  State<AddItemsPage> createState() => AddItemsPageState();
}

class AddItemsPageState extends State<AddItemsPage> {
  XFile? _image;
  Uint8List? _webImage;
  final _nameController = TextEditingController();
  final _tagController = TextEditingController();
  final _amountController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        _image = image;
      });
      
      if (kIsWeb) {
        _webImage = await image.readAsBytes();
      }
    }
  }

  Future<String?> _uploadImage() async {
    if (_image == null) return null;
    
    try {
      final storageRef = FirebaseStorage.instance.ref();
      final imageRef = storageRef.child('product_images/${DateTime.now().millisecondsSinceEpoch}.jpg');

      if (kIsWeb) {
        await imageRef.putData(_webImage!);
      } else {
        await imageRef.putFile(File(_image!.path));
      }
      
      return await imageRef.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

Future<void> _saveProduct() async {

  setState(() => _isLoading = true);
  final cartModel = Provider.of<CartModel>(context, listen: false);

  try {
    final imageUrl = await _uploadImage();
    if (imageUrl == null) throw Exception('Failed to upload image');

    final product = {
      'productImage': imageUrl,
      'productName': _nameController.text,
      'productTag': _tagController.text,
      'productAmount': _amountController.text,
      'productPrice': _priceController.text,
    };

    await cartModel.addProduct(product);
    if (!mounted) return;
    Navigator.pop(context);

  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error saving product: $e')),
    );
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}

  Widget _buildImagePreview() {
    if (_image == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 40, color: Colors.grey),
            SizedBox(height: 8),
            Text('Add Picture', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (kIsWeb) {
      return _webImage != null 
        ? Image.memory(_webImage!, fit: BoxFit.cover)
        : const CircularProgressIndicator();
    }

    return Image.file(File(_image!.path), fit: BoxFit.cover);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    _amountController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Items'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: _buildImagePreview(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Insert Name',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _tagController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Insert Tag',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Insert Amount',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Insert Price',
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProduct,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text(
                        'Add Items',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
      )
    );
  }
}