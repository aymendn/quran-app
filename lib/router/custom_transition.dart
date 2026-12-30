import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show Override;
import 'package:quran_app/layout/window_card.dart';
import 'package:quran_app/layout/window_layout.dart';

CustomTransitionPage transitionPage<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
  List<Override> providerScopeOverrides = const [],
  bool isCard = false,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    name: state.name,
    child: providerScopeOverrides.isEmpty
        ? child
        : ProviderScope(
            overrides: providerScopeOverrides,
            child: child,
          ),
    // What is behind a card stays in sight
    opaque: !isCard,
    transitionDuration: 320.ms,
    reverseTransitionDuration: 280.ms,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (WindowLayout.of(context).isLarge) {
        // Sliding a whole window is too much
        return isCard
            ? WindowCard(
                animation: animation,
                covering: secondaryAnimation,
                child: child,
              )
            : FadeTransition(
                opacity: CurveTween(curve: Curves.easeOut).animate(animation),
                child: child,
              );
      }
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: const Offset(0.0, 0.0),
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuint,
          reverseCurve: Curves.easeOutQuint.flipped,
        )),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 0.0),
            end: const Offset(-1.0, 0.0),
          ).animate(CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutQuint,
            reverseCurve: Curves.easeOutQuint.flipped,
          )),
          child: child,
        ),
      );
    },
  );
}

// Fadethrough transition
CustomTransitionPage fadeThroughTransitionPage<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage(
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
