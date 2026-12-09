import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Small inline loading spinner used outside of full-list loading states.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: context.colors.primary,
      ),
    );
  }
}
