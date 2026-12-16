
import 'dart:async';
import 'package:flutter/material.dart';

// CLASS CHINH: CHON VERSION MUON CHAY
class MySlider extends StatelessWidget {
  const MySlider({super.key});

  // Doi so 1, 2 hoac 3 de chon version
  static const int version = 2;

  @override
  Widget build(BuildContext context) {
    if (version == 1) {
      return MySliderV1();
    } else if (version == 2) {
      return MySliderV2();
    } else {
      return MySliderV3();
    }
  }
}


// VERSION 1: Cuon anh ngang co ban
class MySliderV1 extends StatelessWidget {
  MySliderV1({super.key});

  final List<String> images = [
    'https://picsum.photos/id/1018/600/300',
    'https://picsum.photos/id/1015/600/300',
    'https://picsum.photos/id/1019/600/300',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < images.length; i++)
              Container(
                width: 300,
                margin: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    images[i],
                    fit: BoxFit.cover,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


// VERSION 2: Tu dong cuon lien tuc sang phai
class MySliderV2 extends StatefulWidget {
  const MySliderV2({super.key});

  @override
  State<MySliderV2> createState() => _MySliderV2State();
}

class _MySliderV2State extends State<MySliderV2> {
  final ScrollController controller = ScrollController();

  Timer? timer;

  final List<String> images = [
    'https://picsum.photos/id/10/400/300',
    'https://picsum.photos/id/20/400/300',
    'https://picsum.photos/id/30/400/300',
  ];

  // Toc do cuon: tang so nay de chay nhanh hon
  double tocDo = 3;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(
      const Duration(milliseconds: 16),
      (timer) {
        if (!controller.hasClients) return;

        double max = controller.position.maxScrollExtent;

        // Khi gan cuoi danh sach, them noi dung phia sau
        if (controller.offset >= max - 600) {
          controller.jumpTo(controller.offset - 300);
        }

        // Luon di ve phia truoc
        controller.jumpTo(controller.offset + tocDo);
      },
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: PageView.builder(
        // Giu kieu giao dien cua Version 2 ban dau
        controller: PageController(viewportFraction: 0.7),
        itemCount: 1000,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                images[index % images.length],
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }
}


// VERSION 3: Vuot anh co cham chi vi tri
class MySliderV3 extends StatefulWidget {
  const MySliderV3({super.key});

  @override
  State<MySliderV3> createState() => _MySliderV3State();
}

class _MySliderV3State extends State<MySliderV3> {
  final PageController controller = PageController();

  int currentIndex = 0;

  final List<String> images = [
    'https://picsum.photos/id/1018/600/300',
    'https://picsum.photos/id/1015/600/300',
    'https://picsum.photos/id/1019/600/300',
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: controller,
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    images[index],
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < images.length; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: currentIndex == i ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: currentIndex == i
                      ? Colors.blue
                      : Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
