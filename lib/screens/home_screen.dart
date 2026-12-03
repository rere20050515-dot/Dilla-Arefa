import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../provider_version/stock_provider.dart';
import '../provider_version/stock_provider_screen.dart';
import '../riverpod_version/stock_riverpod_screen.dart';
import '../external_api_version/supplier_screen.dart';
import '../utils/responsive_helper.dart';
import '../widgets/responsive_statistic_card.dart';
import 'dashboard_ui_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;
    final bool isAdmin = authService.isAdmin;
    final items = context.watch<StockProvider>().items;
    final int totalItems = items.length;
    final int totalStock = items.fold(0, (sum, item) => sum + item.stock);
    final int lowStock = items.where((item) => item.stock <= 5).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Toko'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar dari aplikasi',
            onPressed: () async {
              await authService.signOut();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final bool isMobile = screenWidth < 600;
          final bool isTablet = screenWidth >= 600 && screenWidth < 900;
          final int statColumns = ResponsiveHelper.getGridColumns(screenWidth);

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.getContentWidth(screenWidth),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      color: isAdmin
                          ? Colors.blue.shade50
                          : Colors.teal.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: isAdmin
                                      ? Colors.blue
                                      : Colors.teal,
                                  child: Icon(
                                    isAdmin
                                        ? Icons.admin_panel_settings
                                        : Icons.person,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Selamat Datang,',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        user?.email ?? 'Pengguna',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Tooltip(
                              message: 'Ubah peran pengguna untuk pengujian',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () async {
                                  final currentIsAdmin = authService.isAdmin;
                                  final newRole = currentIsAdmin
                                      ? 'KASIR'
                                      : 'ADMIN';
                                  final emailPrefix =
                                      user?.email?.split('@')[0] ?? 'User';
                                  await user?.updateDisplayName(
                                    '$newRole:$emailPrefix',
                                  );
                                  await user?.reload();
                                  if (context.mounted) {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const HomeScreen(),
                                      ),
                                    );
                                  }
                                },
                                child: Chip(
                                  avatar: Icon(
                                    isAdmin
                                        ? Icons.admin_panel_settings
                                        : Icons.badge,
                                  ),
                                  label: Text(
                                    isAdmin
                                        ? 'Peran: ADMINISTRATOR (Klik untuk ubah)'
                                        : 'Peran: KASIR / STAFF (Klik untuk jadi Admin)',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: statColumns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: isMobile ? 1.25 : 1.5,
                      children: [
                        ResponsiveStatisticCard(
                          title: 'Jenis Barang',
                          value: '$totalItems',
                          icon: Icons.inventory_2,
                          color: Colors.blue,
                        ),
                        ResponsiveStatisticCard(
                          title: 'Total Stok',
                          value: '$totalStock',
                          icon: Icons.layers,
                          color: Colors.teal,
                        ),
                        ResponsiveStatisticCard(
                          title: 'Stok Menipis',
                          value: '$lowStock',
                          icon: Icons.warning_amber,
                          color: Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Menu Inventaris Toko',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pilih menu untuk mengelola inventaris toko.',
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    _buildMenuCard(
                      context: context,
                      title: 'Kelola Stok Inventaris',
                      subtitle: 'Menggunakan Provider',
                      icon: Icons.inventory_2,
                      color: Colors.blue,
                      compact: isMobile,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StockProviderScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context: context,
                      title: 'Kelola Stok Inventaris',
                      subtitle: 'Menggunakan Riverpod',
                      icon: Icons.bolt,
                      color: Colors.deepPurple,
                      compact: isMobile,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StockRiverpodScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context: context,
                      title: 'Desain Dashboard UI',
                      subtitle: 'Implementasi desain UI/UX Figma',
                      icon: Icons.design_services,
                      color: Colors.indigo,
                      compact: isMobile,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DashboardUIScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    if (isAdmin)
                      _buildMenuCard(
                        context: context,
                        title: 'Order Pemasok',
                        subtitle: 'Informasi pemasok dan Google Maps',
                        icon: Icons.local_shipping,
                        color: Colors.orange.shade800,
                        compact: isMobile,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SupplierScreen(),
                            ),
                          );
                        },
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lock,
                                color: Colors.grey,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Menu pemesanan pemasok hanya '
                                  'dapat diakses oleh Admin.',
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      'Smart Inventory Toko',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Sistem Pengelolaan Inventaris Toko',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                    if (isTablet || !isMobile) const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool compact,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: '$title ($subtitle)',
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(compact ? 16 : 20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
