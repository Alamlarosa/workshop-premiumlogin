import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/facility.dart';

class FacilityProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Facility> _facilities = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Facility> get facilities => _facilities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchFacilities() async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final data = await _supabase
          .from('facilities')
          .select()
          .order('created_at', ascending: false);

      _facilities = data.map((e) => Facility.fromJson(e)).toList();
      _setLoading(false);
    } catch (e) {
      _errorMessage = "Failed to load facilities: $e";
      _setLoading(false);
    }
  }

  Future<bool> createFacility(
      String name, String category, String description, int stock) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final newFacility =
          Facility(name: name, category: category, description: description, stock: stock);
      await _supabase.from('facilities').insert(newFacility.toJson());
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to create facility: $e";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateFacility(Facility facility, String newName, String newCategory,
      String newDescription, int newStock) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      await _supabase.from('facilities').update({
        'name': newName,
        'category': newCategory,
        'description': newDescription,
        'stock': newStock,
      }).eq('id', facility.id!);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to update facility: $e";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteFacility(int facilityId) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      await _supabase.from('facilities').delete().eq('id', facilityId);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to delete facility: $e";
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
