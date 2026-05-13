// Lokasi: lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/user_session.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Konstanta Tema Profesional Dark
  static const Color primaryColor = Color(0xFF38BDF8);
  static const Color backgroundColor = Color(0xFF0F172A);
  static const Color surfaceColor = Color(0xFF1E293B);
  static const Color textColor = Color(0xFFF8FAFC);
  static const Color subTextColor = Color(0xFF94A3B8);

  void _handleLogout(BuildContext context) {
    UserSession().clearSession();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = UserSession().userData;
    final String imageUrl = user?['image'] ?? 'https://via.placeholder.com/150';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Profil Profesional',
          style: GoogleFonts.poppins(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: surfaceColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          children: [
            _buildProfileHeader(imageUrl, user),
            const SizedBox(height: 32),

            // Kategori: Informasi Personal & Fisik
            _buildInfoCard(
              title: 'Informasi Personal',
              iconHeader: Icons.person_outline_rounded,
              children: [
                _buildDataRow(
                  Icons.cake_outlined,
                  'Tanggal Lahir',
                  user?['birthDate'] ?? '-',
                ),
                _buildDataRow(
                  Icons.query_stats_rounded,
                  'Umur',
                  user?['age']?.toString() ?? '-',
                ),
                _buildDataRow(
                  Icons.transgender_rounded,
                  'Gender',
                  user?['gender'] ?? '-',
                ),
                _buildDataRow(
                  Icons.bloodtype_outlined,
                  'Golongan Darah',
                  user?['bloodGroup'] ?? '-',
                ),
                _buildDataRow(
                  Icons.straighten_rounded,
                  'Tinggi / Berat',
                  '${user?['height'] ?? '-'} cm / ${user?['weight'] ?? '-'} kg',
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Kategori: Kontak & Lokasi
            _buildInfoCard(
              title: 'Kontak & Alamat',
              iconHeader: Icons.contact_mail_outlined,
              children: [
                _buildDataRow(
                  Icons.email_outlined,
                  'Email',
                  user?['email'] ?? '-',
                ),
                _buildDataRow(
                  Icons.phone_android_rounded,
                  'Nomor Telepon',
                  user?['phone'] ?? '-',
                ),
                _buildDataRow(
                  Icons.location_on_outlined,
                  'Kota',
                  user?['address']?['city'] ?? '-',
                ),
                _buildDataRow(
                  Icons.map_outlined,
                  'Alamat',
                  user?['address']?['address'] ?? '-',
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Kategori: Pekerjaan & Pendidikan
            _buildInfoCard(
              title: 'Pekerjaan & Pendidikan',
              iconHeader: Icons.work_history_outlined,
              children: [
                _buildDataRow(
                  Icons.business_rounded,
                  'Instansi',
                  user?['company']?['name'] ?? '-',
                ),
                _buildDataRow(
                  Icons.badge_outlined,
                  'Jabatan',
                  user?['company']?['title'] ?? '-',
                ),
                _buildDataRow(
                  Icons.lan_outlined,
                  'Departemen',
                  user?['company']?['department'] ?? '-',
                ),
                _buildDataRow(
                  Icons.school_outlined,
                  'Universitas',
                  user?['university'] ?? '-',
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Kategori: Keamanan & Data Teknis
            _buildInfoCard(
              title: 'Informasi Teknis',
              iconHeader: Icons.settings_ethernet_rounded,
              children: [
                _buildDataRow(
                  Icons.fingerprint_rounded,
                  'ID Sistem',
                  user?['id']?.toString() ?? '-',
                ),
                _buildDataRow(
                  Icons.language_rounded,
                  'IP Address',
                  user?['ip'] ?? '-',
                ),
                _buildDataRow(
                  Icons.router_rounded,
                  'MAC Address',
                  user?['macAddress'] ?? '-',
                ),
                _buildDataRow(
                  Icons.vpn_key_outlined,
                  'Role Akun',
                  user?['role'] ?? '-',
                  isAccent: true,
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String imageUrl, Map<String, dynamic>? user) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: primaryColor, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.15),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 55,
            backgroundImage: NetworkImage(imageUrl),
            backgroundColor: surfaceColor,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${user?['firstName'] ?? ''} ${user?['lastName'] ?? ''}',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '@${user?['username'] ?? '-'}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData iconHeader,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(iconHeader, color: primaryColor, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Colors.white10, height: 1),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDataRow(
    IconData icon,
    String label,
    String value, {
    bool isAccent = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: subTextColor.withValues(alpha: 0.6), size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: subTextColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isAccent ? primaryColor : textColor,
                    fontWeight: isAccent ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
