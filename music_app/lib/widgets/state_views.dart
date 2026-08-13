import 'package:flutter/material.dart';

/// نشانگر بارگذاری وسط صفحه
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// پیام وضعیت خالی/بدون نتیجه وسط صفحه
class EmptyStateView extends StatelessWidget {
  final String message;

  const EmptyStateView(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }
}
