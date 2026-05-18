// ==========================================
// FILE: lib/presentation/screens/user/user_dashboard.dart
// ==========================================
import 'package:flutter/material.dart';
import '../login_screen.dart';
import 'cart_screen.dart';
import 'kasir_screen.dart';
import 'transaction_history_screen.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  Widget buildMenu({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.8),
              color,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(2, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 45, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DIALOG LOGOUT
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Yakin ingin keluar?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (!context.mounted) return;

    if (confirm == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kasir Dashboard"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            // MULAI TRANSAKSI
            buildMenu(
              context: context,
              title: "Mulai Transaksi",
              icon: Icons.qr_code_scanner,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const KasirScreen()),
                );
              },
            ),
            // KERANJANG
            buildMenu(
              context: context,
              title: "Keranjang",
              icon: Icons.shopping_cart,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              },
            ),
            // RIWAYAT
            buildMenu(
              context: context,
              title: "Riwayat",
              icon: Icons.history,
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const TransactionHistoryScreen()),
                );
              },
            ),
            // CETAK ULANG STRUK
            buildMenu(
              context: context,
              title: "Cetak Struk",
              icon: Icons.print,
              color: Colors.purple,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Gunakan menu Riwayat untuk cetak ulang"),
                  ),
                );
              },
            ),
            // LOGOUT
            buildMenu(
              context: context,
              title: "Logout",
              icon: Icons.logout,
              color: Colors.red,
              onTap: () {
                _logout(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
