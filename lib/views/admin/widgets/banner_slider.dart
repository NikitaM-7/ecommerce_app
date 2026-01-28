import 'package:flutter/material.dart';

class BannerSlider extends StatelessWidget {
  final List<String> banners; // ✅ must match the name you use
  const BannerSlider({super.key, required this.banners}); // ✅ named parameter

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox();

    return SizedBox(
      height: 180,
      child: PageView.builder(
        itemCount: banners.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                banners[index],
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }
}
