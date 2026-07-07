import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class JastiperEditProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const JastiperEditProductScreen({super.key, required this.product});

  @override
  State<JastiperEditProductScreen> createState() => _JastiperEditProductScreenState();
}

class _JastiperEditProductScreenState extends State<JastiperEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  
  final List<Map<String, dynamic>> _variants = [];

  final List<File> _newImageFiles = [];
  final List<String> _existingImageUrls = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  List<dynamic> _categories = [];
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _populateData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    for (var variant in _variants) {
      variant['nameController'].dispose();
    }
    super.dispose();
  }

  void _addVariant() {
    setState(() {
      _variants.add({
        'nameController': TextEditingController(),
        'imageFile': null,
        'gambarUrl': null,
      });
    });
  }

  void _removeVariant(int index) {
    setState(() {
      _variants[index]['nameController'].dispose();
      _variants.removeAt(index);
    });
  }

  Future<void> _pickVariantImage(int index) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _variants[index]['imageFile'] = File(pickedFile.path);
        _variants[index]['gambarUrl'] = null; // hapus url lama jika ganti foto baru
      });
    }
  }

  void _populateData() {
    final p = widget.product;
    _nameController.text = p['nama_barang'] ?? '';
    _descController.text = p['deskripsi'] ?? '';
    
    // Harga bisa berupa int atau double dari DB
    final priceStr = p['harga']?.toString() ?? p['harga_jual']?.toString() ?? '0';
    _priceController.text = double.tryParse(priceStr)?.toInt().toString() ?? '0';
    
    _stockController.text = p['stok']?.toString() ?? '0';

    if (p['varian'] != null && p['varian'].toString().isNotEmpty) {
      try {
        List<dynamic> varianList = jsonDecode(p['varian']);
        for (var v in varianList) {
          if (v is Map) {
            _variants.add({
              'nameController': TextEditingController(text: v['nama'] ?? ''),
              'imageFile': null,
              'gambarUrl': v['gambar'],
            });
          } else {
            // Old string format
            _variants.add({
              'nameController': TextEditingController(text: v.toString()),
              'imageFile': null,
              'gambarUrl': null,
            });
          }
        }
      } catch (_) {
        // Just in case it's a comma separated string
        List<String> parts = p['varian'].toString().split(',');
        for (var v in parts) {
          if (v.trim().isNotEmpty) {
            _variants.add({
              'nameController': TextEditingController(text: v.trim()),
              'imageFile': null,
              'gambarUrl': null,
            });
          }
        }
      }
    }

    if (p['kategori_id'] != null) {
      _selectedCategoryId = int.tryParse(p['kategori_id'].toString());
    }

    if (p['tanggal_input'] != null) {
      try {
        _selectedDate = DateTime.parse(p['tanggal_input']);
      } catch (_) {}
    }

    if (p['gambar'] != null && p['gambar'].toString().isNotEmpty) {
      _existingImageUrls.add(p['gambar']);
    }
    if (p['foto_barang_2'] != null && p['foto_barang_2'].toString().isNotEmpty) {
      String url = p['foto_barang_2'].toString();
      if (!url.startsWith('http')) {
         url = "${ApiService.baseUrl.replaceAll('/api', '')}/storage/$url";
      }
      _existingImageUrls.add(url);
    }
    if (p['foto_barang_3'] != null && p['foto_barang_3'].toString().isNotEmpty) {
      String url = p['foto_barang_3'].toString();
      if (!url.startsWith('http')) {
         url = "${ApiService.baseUrl.replaceAll('/api', '')}/storage/$url";
      }
      _existingImageUrls.add(url);
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await ApiService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          // Pastikan _selectedCategoryId valid
          if (_selectedCategoryId != null) {
            bool exists = _categories.any((c) => c['id'] == _selectedCategoryId);
            if (!exists && _categories.isNotEmpty) {
              _selectedCategoryId = _categories[0]['id'];
            }
          } else if (_categories.isNotEmpty) {
            _selectedCategoryId = _categories[0]['id'];
          }
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal memuat kategori: $e")));
    }
  }

  Future<void> _pickImage() async {
    if (_newImageFiles.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Maksimal 3 foto barang")));
      return;
    }
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _newImageFiles.add(File(pickedFile.path));
        _existingImageUrls.clear(); // Hide network images if new image selected
      });
    }
  }

  void _removeNewImage(int index) {
    setState(() => _newImageFiles.removeAt(index));
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pilih kategori barang")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Tidak ada akses. Silahkan login kembali.");

      final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

      final res = await ApiService.updateProduct(
        token: token,
        productId: widget.product['id'],
        namaBarang: _nameController.text.trim(),
        deskripsi: _descController.text.trim(),
        harga: int.parse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')),
        stok: int.parse(_stockController.text.replaceAll(RegExp(r'[^0-9]'), '')),
        categoryId: _selectedCategoryId!,
        tanggal: formattedDate,
        varians: _variants.map((v) => {
          'nama': v['nameController'].text.trim(),
          'gambar': v['imageFile']?.path ?? '',
          'gambarUrl': v['gambarUrl'] ?? '',
        }).where((v) => v['nama'].toString().isNotEmpty).toList(),
        imagePaths: _newImageFiles.isNotEmpty ? _newImageFiles.map((e) => e.path).toList() : null,
      );

      if (res['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Barang berhasil diedit!"), backgroundColor: Colors.green));
          Navigator.pop(context, true); 
        }
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Gagal mengedit barang")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Barang"),
        content: const Text("Apakah Anda yakin ingin menghapus barang ini secara permanen?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Tidak ada akses. Silahkan login kembali.");

      final res = await ApiService.deleteProduct(token, widget.product['id']);
      if (res['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Barang berhasil dihapus!"), backgroundColor: Colors.green));
          Navigator.pop(context, true); 
        }
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Gagal menghapus barang")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Edit Barang", style: TextStyle(color: Color(0xFF1A1A2E), fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(3, (index) {
                  bool hasExistingImage = index < _existingImageUrls.length;
                  bool hasNewImage = index >= _existingImageUrls.length && (index - _existingImageUrls.length) < _newImageFiles.length;
                  bool hasImage = hasExistingImage || hasNewImage;
                  bool isNext = (index == (_existingImageUrls.length + _newImageFiles.length)) && (index < 3);

                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: index < 2 ? 12 : 0),
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                        image: hasImage
                            ? DecorationImage(
                                image: hasNewImage 
                                    ? FileImage(_newImageFiles[index - _existingImageUrls.length]) 
                                    : CachedNetworkImageProvider(_existingImageUrls[index]) as ImageProvider,
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: Stack(
                        children: [
                          if (!hasImage && isNext)
                            Center(
                              child: InkWell(
                                onTap: _pickImage,
                                borderRadius: BorderRadius.circular(16),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, size: 28, color: Color(0xFF2980B9)),
                                    SizedBox(height: 4),
                                    Text("Tambah", style: TextStyle(fontSize: 12, color: Color(0xFF2980B9), fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          if (!hasImage && !isNext)
                            Center(
                              child: Icon(Icons.image_outlined, size: 28, color: Colors.grey.shade300),
                            ),
                          if (hasImage)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Material(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: () {
                                    if (hasExistingImage) {
                                      setState(() => _existingImageUrls.clear());
                                    } else {
                                      _removeNewImage(index - _existingImageUrls.length);
                                    }
                                  },
                                  customBorder: const CircleBorder(),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.close, color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Nama Barang",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) => v!.isEmpty ? "Nama barang wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<int>(
                value: _selectedCategoryId,
                decoration: InputDecoration(
                  labelText: "Kategori Barang",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem<int>(
                    value: cat['id'],
                    child: Text(cat['nama']),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedCategoryId = val);
                },
                validator: (v) => v == null ? "Pilih kategori" : null,
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Tanggal Upload / Tersedia",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('dd MMMM yyyy').format(_selectedDate)),
                      const Icon(Icons.calendar_month, color: Color(0xFF1A1A2E)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: "Harga (Rp)",
                  prefixText: "Rp ",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) => v!.isEmpty ? "Harga wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: "Stok Barang",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) => v!.isEmpty ? "Stok wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              const Text("Daftar Varian (Opsional)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              ..._variants.asMap().entries.map((entry) {
                int index = entry.key;
                var variant = entry.value;
                
                Widget? imageWidget;
                if (variant['imageFile'] != null) {
                  imageWidget = Image.file(variant['imageFile'], fit: BoxFit.cover);
                } else if (variant['gambarUrl'] != null && variant['gambarUrl'].toString().isNotEmpty) {
                  String url = variant['gambarUrl'].toString();
                  if (!url.startsWith('http')) {
                    url = "${ApiService.baseUrl.replaceAll('/api', '')}/storage/$url";
                  }
                  imageWidget = CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red),
                  );
                }
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _pickVariantImage(index),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: imageWidget ?? const Icon(Icons.add_a_photo, color: Colors.grey, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: variant['nameController'],
                          decoration: const InputDecoration(
                            hintText: "Nama Varian (mis: Merah, XL)",
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _removeVariant(index),
                      ),
                    ],
                  ),
                );
              }),
              OutlinedButton.icon(
                onPressed: _addVariant,
                icon: const Icon(Icons.add, size: 18),
                label: const Text("Tambah Varian"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Deskripsi",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) => v!.isEmpty ? "Deskripsi wajib diisi" : null,
              ),
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A2E),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Simpan Perubahan", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _deleteProduct,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Hapus Barang", style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
