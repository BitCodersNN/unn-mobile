// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/app/navigation/app_router.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';
import 'package:unn_mobile/app/shell/main_page_scaffold.dart';
import 'package:unn_mobile/app/shell/navigation_preferences.dart';
import 'package:unn_mobile/app/shell/tab_bar/main_page_navigation_bar.dart';
import 'package:unn_mobile/core/misc/app_open_tracker.dart';
import 'package:unn_mobile/core/misc/birthday/birthday_greeting_manager.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/giveaway_promo_manager.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/ui/birthday/birthday_greeting_host.dart';
import 'package:unn_mobile/ui/giveaway_promo/giveaway_promo_dialog.dart';
import 'package:unn_mobile/ui/widgets/dialogs/analytics_confirm_dialog.dart';
import 'package:unn_mobile/ui/widgets/dialogs/changelog_dialog.dart';

class MainPage extends StatefulWidget {
  final StatefulNavigationShell shell;
  final NavigationPreferences preferences;
  final ValueListenable<bool> onlineStatus;
  final CurrentUserSyncStorage userStorage;
  final AppOpenTracker appOpenTracker;
  final BirthdayGreetingManager birthdayGreetingManager;
  final GiveawayPromoManager giveawayPromoManager;
  final Future<bool> Function(String url)? onOpenPromoUrl;

  const MainPage({
    required this.shell,
    required this.preferences,
    required this.onlineStatus,
    required this.userStorage,
    required this.appOpenTracker,
    required this.birthdayGreetingManager,
    required this.giveawayPromoManager,
    this.onOpenPromoUrl,
    super.key,
  });

  @override
  State<MainPage> createState() => MainPageState();
}

class MainPageState extends State<MainPage> {
  bool get _canPresentGiveawayPromo =>
      mounted &&
      (WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed) &&
      (ModalRoute.of(context)?.isCurrent ?? false);

  Future<void> _showStartupDialogs() async {
    await _showVersionStartupDialogs();
    await _showGiveawayPromoIfEligible();
  }

  Future<void> _showVersionStartupDialogs() async {
    if (!await widget.appOpenTracker.isFirstTimeOpenOnVersion()) {
      return;
    }
    if (!mounted) {
      return;
    }
    await showAnalyticsConfirmation(context);
    if (!mounted) {
      return;
    }
    await showChangelogDialog(context);
  }

  Future<void> _showGiveawayPromoIfEligible() async {
    if (!_canPresentGiveawayPromo) {
      return;
    }
    final promoManager = widget.giveawayPromoManager;
    final resolved = await promoManager.pickAnnouncementForLaunch();
    if (resolved == null || !mounted || !_canPresentGiveawayPromo) {
      return;
    }
    await showResolvedGiveawayPromoDialog(
      context,
      resolved: resolved,
      promoManager: promoManager,
      onOpenUrl: widget.onOpenPromoUrl,
    );
  }

  bool isRootScreen(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return AppRouter.of(context).configuration.tabs
        .any((r) => mainPageTabLocation(r.pagePath) == location);
  }

  @override
  Widget build(BuildContext context) => BirthdayGreetingHost(
    userStorage: widget.userStorage,
    manager: widget.birthdayGreetingManager,
    onComplete: _showStartupDialogs,
    child: MainPageScaffold(
      body: widget.shell,
      navigationBuilder: (axis) => ValueListenableBuilder<bool>(
        valueListenable: widget.onlineStatus,
        builder: (context, isOnline, _) {
          final router = AppRouter.of(context);
          final configuration = router.configuration;
          return MainPageNavigationBar(
            axis: axis,
            configuration: configuration,
            savePaths: widget.preferences.saveTabPaths,
            onDestinationSelected: (route) {
              if (route.isDisabled || (route.onlineOnly && !isOnline)) {
                return;
              }
              final index = configuration.tabs.indexWhere(
                (destination) => destination.pagePath == route.pagePath,
              );
              if (index < 0) {
                router.goToDestination(route.pagePath, initialLocation: true);
                return;
              }
              final currentIndex = widget.shell.currentIndex;
              if (index == currentIndex && isRootScreen(context)) {
                route.onReselect?.call(context);
                return;
              }
              router.goToDestination(
                route.pagePath,
                initialLocation: index == currentIndex,
              );
            },
          );
        },
      ),
    ),
  );
}
