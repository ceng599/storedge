import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:storedge/firebase/cart_model.dart';
import 'package:storedge/screen/add_items.dart';
import '../component/producttile.dart';
import '../screen/cartpage.dart';
import 'custom_search.dart';

class ItemsPage extends StatefulWidget {
  final bool isAdmin;

  const ItemsPage({super.key, required this.isAdmin});

  @override
  State<ItemsPage> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<ItemsPage> {
  bool _isAdmin = false;
  final AdminService _adminService = AdminService();

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    final isAdmin = await _adminService.isCurrentUserAdmin();
    if (mounted) {
      setState(() {
        _isAdmin = isAdmin || widget.isAdmin;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: !_isAdmin ? FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const cartPage()),
        ),
        backgroundColor: Colors.black12,
        child: const Icon(Icons.shopping_bag),
      ) : null,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _isAdmin ? "Distributor Panel" : "StorEdge",
          style: const TextStyle(
            color: Color.fromARGB(255, 252, 242, 238),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              showSearch(
                context: context,
                delegate: CustomSearch(),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isAdmin)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddItemsPage(),
                      ),
                    );
                  },
                  child: const Text("Add New Product"),
                ),
              ),
            Expanded(
              child: Consumer<CartModel>(
                builder: (context, value, child) {
                  if (value.productitems.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return GridView.builder(
                    itemCount: value.productitems.length,
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final item = value.productitems[index];
                      return Producttile(
                        imageUrl: item['productImage'] ?? '',
                        name: item['productName'] ?? '',
                        tag: item['productTag'] ?? '',
                        amount: int.tryParse(item['productAmount'] ?? '0') ?? 0,
                        price: double.tryParse(item['productPrice'] ?? '0') ?? 0.0,
                        productId: item['productId'],
                        isAdmin: _isAdmin,
                        onAddToCart: _isAdmin
                            ? null
                            : () {
                                Provider.of<CartModel>(context, listen: false)
                                    .addItemToCart(index);
                              },
                        onDelete: _isAdmin
                            ? () async {
                                try {
                                  await Provider.of<CartModel>(context, listen: false)
                                      .deleteProduct(item['productId']);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Product deleted successfully')),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text('Error deleting product: $e')),
                                  );
                                }
                              }
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}