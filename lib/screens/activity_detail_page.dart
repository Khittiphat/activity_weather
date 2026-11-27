import 'package:flutter/material.dart';

class ActivityDetailPage extends StatelessWidget {
  final Map<String, String> item;

  const ActivityDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item['title']!)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item['date']!),
            const SizedBox(height: 16),
            Text(item['detail']!),
          ],
        ),
      ),
    );
  }
}