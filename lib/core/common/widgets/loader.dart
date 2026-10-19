import 'package:flutter/material.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';

class Loader extends StatelessWidget {
  const Loader({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: const CircularProgressIndicator(
          strokeWidth: 3,
          color: AppPallete.gold,
        ),
      ),
    );
  }
}
