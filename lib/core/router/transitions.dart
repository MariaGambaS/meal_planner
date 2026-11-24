import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Reusable page builders so every route uses the same, short motion.
/// All durations stay in the 200-400 ms range with the theme's curves.
const Duration _kDuration = Duration(milliseconds: 300);

/// Shared axis vertical: detail screens and settings.
CustomTransitionPage<T> sharedAxisVerticalPage<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: _kDuration,
    reverseTransitionDuration: _kDuration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: SharedAxisTransitionType.vertical,
        child: child,
      );
    },
  );
}

/// Shared axis horizontal: auth screens (login <-> register).
CustomTransitionPage<T> sharedAxisHorizontalPage<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: _kDuration,
    reverseTransitionDuration: _kDuration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: SharedAxisTransitionType.horizontal,
        child: child,
      );
    },
  );
}

/// Plain fade: splash -> app and the bottom-nav branches.
CustomTransitionPage<T> fadePage<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: _kDuration,
    reverseTransitionDuration: _kDuration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      );
    },
  );
}
