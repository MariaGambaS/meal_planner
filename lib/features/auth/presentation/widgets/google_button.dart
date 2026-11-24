import 'package:flutter/material.dart';

/// "Continue with Google" button with the multi-color G glyph drawn in code
/// (no network asset needed).
class GoogleButton extends StatelessWidget {
  const GoogleButton({required this.onPressed, this.loading = false, super.key});

  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: loading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const _GoogleG(size: 18),
      label: const Text('Continue with Google'),
    );
  }
}

class _GoogleG extends StatelessWidget {
  const _GoogleG({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    // Simple colored "G" so we don't depend on a remote image.
    return Text(
      'G',
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF4285F4),
      ),
    );
  }
}
