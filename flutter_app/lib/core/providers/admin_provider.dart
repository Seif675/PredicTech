import 'package:flutter/material.dart';

class AdminProvider with ChangeNotifier {
  List<Map<String, dynamic>> _technicians = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Map<String, dynamic>> get technicians => _technicians;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  AdminProvider() {
    fetchTechnicians();
  }

  Future<void> fetchTechnicians() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    // Mock data for the presentation (since Firebase RTDB is not configured/used)
    _technicians = [
      {'uid': '1', 'name': 'Ahmed (Technician)', 'email': 'ahmed@predictive.tn', 'role': 'technicien'},
      {'uid': '2', 'name': 'Sami (Technician)', 'email': 'sami@predictive.tn', 'role': 'technicien'},
    ];
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTechnician(String email, String name, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _technicians.add({
      'uid': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name.trim(),
      'email': email.trim(),
      'role': 'technicien',
    });

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> removeTechnician(String uid) async {
    _technicians.removeWhere((t) => t['uid'] == uid);
    notifyListeners();
  }

  Future<void> updateTechnician(String uid, String newName) async {
    final index = _technicians.indexWhere((t) => t['uid'] == uid);
    if (index != -1) {
      _technicians[index]['name'] = newName;
      notifyListeners();
    }
  }
}
