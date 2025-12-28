import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  final StorageService _storageService = StorageService();
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();
    _user = await _storageService.getUser();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveUser(UserModel user) async {
    _isLoading = true;
    notifyListeners();
    
    // Save locally
    await _storageService.saveUser(user);
    
    // Save to cloud
    try {
      await _firestoreService.saveUser(user);
    } catch (e) {
      debugPrint('Failed to save to cloud: $e');
      // Continue even if cloud save fails
    }

    _user = user;
    _isLoading = false;
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }
  
  Future<void> clearUser() async {
    await _storageService.clearUser();
    _user = null;
    notifyListeners();
  }
}
