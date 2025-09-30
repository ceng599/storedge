import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:storedge/firebase/cart_model.dart';

class cartPage extends StatelessWidget {
  const cartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(
        'Cart',
        style: TextStyle(
          color: Colors.white
        ),
        )),
        body: Consumer<CartModel>(builder: (context,value,child){
            if (value.cartItems.isEmpty){
              return const Center(
                child: Text('Your Cart is empty'),
              );
            }
            return Column(
              children: [
                Expanded(child: ListView.builder(
                  itemCount: value.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = value.cartItems [index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        leading: Image.network(
                          item['productImage'],
                          width: 40, height: 40, fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
                        ),
                        title: Text(item['productName']),
                        subtitle: Text('Price: Rp${item['productPrice']}'),
                        trailing: IconButton(onPressed: () {value.removeItemFromCart(index);}, icon: const Icon(Icons.delete)),
                      ),
                    );
                  }),
                ),
               Padding(padding: const EdgeInsets.all(12.0),
               child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:', style: TextStyle(fontSize: 20),),
                  Text('Rp${value.calculateTotal()}',style: const TextStyle(fontSize: 20),)
                ],
              ),
            )
          ],
        );
      }
    )
   );     
  }
}
           