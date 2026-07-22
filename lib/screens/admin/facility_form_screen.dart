import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/facility.dart';
import '../../providers/facility_provider.dart';

class FacilityFormScreen extends StatefulWidget {
  final Facility? facility; // null = create baru, terisi = edit

  const FacilityFormScreen({super.key, this.facility});

  @override
  State<FacilityFormScreen> createState() => _FacilityFormScreenState();
}

class _FacilityFormScreenState extends State<FacilityFormScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _stockController = TextEditingController();

  static const _categories = ['Elektronik', 'Ruangan', 'Furnitur', 'Kendaraan', 'Lainnya'];
  String? _selectedCategory;

  bool get isEdit => widget.facility != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      _nameController.text = widget.facility!.name;
      _descController.text = widget.facility!.description;
      _stockController.text = widget.facility!.stock.toString();
      _selectedCategory =
          _categories.contains(widget.facility!.category) ? widget.facility!.category : 'Lainnya';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _save() async {
    final name = _nameController.text.trim();
    final desc = _descController.text.trim();
    final stock = int.tryParse(_stockController.text.trim());

    if (name.isEmpty || stock == null || stock < 0 || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Nama, kategori, dan stok (angka >= 0) wajib diisi.'),
            backgroundColor: Colors.redAccent),
      );
      return;
    }

    final facilityProvider = Provider.of<FacilityProvider>(context, listen: false);
    bool success;

    if (isEdit) {
      success = await facilityProvider.updateFacility(
          widget.facility!, name, _selectedCategory!, desc, stock);
    } else {
      success = await facilityProvider.createFacility(name, _selectedCategory!, desc, stock);
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(facilityProvider.errorMessage ?? 'Gagal menyimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<FacilityProvider>(context).isLoading;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Text(isEdit ? 'Edit Fasilitas' : 'Tambah Fasilitas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nama Fasilitas',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              hint: const Text('Pilih...'),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Stok',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Catatan/Spek',
                hintText: 'Kondisi barang...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Fasilitas'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
