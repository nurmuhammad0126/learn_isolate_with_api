import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// ShimmerLoading - Loading state uchun shimmer effect widget
// Bu widget widgets folder ichida joylashgan va qayta ishlatilishi mumkin

class ShimmerLoading extends StatelessWidget {
  // Ko'rsatiladigan itemlar soni (default: 10)
  final int itemCount;

  const ShimmerLoading({
    super.key,
    this.itemCount = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Shimmer.fromColors(
            // Shimmer effect uchun ranglar
            baseColor: Colors.grey.shade300, // Asosiy rang
            highlightColor: Colors.grey.shade100, // Yoritilgan rang
            child: const ListTile(
              // Avatar placeholder
              leading: CircleAvatar(backgroundColor: Colors.white),
              // Title placeholder
              title: SizedBox(
                height: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.white),
                ),
              ),
              // Subtitle placeholder
              subtitle: Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Colors.white),
                      ),
                    ),
                    SizedBox(height: 4),
                    SizedBox(
                      height: 12,
                      width: 200,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

