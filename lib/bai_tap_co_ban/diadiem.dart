import 'package:flutter/material.dart';

class Mydiadiem extends StatelessWidget {
  const Mydiadiem({super.key}); 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA),
      body: Row(
        children: [
          const Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.only(left: 40.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Code lab",
                  style: TextStyle(
                    fontSize: 60,
                    color: Colors.lightBlue,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
          
          const VerticalDivider(width: 1, thickness: 1, color: Colors.black12),
          
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    block1(),
                    block2(),
                    block3(),
                    block4(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Block 1: Hình ảnh
  Widget block1() {
    return Image.network(
      'https://raw.githubusercontent.com/flutter/website/main/examples/layout/lakes/step5/images/lake.jpg',
      height: 240,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }

  // Block 2: Tiêu đề
  Widget block2() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Oeschinen Lake Campground',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Kandersteg, Switzerland',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const Icon(Icons.star, color: Colors.red),
          const SizedBox(width: 4),
          const Text('41'),
        ],
      ),
    );
  }

  // Block 3: Các nút bấm
  Widget block3() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _taoNutBam(Icons.call, 'CALL'),
          _taoNutBam(Icons.near_me, 'ROUTE'), 
          _taoNutBam(Icons.share, 'SHARE'),
        ],
      ),
    );
  }

  Widget block4() {
    return const Padding(
      padding: EdgeInsets.all(32.0),
      child: Text(
        'Lake Oeschinen lies at the foot of the Blüemlisalp in the Bernese Alps. '
        'Situated at 1,578 meters above sea level, it is one of the larger Alpine Lakes. '
        'A gondola ride from Kandersteg, followed by a half-hour walk through pastures '
        'and pine forests, leads you to the lake, which warms up to 20 degrees Celsius in the '
        'summer. Activities enjoyed here include rowing, and riding the summer toboggan run.',
        style: TextStyle(fontSize: 15, height: 1.5), 
        softWrap: true,
      ),
    );
  }
  
  Widget _taoNutBam(IconData icon, String chu) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 8),
        Text(
          chu,
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}