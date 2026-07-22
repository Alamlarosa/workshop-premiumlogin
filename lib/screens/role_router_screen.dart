import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'student/student_home_screen.dart';
import 'admin/admin_home_screen.dart';

/// Widget ini adalah inti dari "Role Routing".
/// Setelah login, provider membaca role dari tabel profiles,
/// lalu widget ini otomatis mengarahkan ke Beranda Mahasiswa
/// atau Dasbor Admin sesuai role tersebut.
class RoleRouterScreen extends StatelessWidget {
  const RoleRouterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Profile belum selesai di-fetch dari Supabase -> tampilkan loading
        if (authProvider.profile == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Baca role, lalu arahkan ke screen yang sesuai
        if (authProvider.isAdmin) {
          return const AdminHomeScreen();
        } else {
          return const StudentHomeScreen();
        }
      },
    );
  }
}
