import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/widgets/brand_logo.dart';

/// Shown while the auth state (and household status) is being resolved.
/// The router redirects away as soon as that is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final noAnim = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo()
                .animate(target: noAnim ? 1 : null)
                .scale(
                  duration: 400.ms,
                  curve: Curves.easeOutCubic,
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1, 1),
                )
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 40),
            if (!noAnim)
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
          ],
        ),
      ),
    );
  }
}
