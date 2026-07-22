import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/loan.dart';

class LoanProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Loan> _loans = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Loan> get loans => _loans;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Turunan berguna untuk halaman admin
  List<Loan> get pendingLoans => _loans.where((l) => l.status == 'pending').toList();
  List<Loan> get returnedLoans => _loans.where((l) => l.status == 'returned').toList();

  Future<void> fetchLoans(bool isAdmin, String userId) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final List<Map<String, dynamic>> data;

      if (!isAdmin) {
        data = await _supabase
            .from('loans')
            .select('*, facilities(name)')
            .eq('user_id', userId)
            .order('requested_at', ascending: false);
      } else {
        data = await _supabase
            .from('loans')
            .select('*, facilities(name)')
            .order('requested_at', ascending: false);
      }

      _loans = data.map((e) => Loan.fromJson(e)).toList();
      _setLoading(false);
    } catch (e) {
      _errorMessage = "Failed to load loans: $e";
      _setLoading(false);
    }
  }

  // Mahasiswa mengajukan peminjaman baru (status awal: pending)
  // Sesuai wireframe Form Peminjaman: tanggal, waktu mulai s/d selesai, alasan keperluan
  Future<bool> borrowFacility({
    required int facilityId,
    required DateTime borrowDate,
    required String startTime,
    required String endTime,
    required String reason,
  }) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final dateStr =
          '${borrowDate.year.toString().padLeft(4, '0')}-${borrowDate.month.toString().padLeft(2, '0')}-${borrowDate.day.toString().padLeft(2, '0')}';

      await _supabase.from('loans').insert({
        'facility_id': facilityId,
        'user_id': user.id,
        'user_email': user.email ?? 'Unknown',
        'status': 'pending',
        'borrow_date': dateStr,
        'start_time': startTime,
        'end_time': endTime,
        'reason': reason,
      });

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to submit loan request: $e";
      _setLoading(false);
      return false;
    }
  }

  // Mahasiswa menekan "Kembalikan Barang" (approved -> returned)
  Future<bool> returnLoan(int loanId) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      await _supabase.from('loans').update({
        'status': 'returned',
        'returned_at': DateTime.now().toIso8601String(),
      }).eq('id', loanId);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to return item: $e";
      _setLoading(false);
      return false;
    }
  }

  // Admin approve (pending -> approved), stok fasilitas dikurangi 1
  Future<bool> approveLoan(Loan loan) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final facility = await _supabase
          .from('facilities')
          .select('stock')
          .eq('id', loan.facilityId)
          .single();

      final currentStock = facility['stock'] as int;
      if (currentStock <= 0) {
        _errorMessage = "Stok fasilitas habis, tidak bisa disetujui.";
        _setLoading(false);
        return false;
      }

      await _supabase.from('facilities').update({
        'stock': currentStock - 1,
      }).eq('id', loan.facilityId);

      await _supabase.from('loans').update({
        'status': 'approved',
        'approved_at': DateTime.now().toIso8601String(),
      }).eq('id', loan.id!);

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to approve loan: $e";
      _setLoading(false);
      return false;
    }
  }

  // Admin reject (pending -> rejected)
  Future<bool> rejectLoan(int loanId) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      await _supabase.from('loans').update({
        'status': 'rejected',
      }).eq('id', loanId);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to reject loan: $e";
      _setLoading(false);
      return false;
    }
  }

  // Admin verifikasi barang returned (returned -> verified), stok dikembalikan +1
  Future<bool> verifyLoan(Loan loan) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final facility = await _supabase
          .from('facilities')
          .select('stock')
          .eq('id', loan.facilityId)
          .single();

      final currentStock = facility['stock'] as int;

      await _supabase.from('facilities').update({
        'stock': currentStock + 1,
      }).eq('id', loan.facilityId);

      await _supabase.from('loans').update({
        'status': 'verified',
        'verified_at': DateTime.now().toIso8601String(),
      }).eq('id', loan.id!);

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = "Failed to verify loan: $e";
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
