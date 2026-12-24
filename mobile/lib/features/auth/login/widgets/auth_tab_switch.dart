import 'package:flutter/material.dart';

import '../../auth_theme.dart';

class AuthTabSwitch extends StatelessWidget {
  final bool isLogin;
  final ValueChanged<bool>? onTabChanged;

  const AuthTabSwitch({
    super.key,
    required this.isLogin,
    this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : AuthTheme.normal;

    return Semantics(
      label: 'Pilih halaman Masuk atau Daftar',
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AuthTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(
            AuthTheme.radiusField,
          ),
          border: Border.all(color: AuthTheme.outline),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth =
                (constraints.maxWidth - 8) / 2;

            return Stack(
              children: [
                // Satu indicator yang meluncur, bukan dua container.
                AnimatedPositioned(
                  left: isLogin ? 4 : 4 + tabWidth,
                  top: 4,
                  width: tabWidth,
                  height: constraints.maxHeight - 8,
                  duration: duration,
                  curve: AuthTheme.curve,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AuthTheme.brandGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AuthTheme.brand
                              .withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    _tab(
                      label: 'Masuk',
                      active: isLogin,
                      duration: duration,
                      onTap: () {
                        if (!isLogin) {
                          onTabChanged?.call(true);
                        }
                      },
                    ),
                    _tab(
                      label: 'Daftar',
                      active: !isLogin,
                      duration: duration,
                      onTap: () {
                        if (isLogin) {
                          onTabChanged?.call(false);
                        }
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tab({
    required String label,
    required bool active,
    required Duration duration,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: duration,
            curve: AuthTheme.curve,
            style: AuthTheme.text(
              size: 14,
              weight: FontWeight.w700,
              color: active
                  ? AuthTheme.onBrand
                  : AuthTheme.onSurfaceVariant,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}