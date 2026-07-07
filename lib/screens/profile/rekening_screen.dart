import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../services/db_helper.dart';
import '../../services/api_service.dart';

class RekeningScreen extends StatefulWidget {
  const RekeningScreen({super.key});

  @override
  State<RekeningScreen> createState() => _RekeningScreenState();
}

class _RekeningScreenState extends State<RekeningScreen> {
  List<dynamic> _rekenings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRekening();
  }

  Future<void> _fetchRekening() async {
    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Harap login kembali");

      final data = await ApiService.getRekening(token);
      if (mounted) {
        setState(() {
          _rekenings = data;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showProviderSelectionSheet() {
    final providers = [
      {'name': 'GOPAY', 'type': 'E-Wallet'},
      {'name': 'DANA', 'type': 'E-Wallet'},
      {'name': 'OVO', 'type': 'E-Wallet'},
      {'name': 'SHOPEEPAY', 'type': 'E-Wallet'},
      {'name': 'LINKAJA', 'type': 'E-Wallet'},
      {'name': 'BCA', 'type': 'Bank'},
      {'name': 'MANDIRI', 'type': 'Bank'},
      {'name': 'BNI', 'type': 'Bank'},
      {'name': 'BRI', 'type': 'Bank'},
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Pilih Metode Penarikan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: providers.length,
                  itemBuilder: (context, index) {
                    final provider = providers[index];
                    return ListTile(
                      leading: _buildLogo(provider['name']!),
                      title: Text("Hubungkan ${provider['name']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(provider['type']!),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(context);
                        _showConnectFormSheet(provider: provider['name']!);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showConnectFormSheet({required String provider, Map<String, dynamic>? rekening}) {
    final formKey = GlobalKey<FormState>();
    final nomorController = TextEditingController(text: rekening?['nomor_akun'] ?? '');
    final nomorConfirmController = TextEditingController(text: rekening?['nomor_akun'] ?? '');
    final namaPemilikController = TextEditingController(text: rekening?['nama_pemilik'] ?? '');
    bool isSaving = false;
    final isEdit = rekening != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(modalContext).viewInsets.bottom, left: 20, right: 20, top: 20),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isEdit ? "Edit $provider" : "Hubungkan $provider", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: nomorController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Nomor Rekening / No. HP", border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nomorConfirmController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Ketik Ulang Nomor Rekening / No. HP", border: OutlineInputBorder()),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Wajib diisi";
                        if (v != nomorController.text) return "Nomor tidak cocok dengan di atas";
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: namaPemilikController,
                      decoration: const InputDecoration(labelText: "Nama Pemilik Rekening", border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.shade200)),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Sistem akan memverifikasi penarikan secara otomatis. Pastikan nomor rekening/HP yang dimasukkan benar.",
                              style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2980B9), padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: isSaving ? null : () async {
                          if (!formKey.currentState!.validate()) { return; }
                          
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Konfirmasi Data"),
                              content: Text(
                                  "Apakah Nomor $provider yang Anda masukkan sudah benar?\n\n"
                                  "Nomor: ${nomorController.text}\n"
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cek Lagi", style: TextStyle(color: Colors.grey))),
                                ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2980B9)), child: const Text("Ya, Sudah Benar")),
                              ],
                            ),
                          );
                          if (confirm != true) { return; }

                          setModalState(() => isSaving = true);
                          try {
                            final token = await DbHelper.getToken();
                            if (token == null) throw Exception("Harap login kembali");
                            
                            final namaPemilik = namaPemilikController.text;
                            
                            if (isEdit) {
                                await ApiService.updateRekening(
                                  token: token,
                                  id: rekening['id'],
                                  namaPenyedia: provider,
                                  namaPemilik: namaPemilik,
                                  nomorAkun: nomorController.text,
                                );
                              } else {
                                await ApiService.addRekening(
                                  token: token,
                                  namaPenyedia: provider,
                                  namaPemilik: namaPemilik,
                                  nomorAkun: nomorController.text,
                                );
                            }
                            if (modalContext.mounted) {
                              Navigator.pop(modalContext);
                              _fetchRekening();
                            }
                          } catch (e) {
                            if (modalContext.mounted) ScaffoldMessenger.of(modalContext).showSnackBar(SnackBar(content: Text("Gagal menyimpan: $e")));
                          } finally {
                            if (modalContext.mounted) setModalState(() => isSaving = false);
                          }
                        },
                        child: isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Simpan Rekening", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  Future<void> _deleteRekening(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Rekening"),
        content: const Text("Yakin ingin menghapus rekening ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) { return; }

    setState(() => _isLoading = true);
    try {
      final token = await DbHelper.getToken();
      if (token == null) throw Exception("Harap login kembali");
      await ApiService.deleteRekening(token: token, id: id);
      _fetchRekening();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rekening dihapus", style: TextStyle(color: Colors.white)), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text("Rekening Saya", style: TextStyle(color: Color(0xFF1A1A2E), fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2980B9)))
          : _rekenings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.account_balance_wallet_outlined, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text("Belum Ada Rekening", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      Text("Tambahkan rekening bank atau e-Wallet\nuntuk pencairan dana Jastip.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _rekenings.length,
                  itemBuilder: (context, index) {
                    final rek = _rekenings[index];
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: _buildLogo(rek['nama_penyedia'] ?? ''),
                        title: Text(rek['nama_penyedia'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(rek['nomor_akun'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E), fontSize: 14)),
                            Text("a.n ${rek['nama_pemilik'] ?? '-'}", style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showConnectFormSheet(provider: rek['nama_penyedia'], rekening: rek);
                            } else if (value == 'delete') {
                              _deleteRekening(rek['id']);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'edit', child: Text("Edit")),
                            const PopupMenuItem(value: 'delete', child: Text("Hapus", style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProviderSelectionSheet(),
        backgroundColor: const Color(0xFF1A1A2E),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Tambah Rekening", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildLogo(String code) {
    code = code.toUpperCase().trim();
    
    // Default image paths for banks
    String? assetPath;
    if (code.contains("BCA")) { assetPath = "assets/images/bank_bca.png"; }
    else if (code.contains("MANDIRI")) { assetPath = "assets/images/bank_mandiri.png"; }
    else if (code.contains("BNI")) { assetPath = "assets/images/bank_bni.png"; }
    else if (code.contains("BRI")) { assetPath = "assets/images/bank_bri.png"; }
    else if (code.contains("QRIS")) { assetPath = "assets/images/bank_qris.png"; }

    if (assetPath != null) {
      return Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(assetPath, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.account_balance, color: Colors.grey)),
        ),
      );
    }

    // SVG paths for E-wallets
    String? svgPath;
    if (code.contains("GOPAY")) { svgPath = "assets/images/bank_gopay.svg"; }
    else if (code.contains("OVO")) { svgPath = "assets/images/bank_ovo.svg"; }
    else if (code.contains("DANA")) { svgPath = "assets/images/bank_dana.svg"; }

    if (svgPath != null) {
      return Container(
        width: 48, height: 48,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: SvgPicture.asset(
            svgPath,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    // Colors for fallback E-wallets (ShopeePay, LinkAja)
    Color bgColor = Colors.blueGrey;
    String shortName = code.length > 4 ? code.substring(0, 4) : code;
    
    if (code.contains("SHOPEE")) {
      bgColor = const Color(0xFFEE4D2D);
      shortName = "SPAY";
    } else if (code.contains("LINKAJA")) {
      bgColor = const Color(0xFFE20021);
      shortName = "LINK";
    }

    return Container(
      width: 48, height: 48,
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Center(
        child: Text(
          shortName,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }
}
