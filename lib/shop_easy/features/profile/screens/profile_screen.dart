import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../auth/screens/login_screen.dart';
import '../../cart/services/cart_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatGender(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'female':
        return 'Nữ';
      case 'male':
        return 'Nam';
      default:
        return '--';
    }
  }

  void _logout(BuildContext context) {
    AuthService.logout();
    CartService.instance.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final hoTen = user?.hoTen ?? 'Người dùng ShopEasy';
    final username = user?.username ?? '';
    final email = user?.email ?? 'Chưa đăng nhập';
    final imageUrl = user?.image;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang cá nhân'),
        backgroundColor: const Color(0xFF0B3C7B),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // ảnh đại diện
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFF1967D2),
              backgroundImage: hasImage ? NetworkImage(imageUrl) : null,
              child: !hasImage
                  ? const Icon(Icons.person, size: 52, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 12),

            // họ tên
            Text(
              hoTen,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            if (username.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '@$username',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1967D2),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              email,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // tuổi, giới tính, ngày sinh
            Row(
              children: [
                _infoCard(
                  icon: Icons.cake_outlined,
                  label: 'Tuổi',
                  value: user?.age != null ? '${user!.age}' : '--',
                ),
                _infoCard(
                  icon: Icons.wc_outlined,
                  label: 'Giới tính',
                  value: _formatGender(user?.gender),
                ),
                _infoCard(
                  icon: Icons.calendar_today_outlined,
                  label: 'Ngày sinh',
                  value: user?.birthDate ?? '--',
                ),
              ],
            ),
            const SizedBox(height: 20),

            // thông tin liên hệ
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.badge_outlined, color: Color(0xFF1967D2)),
                    title: const Text('Tên đăng nhập'),
                    subtitle: Text(username.isNotEmpty ? username : '--'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.email_outlined, color: Color(0xFF1967D2)),
                    title: const Text('Email'),
                    subtitle: Text(email),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined, color: Color(0xFF1967D2)),
                    title: const Text('Số điện thoại'),
                    subtitle: Text(user?.phone ?? 'Chưa cập nhật'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // nút đăng xuất
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Đăng xuất',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFF1967D2), size: 22),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                value,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
