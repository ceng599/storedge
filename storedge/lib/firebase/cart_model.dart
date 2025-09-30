import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartModel  extends ChangeNotifier{
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _productitems =[];
  final List _cartitems = [];

  CartModel(){
    _fetchproducts();
  }

  Future<void> _fetchproducts() async{
    try {
      final QuerySnapshot snapshot = await _firestore.collection('products').get();
      _productitems = snapshot.docs.map((doc){
        final data = doc.data() as Map<String, dynamic>;
        return{
          'productId' : doc.id,
          'productImage' : data['productImage'] ?? '',
          'productName' : data['productName'] ?? '',
          'productTag' : data['productTag'] ?? '',
          'productAmount' : data['productAmount'] ?? '0',
          'productPrice' : data['productPrice'] ?? '0',
        };
      }).toList();
      notifyListeners();
    } catch (e) {
      print('Error fetching products: $e');
    }
  }

  Future<void> addProduct(Map<String, dynamic> product) async{
    try{
      await _firestore.collection('products').add({
        'productImage': product['productImage'],
        'productName': product['productName'],
        'productTag': product['productTag'],
        'productAmount': product['productAmount'],
        'productPrice': product['productPrice'],
        'createdAt' : FieldValue.serverTimestamp(),
      });
      await _fetchproducts();
    } catch (e) {
      print('Error adding product: $e');
    }
  }
  
  Future<void> updateProduct(String productId, Map<String, dynamic> updates) async{
    try{
      await _firestore.collection('products').doc(productId).update(updates);
      await _fetchproducts();
    } catch (e){
      print('Error updating product : $e');
    }
  }

  Future<void> deleteProduct(String productId) async{
    try{
      await _firestore.collection('products').doc(productId).delete();
      await _fetchproducts();
      notifyListeners();
    } catch (e){
      print('Error deleting product: $e');
      rethrow;
    }
  }

  List<Map<String, dynamic>> get productitems => _productitems;
  List get cartItems => _cartitems;

  void addItemToCart(int index){
    _cartitems.add(_productitems[index]);
    notifyListeners();
  }

  void removeItemFromCart(int index){
    _cartitems.removeAt(index);
    notifyListeners();
  }

  String calculateTotal(){
    double totalPrice = 0;
    for (var item in _cartitems){
      totalPrice += double.parse(item['productPrice'].toString());
    }
    return totalPrice.toStringAsFixed(2);
  }
}

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  Future<bool> isCurrentUserAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    
    try {
      final docSnapshot = await _firestore
          .collection('admins')
          .doc(user.uid)
          .get();
          
      return docSnapshot.exists;
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }
  
  Future<void> addAdmin(String uid) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw Exception('Not authenticated');
      
      // Verify current user is admin before allowing to add new admin
      if (!await isCurrentUserAdmin()) {
        throw Exception('Only admins can add other admins');
      }
      
      await _firestore.collection('admins').doc(uid).set({
        'addedAt': FieldValue.serverTimestamp(),
        'addedBy': currentUser.uid,
      });
    } catch (e) {
      print('Error adding admin: $e');
      rethrow;
    }
  }
}