import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/db_helper.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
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
    if (addressesStr != null) {
      setState(() {
        final List<dynamic> decoded = jsonDecode(addressesStr);
        _savedAddresses.clear();
        _savedAddresses.addAll(decoded.map((e) => {
          "label": e["label"]?.toString() ?? "",
          "name": e["name"]?.toString() ?? "",
          "phone": e["phone"]?.toString() ?? "",
          "address": e["address"]?.toString() ?? "",
        }));
      });
    }
  }

  Future<void> _saveAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final userEmail = await DbHelper.getUserEmail() ?? 'default';
    await prefs.setString('saved_addresses_$userEmail', jsonEncode(_savedAddresses));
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
                              } else {
                                _savedAddresses[index] = newAddr;
                              }
                            });
                            _saveAddresses();
                            Navigator.pop(context);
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

  Future<void> _refresh() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: const Color(0xFF2980B9),
        child: _savedAddresses.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_off_outlined, size: 80, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text("Belum ada alamat", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                        const SizedBox(height: 8),
                        Text("Tambahkan alamat pengiriman Anda\nuntuk mulai berbelanja.", textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: _savedAddresses.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final addr = _savedAddresses[index];
                  return _addressCard(addr['label']!, addr['name']!, addr['phone']!, addr['address']!, index == 0, index);
                },
              ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))]),
        child: SafeArea(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => _showAddEditAddressDialog(),
              icon: const Icon(Icons.add),
              label: const Text("Tambah Alamat Baru", style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2980B9), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            ),
          ),
        ),
      ),
    );
  }

  Widget _addressCard(String title, String name, String phone, String fullAddress, bool isMain, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isMain ? const Color(0xFF2C3E50) : Colors.grey.shade200, width: isMain ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(width: 8),
              if (isMain)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFF2C3E50).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                  child: const Text("Utama", style: TextStyle(fontSize: 10, color: Color(0xFF2C3E50), fontWeight: FontWeight.w600)),
                )
            ],
          ),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 2),
          Text(phone, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          const SizedBox(height: 8),
          Text(fullAddress, style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => _showAddEditAddressDialog(index: index, initialData: _savedAddresses[index]),
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF2C3E50), side: BorderSide(color: Colors.grey.shade300)),
                child: const Text("Edit Alamat", style: TextStyle(fontSize: 12)),
              ),
              if (!isMain) ...[
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      final addr = _savedAddresses.removeAt(index);
                      _savedAddresses.insert(0, addr);
                    });
                    _saveAddresses();
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.green, side: BorderSide(color: Colors.green.shade300)),
                  child: const Text("Jadikan Utama", style: TextStyle(fontSize: 12)),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _savedAddresses.removeAt(index);
                    });
                    _saveAddresses();
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: BorderSide(color: Colors.red.shade300)),
                  child: const Text("Hapus", style: TextStyle(fontSize: 12)),
                ),
              ],
            ],
          )
        ],
      ),
    );
  }
}
