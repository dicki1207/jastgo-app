import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'payment_selection_screen.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final List<Map<String, dynamic>>? cartItems;

  const CheckoutScreen({super.key, required this.product, this.cartItems});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Map<String, String>? _selectedAddress;
  final TextEditingController _catatanController = TextEditingController();

  final List<Map<String, String>> _savedAddresses = [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final userEmail = await DbHelper.getUserEmail() ?? 'default';
    final String? addressesStr = prefs.getString('saved_addresses_$userEmail');
    final String? selectedAddressStr = prefs.getString('selected_address_$userEmail');

    setState(() {
      if (addressesStr != null) {
        final List<dynamic> decoded = jsonDecode(addressesStr);
        _savedAddresses.clear();
        _savedAddresses.addAll(decoded.map((e) => {
          "label": e["label"]?.toString() ?? "",
          "name": e["name"]?.toString() ?? "",
          "phone": e["phone"]?.toString() ?? "",
          "address": e["address"]?.toString() ?? "",
        }));
      }
      if (selectedAddressStr != null) {
        final decoded = jsonDecode(selectedAddressStr);
        _selectedAddress = {
          "label": decoded["label"]?.toString() ?? "",
          "name": decoded["name"]?.toString() ?? "",
          "phone": decoded["phone"]?.toString() ?? "",
          "address": decoded["address"]?.toString() ?? "",
        };
      }
    });

    // Otomatis tarik dari profil jika belum ada alamat yang dipilih
    if (_selectedAddress == null) {
      try {
        final token = await DbHelper.getToken();
        if (token != null) {
          final profileRes = await ApiService.getProfile(token);
          if (profileRes['success'] == true && profileRes['data'] != null && profileRes['data']['user'] != null) {
            final data = profileRes['data']['user'];
            final String phone = data['no_hp']?.toString() ?? "";
            final String addr = data['alamat']?.toString() ?? "";
            
            if (phone.isNotEmpty || addr.isNotEmpty) {
              final defaultAddr = {
                "label": "Utama",
                "name": data['name']?.toString() ?? data['nama_lengkap']?.toString() ?? "",
                "phone": phone,
                "address": addr,
              };
              
              if (mounted) {
                setState(() {
                  _selectedAddress = defaultAddr;
                  if (_savedAddresses.isEmpty) {
                    _savedAddresses.add(defaultAddr);
                  }
                });
              }
              _saveAddresses();
            }
          }
        }
      } catch (e) {
        debugPrint("Gagal mengambil data profil: $e");
      }
    }
  }

  Future<void> _saveAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final userEmail = await DbHelper.getUserEmail() ?? 'default';
    await prefs.setString('saved_addresses_$userEmail', jsonEncode(_savedAddresses));
    if (_selectedAddress != null) {
      await prefs.setString('selected_address_$userEmail', jsonEncode(_selectedAddress));
    }
  }

  bool _isSameAddress(Map<String, String>? a, Map<String, String>? b) {
    if (a == null || b == null) return false;
    return a['name'] == b['name'] && a['phone'] == b['phone'] && a['address'] == b['address'] && a['label'] == b['label'];
  }

  void _showAddressPicker() async {
    final selected = await showModalBottomSheet<Map<String, String>>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Pilih Alamat Pengiriman", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _savedAddresses.length,
                  itemBuilder: (context, index) {
                    final addr = _savedAddresses[index];
                    final isSelected = _isSameAddress(_selectedAddress, addr);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.location_on, 
                        color: isSelected ? const Color(0xFF2980B9) : Colors.grey,
                      ),
                      title: Row(
                        children: [
                          Expanded(child: Text("${addr['name']} (${addr['label']})", style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                          if (isSelected) 
                            const Padding(
                              padding: EdgeInsets.only(left: 8.0),
                              child: Icon(Icons.check_circle, color: Color(0xFF2980B9), size: 18),
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (addr['phone'] != null && addr['phone']!.isNotEmpty) ...[
                            Text(addr['phone']!, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            const SizedBox(height: 2),
                          ],
                          Text(addr['address']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        onPressed: () {
                          Navigator.pop(context);
                          _showAddEditAddressDialog(index: index, initialData: addr);
                        },
                      ),
                      onTap: () {
                        Navigator.pop(context, addr);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddEditAddressDialog();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Tambah Alamat Baru"),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedAddress = selected;
      });
      _saveAddresses();
    }
  }

  void _showAddEditAddressDialog({int? index, Map<String, String>? initialData}) {
    final nameCtrl = TextEditingController(text: initialData?['name'] ?? '');
    final phoneCtrl = TextEditingController(text: initialData?['phone'] ?? '');
    final labelCtrl = TextEditingController(text: initialData?['label'] ?? '');
    final addressCtrl = TextEditingController(text: initialData?['address'] ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFF2980B9).withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.location_on, color: Color(0xFF2980B9), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        index == null ? "Tambah Alamat" : "Edit Alamat",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: labelCtrl,
                    decoration: InputDecoration(
                      labelText: "Label Alamat",
                      hintText: "Cth: Rumah, Kantor, Kos",
                      prefixIcon: const Icon(Icons.label_outline, color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9))),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: "Nama Penerima",
                      hintText: "Cth: Budi Santoso",
                      prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9))),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "No Handphone",
                      hintText: "Cth: 08123456789",
                      prefixIcon: const Icon(Icons.phone_outlined, color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9))),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: addressCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Alamat Lengkap",
                      hintText: "Nama jalan, gedung, RT/RW, dsb.",
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 40),
                        child: Icon(Icons.home_work_outlined, color: Colors.grey),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9))),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: const BorderSide(color: Colors.grey),
                          ),
                          child: const Text("Batal", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (labelCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty || addressCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) return;
                            
                            final newAddr = {
                              "label": labelCtrl.text.trim(),
                              "name": nameCtrl.text.trim(),
                              "phone": phoneCtrl.text.trim(),
                              "address": addressCtrl.text.trim(),
                            };

                              setState(() {
                                if (index == null) {
                                  _savedAddresses.add(newAddr);
                                  if (_savedAddresses.length == 1) _selectedAddress = newAddr;
                                } else {
                                  _savedAddresses[index] = newAddr;
                                  if (_isSameAddress(_selectedAddress, initialData)) _selectedAddress = newAddr;
                                }
                              });
                              _saveAddresses();
                            Navigator.pop(context);
                            _showAddressPicker();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: const Color(0xFF2980B9),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text("Simpan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildItemSummaryRow(Map<String, dynamic> p) {
    final priceStr = p['harga']?.toString() ?? p['harga_jual']?.toString() ?? '0';
    final int itemPrice = double.tryParse(priceStr)?.toInt() ?? 0;
    final varian = p['selected_varian'] ?? p['varian'];
    final qty = p['jumlah'] ?? p['selected_qty'];
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            image: p['gambar'] != null && p['gambar'] != ''
                ? DecorationImage(
                    image: CachedNetworkImageProvider(
                      p['gambar'].toString().startsWith('http')
                          ? p['gambar']
                          : '${ApiService.baseUrl.replaceAll('/api', '/storage/')}${p['gambar']}'
                    ),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: p['gambar'] == null || p['gambar'] == ''
              ? const Icon(Icons.shopping_bag_outlined, color: Colors.grey)
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p['nama_barang'] ?? 'Unknown Product',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.black87),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              if (p['stok'] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    "Sisa Stok: ${p['stok']}",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: Colors.grey.shade600),
                  ),
                ),
              if (varian != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    "Varian: $varian",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: Colors.grey.shade600),
                  ),
                ),
              if (qty != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    "Jumlah: $qty",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: Colors.grey.shade600),
                  ),
                ),
              if (p['stok'] == null)
                const SizedBox(height: 8),
              Text(
                "Rp ${_formatPrice(itemPrice)}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _calculateServiceFee(int totalBarang) {
    if (totalBarang < 100000) return 3000;
    if (totalBarang < 200000) return 5000;
    if (totalBarang < 500000) return 10000;
    if (totalBarang < 1000000) return 15000;
    if (totalBarang < 2000000) return 20000;
    if (totalBarang < 3000000) return 30000;
    if (totalBarang < 4000000) return 40000;
    if (totalBarang < 10000000) return 50000;
    return (totalBarang * 0.005).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final priceStr = p['harga']?.toString() ?? p['harga_jual']?.toString() ?? '0';
    final int price = double.tryParse(priceStr)?.toInt() ?? 0;
    final int serviceFee = _calculateServiceFee(price);
    final int total = price + serviceFee;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Checkout",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shipping Address
            Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Shipping Address",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      TextButton(
                        onPressed: _showAddressPicker,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text("Change", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_on_outlined, color: Colors.black87, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _selectedAddress != null 
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_selectedAddress!['name']!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text(_selectedAddress!['phone']!, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                                  const SizedBox(height: 4),
                                  Text(_selectedAddress!['address']!, style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.4)),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Belum ada alamat", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  TextButton(
                                    onPressed: _showAddressPicker,
                                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                    child: const Text("Tambah Alamat Baru", style: TextStyle(color: Color(0xFF2980B9), fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Order Summary
            Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Catatan untuk Penjual",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _catatanController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: "Contoh: Warna merah, ukuran L, tolong dipacking aman, dsb.",
                      hintStyle: const TextStyle(fontSize: 14, color: Colors.black38),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9))),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                ],
              ),
            ),
            
            // Order Summary
            Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Order Summary",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  if (widget.cartItems != null && widget.cartItems!.isNotEmpty)
                    ...widget.cartItems!.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildItemSummaryRow(item),
                        ))
                  else
                    _buildItemSummaryRow(p),
                  const SizedBox(height: 8),
                  _buildPriceRow("Subtotal", price),
                  const SizedBox(height: 12),
                  _buildPriceRow("Service Fee", serviceFee),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Payment", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                      Text(
                        "Rp ${_formatPrice(total)}",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
        ),
        child: SafeArea(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1B2838), Color(0xFF2980B9)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ElevatedButton(
              onPressed: () {
                if (_selectedAddress == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Silakan tambahkan alamat pengiriman terlebih dahulu")));
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentSelectionScreen(
                      items: widget.cartItems ?? [
                        {
                          "product_id": widget.product['id'],
                          "jumlah": widget.product['selected_qty'] ?? 1,
                          if (widget.product['selected_varian'] != null)
                            "varian": widget.product['selected_varian'],
                        }
                      ],
                      alamatPengiriman: _selectedAddress!['address'] ?? '',
                      totalAmount: total,
                      baseAmount: price,
                      catatan: _catatanController.text.trim(),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text("Pilih Metode Pembayaran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, int amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
        Text("Rp ${_formatPrice(amount)}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
      ],
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}
