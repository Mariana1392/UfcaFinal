import 'package:flutter/material.dart';
import '../models/associate_model.dart';
import '../models/saving_model.dart';
import '../models/credit_model.dart';
import '../models/referral_model.dart';
import '../services/api_service.dart';

class AssociateProvider with ChangeNotifier {
  List<Associate> _associates = [];
  List<Saving> _savings = [];
  List<Credit> _credits = [];
  List<Referral> _referrals = [];
  
  bool _isLoading = false;
  String? _errorMessage;

  List<Associate> get associates => _associates;
  List<Saving> get savings => _savings;
  List<Credit> get credits => _credits;
  List<Referral> get referrals => _referrals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ==================== ASOCIADOS ====================
  
  Future<void> loadAssociates() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _associates = await ApiService.getAssociates();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== AHORROS ====================
  
  Future<void> loadSavings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _savings = await ApiService.getSavings();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSaving({
    required String associateId,
    required double amount,
    String? description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final saving = await ApiService.createSaving({
        'associateId': associateId,
        'amount': amount,
        'description': description,
        'type': 'permanent',
      });
      
      _savings.insert(0, saving);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Saving?> getSavingDetails(String id) async {
    try {
      return await ApiService.getSavingById(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ==================== CRÉDITOS ====================
  
  Future<void> loadCredits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _credits = await ApiService.getCredits();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Credit?> getCreditDetails(String id) async {
    try {
      return await ApiService.getCreditById(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ==================== REFERIDOS ====================
  
  Future<void> loadReferrals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _referrals = await ApiService.getReferrals();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Referral?> getReferralDetails(String id) async {
    try {
      return await ApiService.getReferralById(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}