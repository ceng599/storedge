import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:storedge/firebase/cart_model.dart';
import '../component/producttile.dart';

class CustomSearch extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Consumer<CartModel>(
      builder: (context, value, child) {
        final suggestions = value.productitems.where((product) {
          final productName = product['productName'].toString().toLowerCase();
          final productTag = product['productTag'].toString().toLowerCase();
          final searchQuery = query.toLowerCase();
          return productName.contains(searchQuery) ||
              productTag.contains(searchQuery);
        }).toList();

        return GridView.builder(
          itemCount: suggestions.length,
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1 / 1.2,
          ),
          itemBuilder: (product, index) {
            final item = suggestions[index];
            return Producttile(
              imageUrl: item['productImage'] ?? '',
              name: item['productName'] ?? '',
              tag: item['productTag'] ?? '',
              amount: int.tryParse(item['productAmount'] ?? '0') ?? 0,
              price: double.tryParse(item['productPrice'] ?? '0') ?? 0.0,
              onAddToCart: () {
                final originalIndex = value.productitems.indexWhere((p) => ['productId'] == item ['productId']);
                if (originalIndex !=-1){
                  Provider.of<CartModel>(context, listen: false).addItemToCart(originalIndex);
                }
              },
            );
          },
        );
      },
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        border: InputBorder.none,
      ),
    );
  }
}