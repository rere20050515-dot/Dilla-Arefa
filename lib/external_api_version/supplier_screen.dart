import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/supplier_model.dart';
import '../services/supplier_api_service.dart';

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> {
  final SupplierApiService _apiService = SupplierApiService();
  late Future<List<SupplierModel>> _supplierFuture;

  @override
  void initState() {
    super.initState();
    _supplierFuture = _apiService.getSuppliers();
  }

  Future<void> _orderViaWhatsApp(SupplierModel supplier) async {
    const String waNumber = '6282285606131';
    final String pesan = Uri.encodeComponent(
      'Halo ${supplier.contactPerson} (${supplier.supplierName}), '
      'kami ingin memesan ulang (restock) barang untuk inventaris '
      'toko kami di ${supplier.city}. '
      'Mohon kirimkan katalog dan penawaran harga terbaru. '
      'Terima kasih!',
    );
    final Uri waUrl = Uri.parse('https://wa.me/$waNumber?text=$pesan');

    try {
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi WhatsApp.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuka WhatsApp: $e')));
    }
  }

  Future<void> _openWarehouseLocation(
    String lat,
    String lng,
    String name,
  ) async {
    final Uri mapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );

    try {
      if (await canLaunchUrl(mapsUrl)) {
        await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka titik lokasi di Google Maps.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuka Google Maps: $e')));
    }
  }

  Widget _buildSupplierCard(SupplierModel supplier, bool isMobile) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 14 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.amber.shade100,
                  child: const Icon(
                    Icons.storefront,
                    color: Colors.brown,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.supplierName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildInformationRow(
                        Icons.person_outline,
                        'PIC: ${supplier.contactPerson}',
                      ),
                      const SizedBox(height: 5),
                      _buildInformationRow(
                        Icons.location_city,
                        'Kota: ${supplier.city}',
                      ),
                      const SizedBox(height: 5),
                      _buildInformationRow(
                        Icons.phone,
                        'Telp: ${supplier.phone}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
              children: [
                Tooltip(
                  message: 'Buka lokasi gudang ${supplier.supplierName} di Google Maps',
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () {
                      _openWarehouseLocation(
                        supplier.lat,
                        supplier.lng,
                        supplier.supplierName,
                      );
                    },
                    icon: const Icon(Icons.location_on, color: Colors.red),
                    label: const Text('Google Maps'),
                  ),
                ),
                Tooltip(
                  message: 'Pesan ulang ke ${supplier.supplierName} via WhatsApp',
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _orderViaWhatsApp(supplier);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chat),
                    label: const Text('Pesan WhatsApp'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationRow(IconData icon, String information) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: Colors.grey.shade700),
        const SizedBox(width: 8),
        Expanded(
          child: Text(information, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pemasok (REST API)'),
        backgroundColor: Colors.amber.shade200,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 600;

          return FutureBuilder<List<SupplierModel>>(
            future: _supplierFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal mengambil data pemasok.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _supplierFuture = _apiService.getSuppliers();
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.store_outlined, size: 55, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'Data pemasok kosong.',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              final suppliers = snapshot.data!;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Informasi Pemasok',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Daftar pemasok yang terhubung '
                              'melalui REST API.',
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                      ...suppliers.map(
                        (supplier) => _buildSupplierCard(supplier, isMobile),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}