import 'package:flutter/material.dart';

class MyBo extends StatelessWidget {
  const MyBo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal, // Nền xanh cổ vịt
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Căn giữa toàn bộ theo chiều dọc
          children: [
            avatar(),
            MyName(),
            const SizedBox(height: 20), 
            // Hiện thẻ Số điện thoại
            _buildInfoCard(Icons.phone, '+1 234 567 890'),
            
            // Hiện thẻ Email
            _buildInfoCard(Icons.email, 'john.doe@email.com'),
          ],
        ),
      ),
    );
  }
}

// 1. Hàm tạo Avatar
Widget avatar() {
  return const CircleAvatar(
    radius: 50,
    backgroundImage: NetworkImage(
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQHP5cV28OOIxx_N3kqcGAgmf-ecmq-skPB1dhyN9cY1Q&s=10',
    ),
  );
}

// 2. Hàm tạo Tên và Gạch ngang
Widget MyName() {
  return Padding(
    padding: const EdgeInsets.only(top: 20.0),
    child: Column(
      children: [
        const Text(
          'John Doe',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'FLUTTER DEVELOPER',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white70,
            letterSpacing: 2.5, // Giãn cách các chữ cái ra cho đẹp
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 150,
          child: Divider(
          color: Colors.teal.shade100,
          thickness: 1,
          ),
        ),
      ],
    ),
  );
}
// 3. Hàm phụ trợ để tạo Thẻ thông tin (dùng chung cho cả SĐT và Email)
Widget _buildInfoCard(IconData icon, String text) {
  return Card( // Dùng Card để tạo hộp màu trắng bo góc có đổ bóng
  
    color: Colors.white,
    margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 40.0),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(25.0),
    ),
    child: Padding(
      padding: const EdgeInsets.all(15.0),
      child: Row( // Dùng Row để xếp Icon nằm ngang hàng với Chữ
        children: [
          Icon(
            icon,
            color: Colors.teal, // Icon màu xanh
            size: 28,
          ),
          const SizedBox(width: 25.0), // Khoảng trống giữa Icon và Chữ
          Text(
            text,
            style: const TextStyle(
              color: Colors.teal, // Chữ màu xanh
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}