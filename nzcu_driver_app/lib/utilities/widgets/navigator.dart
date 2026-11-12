import 'package:flutter/material.dart';

class CustomNavigator {
  CustomNavigator._();

  static const Duration _transitionDuration = Duration(milliseconds: 350);

  static const Curve _transitionCurve = Curves.easeInOut;

  /// Pop current route safely.
  static void pop<T extends Object?>(BuildContext context, {T? result}) {
    final navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.pop<T>(result);
    }
  }

  /// Push a new route.
  static Future<T?> push<T extends Object?>(
    BuildContext context,
    Widget page, {
    TransitionType transition = TransitionType.slideRight,
  }) {
    return Navigator.of(context).push<T>(_buildPageRoute<T>(page, transition));
  }

  /// Replace current route with a new route.
  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    BuildContext context,
    Widget page, {
    TransitionType transition = TransitionType.slideRight,
    TO? result,
  }) {
    return Navigator.of(context).pushReplacement<T, TO>(
      _buildPageRoute<T>(page, transition),
      result: result,
    );
  }

  /// Remove all previous routes and open a new route.
  static Future<T?> removeUntil<T extends Object?>(
    BuildContext context,
    Widget page, {
    TransitionType transition = TransitionType.slideRight,
  }) {
    return Navigator.of(context).pushAndRemoveUntil<T>(
      _buildPageRoute<T>(page, transition),
      (route) => false,
    );
  }

  /// Build page route with selected transition.
  static PageRouteBuilder<T> _buildPageRoute<T extends Object?>(
    Widget page,
    TransitionType transition,
  ) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: transition == TransitionType.none
          ? Duration.zero
          : _transitionDuration,
      reverseTransitionDuration: transition == TransitionType.none
          ? Duration.zero
          : _transitionDuration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: _transitionCurve,
          reverseCurve: _transitionCurve,
        );

        switch (transition) {
          case TransitionType.slideLeft:
            return _slideTransition(child, curvedAnimation, const Offset(1, 0));

          case TransitionType.slideRight:
            return _slideTransition(
              child,
              curvedAnimation,
              const Offset(-1, 0),
            );

          case TransitionType.slideTop:
            return _slideTransition(child, curvedAnimation, const Offset(0, 1));

          case TransitionType.slideBottom:
            return _slideTransition(
              child,
              curvedAnimation,
              const Offset(0, -1),
            );

          case TransitionType.fade:
            return FadeTransition(opacity: curvedAnimation, child: child);

          case TransitionType.scale:
            return ScaleTransition(
              scale: Tween<double>(
                begin: 0.9,
                end: 1.0,
              ).animate(curvedAnimation),
              child: child,
            );

          case TransitionType.rotation:
            return RotationTransition(
              turns: Tween<double>(
                begin: 0.95,
                end: 1.0,
              ).animate(curvedAnimation),
              child: child,
            );

          case TransitionType.size:
            return Align(
              alignment: Alignment.center,
              child: SizeTransition(sizeFactor: curvedAnimation, child: child),
            );

          case TransitionType.none:
            return child;
        }
      },
    );
  }

  /// Slide transition helper.
  static Widget _slideTransition(
    Widget child,
    Animation<double> animation,
    Offset begin,
  ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: begin,
        end: Offset.zero,
      ).animate(animation),
      child: child,
    );
  }
}

/// Available navigation transition types.
enum TransitionType {
  none,
  slideLeft,
  slideRight,
  slideTop,
  slideBottom,
  fade,
  scale,
  rotation,
  size,
}
