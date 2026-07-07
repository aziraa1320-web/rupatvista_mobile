import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/destination.dart';
import '../../providers/category_provider.dart';
import '../../providers/destination_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_text_field.dart';
import '../../core/theme.dart';

class AdminDestinationFormScreen extends StatefulWidget {
  final Destination? destination;

  const AdminDestinationFormScreen({super.key, this.destination});

  @override
  State<AdminDestinationFormScreen> createState() =>
      _AdminDestinationFormScreenState();
}

class _AdminDestinationFormScreenState
    extends State<AdminDestinationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _locationController;
  late TextEditingController _districtController;
  late TextEditingController _villageController;
  late TextEditingController _howToGetThereController;
  late TextEditingController _latController;
  late TextEditingController _lngController;

  int? _selectedCategoryId;
  bool _isSaving = false;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, 'Gagal memilih gambar: $e', isError: true);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.destination?.name ?? '');
    _descController =
        TextEditingController(text: widget.destination?.description ?? '');
    _locationController =
        TextEditingController(text: widget.destination?.location ?? '');
    _districtController =
        TextEditingController(text: widget.destination?.district ?? '');
    _villageController =
        TextEditingController(text: widget.destination?.village ?? '');
    _howToGetThereController =
        TextEditingController(text: widget.destination?.howToGetThere ?? '');
    _latController = TextEditingController(
        text: widget.destination?.latitude?.toString() ?? '');
    _lngController = TextEditingController(
        text: widget.destination?.longitude?.toString() ?? '');

    _selectedCategoryId = widget.destination?.categoryId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _districtController.dispose();
    _villageController.dispose();
    _howToGetThereController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      Helpers.showSnackBar(context, 'Kategori wajib dipilih', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    final provider =
        Provider.of<DestinationProvider>(context, listen: false);

    final data = <String, dynamic>{
      'category_id': _selectedCategoryId,
      'name': _nameController.text.trim(),
      'description': _descController.text.trim(),
      'location': _locationController.text.trim(),
    };

    if (_districtController.text.isNotEmpty) {
      data['district'] = _districtController.text.trim();
    }
    if (_villageController.text.isNotEmpty) {
      data['village'] = _villageController.text.trim();
    }
    if (_howToGetThereController.text.isNotEmpty) {
      data['how_to_get_there'] = _howToGetThereController.text.trim();
    }
    if (_latController.text.isNotEmpty) {
      data['latitude'] = _latController.text.trim();
    }
    if (_lngController.text.isNotEmpty) {
      data['longitude'] = _lngController.text.trim();
    }

    try {
      final imagePath = _selectedImage?.path;
      if (widget.destination == null) {
        await provider.createDestination(data, imagePath: imagePath);
        if (mounted) Helpers.showSnackBar(context, 'Destinasi berhasil ditambahkan');
      } else {
        await provider.updateDestination(widget.destination!.id, data,
            imagePath: imagePath);
        if (mounted) Helpers.showSnackBar(context, 'Destinasi berhasil diperbarui');
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) Helpers.showSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.destination != null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Destinasi' : 'Tambah Destinasi', style: const TextStyle(fontWeight: FontWeight.bold)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.oceanGradient)),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── FOTO DESTINASI ──────────────────────────────────────
              _buildSectionCard(
                title: 'Foto Destinasi',
                icon: Icons.photo_camera_outlined,
                child: Column(
                  children: [
                    InkWell(
                      onTap: _pickImage,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _selectedImage != null
                                ? AppTheme.primaryColor
                                : Colors.grey.shade300,
                            width: _selectedImage != null ? 2 : 1,
                          ),
                        ),
                        child: _selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.file(_selectedImage!, fit: BoxFit.cover),
                                    Positioned(
                                      bottom: 12,
                                      right: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.7),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                                            SizedBox(width: 6),
                                            Text('Ganti Foto',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : (widget.destination?.images?.isNotEmpty == true)
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(
                                          Helpers.getImageUrl(widget
                                              .destination!.images!.first.imageUrl),
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _buildImagePlaceholder(),
                                        ),
                                        Positioned(
                                          bottom: 12,
                                          right: 12,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.7),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.edit_rounded,
                                                    color: Colors.white, size: 14),
                                                SizedBox(width: 6),
                                                Text('Ganti Foto',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 12)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : _buildImagePlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Format: JPG, JPEG, PNG • Maks. 2MB',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── INFORMASI DASAR ─────────────────────────────────────
              _buildSectionCard(
                title: 'Informasi Dasar',
                icon: Icons.info_outline,
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Nama Destinasi *',
                      hint: 'Misal: Pantai Ketapang',
                      controller: _nameController,
                      prefixIcon: Icons.landscape_rounded,
                      validator: (value) =>
                          value!.isEmpty ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // Kategori Dropdown
                    Consumer<CategoryProvider>(
                      builder: (context, catProvider, child) {
                        if (catProvider.isLoading &&
                            catProvider.categories.isEmpty) {
                          return const LinearProgressIndicator(
                              color: AppTheme.primaryColor);
                        }
                        return DropdownButtonFormField<int>(
                          value: _selectedCategoryId,
                          decoration: InputDecoration(
                            labelText: 'Kategori *',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16)),
                            prefixIcon: const Icon(Icons.category_rounded),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          hint: const Text('Pilih Kategori'),
                          items: catProvider.categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat.id,
                              child: Text(cat.name),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedCategoryId = val),
                          validator: (value) =>
                              value == null ? 'Pilih kategori' : null,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Deskripsi *',
                      hint: 'Jelaskan destinasi ini...',
                      controller: _descController,
                      maxLines: 4,
                      validator: (value) =>
                          value!.isEmpty ? 'Deskripsi wajib diisi' : null,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── LOKASI ──────────────────────────────────────────────
              _buildSectionCard(
                title: 'Lokasi',
                icon: Icons.location_on_outlined,
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Lokasi / Area *',
                      hint: 'Misal: Kecamatan Rupat Utara',
                      controller: _locationController,
                      prefixIcon: Icons.location_on_outlined,
                      validator: (value) =>
                          value!.isEmpty ? 'Lokasi wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Kecamatan',
                            hint: 'Misal: Rupat Utara',
                            controller: _districtController,
                            prefixIcon: Icons.map_outlined,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Desa',
                            hint: 'Misal: Desa Tanjung',
                            controller: _villageController,
                            prefixIcon: Icons.holiday_village_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Latitude',
                            hint: 'Opsional',
                            controller: _latController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            prefixIcon: Icons.my_location,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Longitude',
                            hint: 'Opsional',
                            controller: _lngController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            prefixIcon: Icons.my_location,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── CARA MENUJU LOKASI ──────────────────────────────────
              _buildSectionCard(
                title: 'Cara Menuju Lokasi',
                icon: Icons.directions_outlined,
                child: CustomTextField(
                  label: 'Petunjuk Arah',
                  hint:
                      'Jelaskan cara mencapai destinasi ini dari pusat kota...',
                  controller: _howToGetThereController,
                  maxLines: 4,
                ),
              ),

              const SizedBox(height: 32),

              // Tombol Simpan
              Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: _isSaving
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2)),
                            SizedBox(width: 12),
                            Text('Menyimpan...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                          ],
                        )
                      : Text(
                          isEditing ? 'Simpan Perubahan' : 'Tambah Destinasi',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo_rounded,
            size: 48, color: AppTheme.primaryColor.withValues(alpha: 0.5)),
        const SizedBox(height: 12),
        const Text(
          'Ketuk untuk pilih foto',
          style: TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
