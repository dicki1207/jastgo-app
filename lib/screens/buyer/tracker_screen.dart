import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';

class TrackerScreen extends StatefulWidget {
  final String? initialResi;
  final String? initialKurir;
  final int? pesananId;

  const TrackerScreen({super.key, this.initialResi, this.initialKurir, this.pesananId});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final TextEditingController _resiController = TextEditingController();
  String? _selectedKurir;
  bool _isLoading = false;
  Map<String, dynamic>? _trackingData;
  String? _error;
  int _simulatedStep = 0;


  @override
  void initState() {
    super.initState();
    if (widget.initialResi != null) {
      _resiController.text = widget.initialResi!;
    }
    if (widget.initialKurir != null) {
      _selectedKurir = widget.initialKurir!.toLowerCase();
    }
    // Auto-lacak jika sudah ada data awal
    if (widget.initialResi != null && widget.initialKurir != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _lacakResi());
    }
  }

  Future<void> _lacakResi() async {
    if (_resiController.text.trim().isEmpty) {
      setState(() => _error = 'Masukkan nomor resi terlebih dahulu');
      return;
    }
    _selectedKurir ??= widget.initialKurir?.toLowerCase() ?? 'jne';

    setState(() {
      _isLoading = true;
      _error = null;
      _trackingData = null;
    });

    try {
      if (_selectedKurir!.contains('instan')) {
        // Kurir Instan bypass API
        await Future.delayed(const Duration(milliseconds: 500));
        setState(() {
          _trackingData = {
            'summary': {
              'awb': _resiController.text,
              'courier': _selectedKurir!.toUpperCase(),
              'status': 'DIKIRIM',
              'date': DateTime.now().toString().substring(0,19),
              'desc': 'Pesanan dikirim melalui kurir instan lokal',
            },
            'history': [
              {
                'date': DateTime.now().toString().substring(0,19),
                'desc': 'Driver sedang menuju lokasi pengantaran',
                'location': ''
              },
              {
                'date': DateTime.now().subtract(const Duration(minutes: 15)).toString().substring(0,19),
                'desc': 'Driver mengambil pesanan dari jastiper',
                'location': ''
              }
            ]
          };
          _isLoading = false;
        });
        return;
      }

      final token = await DbHelper.getToken();
      if (token == null) {
        setState(() => _error = 'Sesi Anda berakhir, silakan login ulang');
        return;
      }

      final res = await ApiService.lacakResi(
        token: token,
        resi: _resiController.text.trim(),
        kurir: _selectedKurir!,
      );

      if (res['success'] == true && res['data'] != null) {
        setState(() => _trackingData = res['data']);
      } else {
        setState(() => _error = res['message'] ?? 'Resi tidak ditemukan');
      }
    } catch (e) {
      setState(() => _error = 'Gagal menghubungi server: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _simulateNextStep() {
    if (_resiController.text.trim().isEmpty) {
      setState(() => _error = 'Masukkan nomor resi terlebih dahulu');
      return;
    }
    _selectedKurir ??= widget.initialKurir?.toLowerCase() ?? 'jne';

    setState(() {
      _error = null;
      if (_simulatedStep < 4) {
        _simulatedStep++;
      }
      
      List<Map<String, String>> historySteps = [];
      String currentStatus = 'DIPROSES';
      String desc = 'Menunggu update';

      if (_simulatedStep >= 1) {
        currentStatus = 'DIKIRIM';
        desc = 'Pesanan dikirim';
        historySteps.add({
          'date': DateTime.now().toString().substring(0,19),
          'desc': 'Paket telah diserahkan ke pihak kurir',
          'location': 'KOTA ASAL'
        });
      }
      if (_simulatedStep >= 2) {
        historySteps.insert(0, {
          'date': DateTime.now().toString().substring(0,19),
          'desc': 'Paket sedang dalam perjalanan menuju kota tujuan',
          'location': 'PERJALANAN'
        });
      }
      if (_simulatedStep >= 3) {
        historySteps.insert(0, {
          'date': DateTime.now().toString().substring(0,19),
          'desc': 'Paket telah tiba di gudang tujuan',
          'location': 'KOTA TUJUAN'
        });
      }
      if (_simulatedStep >= 4) {
        currentStatus = 'DELIVERED';
        desc = 'Pesanan telah sampai';
        historySteps.insert(0, {
          'date': DateTime.now().toString().substring(0,19),
          'desc': 'Paket telah diterima oleh YBS',
          'location': 'LOKASI TUJUAN'
        });
      }

      _trackingData = {
        'summary': {
          'awb': _resiController.text,
          'courier': _selectedKurir!.toUpperCase(),
          'status': currentStatus,
          'date': DateTime.now().toString().substring(0,19),
          'desc': desc,
        },
        'history': historySteps
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Lacak Pengiriman", style: TextStyle(color: Color(0xFF1B2838), fontWeight: FontWeight.w800, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1B2838)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade200, height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(16), 
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFF2980B9).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.local_shipping_rounded, color: Color(0xFF2980B9), size: 24),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text("Nomor Resi Pengiriman", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF1B2838))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _resiController,
                    decoration: InputDecoration(
                      hintText: "Contoh: JP1234567890",
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2980B9), width: 1.5)),
                      prefixIcon: const Icon(Icons.confirmation_number_outlined, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _simulateNextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B2838),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading 
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                          : const Text("Lacak Sekarang", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tombol Simulasi (Dev)
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: (_isLoading || _simulatedStep >= 4) ? null : _simulateNextStep,
                      icon: const Icon(Icons.bug_report_outlined, size: 20),
                      label: Text(_simulatedStep >= 4 ? "Telah Sampai" : "Simulasi (Dev)", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2980B9),
                        side: BorderSide(color: _simulatedStep >= 4 ? Colors.grey : const Color(0xFF2980B9)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Error Message
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13))),
                  ],
                ),
              ),
            ],

            // Hasil Pelacakan
            if (_trackingData != null) ...[
              const SizedBox(height: 20),
              _buildSummaryCard(),
              const SizedBox(height: 16),
              _buildHistoryCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final summary = _trackingData!['summary'] ?? {};
    final detail = _trackingData!['detail'] ?? {};
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: Color(0xFF1A1A2E), size: 22),
              const SizedBox(width: 8),
              const Text("Info Pengiriman", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (summary['status'] ?? '').toString().toUpperCase() == 'DELIVERED'
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF9C3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  (summary['status'] ?? 'Dalam Proses').toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: (summary['status'] ?? '').toString().toUpperCase() == 'DELIVERED'
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFCA8A04),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _infoRow("Kurir", "${summary['courier'] ?? '-'}"),
          _infoRow("No. Resi", "${summary['awb'] ?? detail['awb'] ?? _resiController.text}"),
          _infoRow("Pengirim", "${detail['shipper'] ?? summary['origin'] ?? '-'}"),
          _infoRow("Penerima", "${detail['receiver'] ?? summary['destination'] ?? '-'}"),
          if (summary['date'] != null) _infoRow("Tanggal", "${summary['date']}"),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600))),
          const Text(": ", style: TextStyle(fontSize: 12)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildHistoryCard() {
    final history = _trackingData!['history'] as List<dynamic>? ?? [];
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
        child: const Center(child: Text("Belum ada riwayat perjalanan", style: TextStyle(color: Colors.grey))),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Riwayat Perjalanan", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 16),
          ...List.generate(history.length, (index) {
            final item = history[index];
            final isFirst = index == 0;
            final isLast = index == history.length - 1;
            return _buildTimelineItem(
              date: item['date'] ?? '',
              desc: item['desc'] ?? item['description'] ?? '',
              location: item['location'] ?? '',
              isFirst: isFirst,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String date,
    required String desc,
    required String location,
    required bool isFirst,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isFirst ? const Color(0xFF1A1A2E) : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: isFirst ? Border.all(color: const Color(0xFF1A1A2E).withValues(alpha: 0.3), width: 3) : null,
              ),
            ),
            if (!isLast) Container(width: 1.5, height: 50, color: Colors.grey.shade200),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                const SizedBox(height: 2),
                Text(desc, style: TextStyle(fontSize: 13, fontWeight: isFirst ? FontWeight.w600 : FontWeight.normal, color: isFirst ? const Color(0xFF1A1A2E) : Colors.black87)),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(location, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
