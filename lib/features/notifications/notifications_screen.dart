import 'package:flutter/material.dart';

import '../../core/theme/pinwron_style.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Text(
          'You are all caught up! New activity will appear here when notifications are connected.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted),
        ),
      ),
    ),
  );
}
