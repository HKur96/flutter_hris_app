import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';

class RadioCheckIndicator extends StatelessWidget {
  final bool isSelected;

  const RadioCheckIndicator({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      return const Padding(
        padding: EdgeInsets.only(top: 2),
        child: Icon(Icons.check_circle, color: AppColors.accent, size: 20),
      );
    }
    
    return Container(
      margin: const EdgeInsets.only(top: 2),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant),
      ),
    );
  }
}
