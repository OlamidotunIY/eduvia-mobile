import 'package:flutter/material.dart';

class Loader extends StatelessWidget {
  const Loader({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[const SizedBox(height: 16), Text(message!)],
          ],
        ),
      ),
    );
  }
}
