import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'auth_theme.dart';
import 'login_page.dart';
import 'register_page.dart';
import 'login/widgets/auth_tab_switch.dart';

class AuthFlowPage extends StatefulWidget {
  final bool initialIsLogin;

  const AuthFlowPage({
    super.key,
    this.initialIsLogin = true,
  });

  @override
  State<AuthFlowPage> createState() => _AuthFlowPageState();
}

class _AuthFlowPageState extends State<AuthFlowPage>
    with SingleTickerProviderStateMixin {
  late bool isLogin;

  /// Porsi header. Form (kartu putih) memakai sisanya = 68%.
  static const double _headerRatio = 0.32;

  /// 241 frame @ 60fps = 4,0167 detik. Diperlambat 1.6x.
  static const Duration _lottieDuration =
      Duration(milliseconds: 6427);

  static const String _lottieAsset =
      'assets/lottie/food_market_app_interaction.json';

  late final AnimationController _lottieController =
      AnimationController(
        vsync: this,
        duration: _lottieDuration,
      )..repeat();

  @override
  void initState() {
    super.initState();
    isLogin = widget.initialIsLogin;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _lottieController
        ..stop()
        ..value = 0.42;
    } else if (!_lottieController.isAnimating) {
      _lottieController.repeat();
    }
  }

  @override
  void dispose() {
    _lottieController.dispose();
    super.dispose();
  }

  void switchTab(bool showLogin) {
    if (isLogin == showLogin) return;

    setState(() {
      isLogin = showLogin;
    });
  }

  Widget _buildForm({
    required bool visible,
    required Offset hiddenOffset,
    required Widget child,
    required Duration duration,
  }) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : hiddenOffset,
        duration: duration,
        curve: AuthTheme.curve,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: duration,
          curve: Curves.easeInOut,
          child: child,
        ),
      ),
    );
  }

  Widget _circle(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AuthTheme.onBrand.withValues(alpha: alpha),
      ),
    );
  }

  Widget _buildLottie() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(
          constraints.maxHeight,
          constraints.maxWidth * 0.86,
        );

        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: Lottie.asset(
              _lottieAsset,
              controller: _lottieController,
              fit: BoxFit.contain,
              frameRate: FrameRate(30),
              addRepaintBoundary: true,
              errorBuilder: (_, __, ___) =>
                  const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(double height) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: height,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -40,
              child: _circle(180, 0.07),
            ),
            Positioned(
              bottom: -70,
              left: -50,
              child: _circle(150, 0.05),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Area animasi mengisi semua ruang header.
                  Expanded(child: _buildLottie()),

                  const SizedBox(height: 4),

                  Text(
                    'CFood',
                    textAlign: TextAlign.center,
                    style: AuthTheme.text(
                      size: 38,
                      weight: FontWeight.w800,
                      color: AuthTheme.onBrand,
                      letterSpacing: -1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Makanan Berlebih, Harga Lebih Hemat',
                    textAlign: TextAlign.center,
                    style: AuthTheme.text(
                      size: 13,
                      weight: FontWeight.w600,
                      color: AuthTheme.onBrand
                          .withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required double keyboardInset,
    required Duration duration,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: AuthTheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AuthTheme.radiusCard),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tab SELALU tampil, termasuk saat keyboard menyala.
          // Tidak ada AnimatedSize lagi => tab tidak pernah hilang
          // dan tidak ada jeda saat keyboard ditutup.
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: AuthTabSwitch(
              isLogin: isLogin,
              onTabChanged: switchTab,
            ),
          ),
          const SizedBox(height: 25),

          // Inset keyboard hanya memangkas area form di dalam
          // kartu, bukan kartunya => tidak ada hijau tersingkap.
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: keyboardInset),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildForm(
                    visible: isLogin,
                    hiddenOffset: const Offset(-0.06, 0),
                    duration: duration,
                    child: LoginPage(
                      onSwitchTab: switchTab,
                    ),
                  ),
                  _buildForm(
                    visible: !isLogin,
                    hiddenOffset: const Offset(0.06, 0),
                    duration: duration,
                    child: RegisterPage(
                      onSwitchTab: switchTab,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthTheme.brand,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final headerHeight =
                constraints.maxHeight * _headerRatio;
            final keyboardInset =
                MediaQuery.viewInsetsOf(context).bottom;
            final reduceMotion =
                MediaQuery.disableAnimationsOf(context);
            final duration = reduceMotion
                ? Duration.zero
                : AuthTheme.normal;

            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: headerHeight,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AuthTheme.brandGradient,
                    ),
                  ),
                ),
                _buildHeader(headerHeight),
                Positioned.fill(
                  top: headerHeight,
                  child: _buildCard(
                    keyboardInset: keyboardInset,
                    duration: duration,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}