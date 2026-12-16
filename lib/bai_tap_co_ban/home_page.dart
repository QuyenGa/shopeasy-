import 'package:flutter/material.dart';

class MyHomePage extends StatelessWidget {
  const new({super.key});
  String getUrl() {
    return "https://plus.unsplash.com/premium_photo-1776205955471-0a6d0e5c185d?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Center(
            child: Text(
              "Xin chào các bạn",
              style: TextStyle(fontSize: 30, 
              fontWeight: FontWeight.bold, color: Colors.blue, ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Lập trình ứng dụng di động với Flutter"
          ),
          const SizedBox(height: 10),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Icon(Icons.access_alarm_outlined, size: 50, color: Colors.blue),
              Icon(Icons.accessibility_rounded, size: 50, color: Colors.green),
              Icon(Icons.account_balance, size: 50, color: Colors.red),
            ],
          ),
          const SizedBox(height: 10),
        Image.network(
            getUrl(),
            width: 300,
            height: 200,
        ),

        ],
      ),
    );
  }
}