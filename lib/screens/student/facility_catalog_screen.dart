import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/facility.dart';
import '../../providers/facility_provider.dart';
import 'borrow_form_screen.dart';

class FacilityCatalogScreen extends StatefulWidget {
  const FacilityCatalogScreen({super.key});

  @override
  State<FacilityCatalogScreen> createState() => _FacilityCatalogScreenState();
}

class _FacilityCatalogScreenState extends State<FacilityCatalogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FacilityProvider>(context, listen: false).fetchFacilities();
    });
  }

  Future<void> _refresh() async {
    await Provider.of<FacilityProvider>(context, listen: false).fetchFacilities();
  }

  void _borrow(Facility facility) async {
    if (facility.stock <= 0) return;

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => BorrowFormScreen(facility: facility)),
    );
    // refresh stok setelah kembali dari form (jaga-jaga kalau ada perubahan)
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final facilityProvider = Provider.of<FacilityProvider>(context);

    if (facilityProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (facilityProvider.errorMessage != null) {
      return Center(child: Text(facilityProvider.errorMessage!, style: const TextStyle(color: Colors.red)));
    }

    if (facilityProvider.facilities.isEmpty) {
      return const Center(child: Text('Belum ada fasilitas tersedia.'));
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: facilityProvider.facilities.length,
        itemBuilder: (context, index) {
          final facility = facilityProvider.facilities[index];
          final available = facility.stock > 0;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.deepPurple.shade50,
                  child: Icon(Icons.inventory_2_outlined, color: Colors.deepPurple.shade400),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(facility.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Kategori: ${facility.category}',
                          style: TextStyle(color: Colors.deepPurple[300], fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(facility.description, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(
                        'Stok: ${facility.stock}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: available ? Colors.green[700] : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: available ? () => _borrow(facility) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(available ? 'Pinjam' : 'Habis'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
