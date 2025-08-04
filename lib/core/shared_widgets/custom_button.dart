// lib/core/shared/widgets/custom_button.dart

import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
     this.onPressed,
    this.isLoading = false,
  });


  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      // This logic now works because the ElevatedButton's onPressed
      // is disabled if the value is null.
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
      )
          : Text(text.toUpperCase()),
    );
  }
}