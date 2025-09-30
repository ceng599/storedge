import 'package:flutter/material.dart';

class Producttile extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String tag;
  final int amount;
  final double price;
  final String? productId;
  final bool isAdmin;
  final VoidCallback? onDelete;
  final VoidCallback? onAddToCart;
  
  const Producttile({
    Key? key,
    required this.imageUrl,
    required this.name,
    required this.tag,
    required this.amount,
    required this.price,
    required this.onAddToCart,
    this.productId,
    this.onDelete,
    this.isAdmin = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),),
      child: Column(
        children: [
              Expanded(child: SizedBox(
                height: 200,
                width: double.infinity,
                child: Image.network(imageUrl, fit:BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center (child: Icon(Icons.image_not_supported),);
                },),
              )),
              if (isAdmin)
                Positioned(right: 0,top: 0, 
                child: IconButton( icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  showDialog(context: context,
                   builder: (context) => AlertDialog(
                    title: const Text('Delete Product'),
                    content: const Text('Are you sure?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'),),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onDelete?.call();
                        },
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      )
                    ],
                   ));
                }),
                ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 18,),),
                    const SizedBox(height: 5,),
                    Text(tag, style: const TextStyle(color: Color.fromARGB(255, 119, 119, 119), fontSize: 12)),
                    const SizedBox(height: 5), 
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Rp$price', style: const TextStyle(fontSize: 12),),
                        Text('Stock: $amount',style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              Padding(padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onAddToCart,
                  child: const Text('Add to cart', style: TextStyle(fontSize: 14),)
                )
              )
              )
            ],
          ),
        );
    }
  }