import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/layout/window_card.dart';
import 'package:quran_app/router/custom_transition.dart';

class CustomGoRoute extends GoRoute {
  CustomGoRoute({
    required super.path,
    super.name,
    required this.page,
    this.isCard = false,
    super.routes = const <RouteBase>[],
  }) : super(
          pageBuilder: (context, state) {
            return transitionPage(
              context: context,
              state: state,
              child: page,
              isCard: isCard,
            );
          },
        );
  final Widget page;

  /// Whether it is a [WindowCard].
  final bool isCard;
}
