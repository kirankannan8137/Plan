import 'package:flutter/material.dart';
import 'package:plan_app/core/constants/shared_preference.dart';
import 'package:plan_app/view/home_screen/home_screen.dart';
import 'package:plan_app/view/welcome_screen/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _textAnimation;
  final String _targetText = "Plan";

  @override
  void initState() {
    super.initState();
    // Total duration for typing and pausing
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _textAnimation = IntTween(begin: 0, end: _targetText.length).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Pause at the end of typing before reversing
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted) _controller.reverse();
        });
      } else if (status == AnimationStatus.dismissed) {
        // Once reversed (erased), navigate to the next screen
        navigateTo();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void navigateTo() async {
    bool status = await SharedPreference().getOnboardStatus();
    if (!mounted) return;

    final Widget nextScreen = status
        ? const HomeScreen()
        : const OnBoardingScreen();

    // Premium transition to the next screen
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 0.05);
          const end = Offset.zero;
          const curve = Curves.easeOutQuart;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(tween),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.98,
                  end: 1.0,
                ).animate(CurvedAnimation(parent: animation, curve: curve)),
                child: child,
              ),
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color.fromRGBO(248, 249, 255, 1)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _textAnimation,
            builder: (context, child) {
              String visibleText = _targetText.substring(
                0,
                _textAnimation.value,
              );
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    visibleText,
                    style: const TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w900,
                      color: Color.fromRGBO(78, 79, 202, 1),
                      letterSpacing: -4,
                    ),
                  ),
                  // Blinking cursor that disappears when navigation starts
                  _CursorBlink(
                    child: Text(
                      '|',
                      style: TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.w200,
                        color: const Color.fromRGBO(
                          78,
                          79,
                          202,
                          1,
                        ).withOpacity(0.4),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CursorBlink extends StatefulWidget {
  final Widget child;
  const _CursorBlink({required this.child});

  @override
  State<_CursorBlink> createState() => _CursorBlinkState();
}

class _CursorBlinkState extends State<_CursorBlink>
    with SingleTickerProviderStateMixin {
  late AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _cursorController, child: widget.child);
  }
}
