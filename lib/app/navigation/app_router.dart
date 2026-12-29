// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/app/navigation/main_page_restoration.dart';
import 'package:unn_mobile/app/navigation/main_page_route_configuration.dart';
import 'package:unn_mobile/app/navigation/main_page_route_data.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';
import 'package:unn_mobile/shared/ui/layout/page_pane.dart';
import 'package:unn_mobile/shared/ui/layout/primary_pane.dart';
import 'package:unn_mobile/shared/ui/layout/window_safe_area.dart';
import 'package:unn_mobile/ui/views/main_page/about/about.dart';
import 'package:unn_mobile/ui/views/main_page/donations/donations.dart';
import 'package:unn_mobile/ui/views/main_page/settings/settings.dart';
import 'package:unn_mobile/ui/views/main_page/widgets/main_page_app_bar.dart';
import 'package:unn_mobile/ui/widgets/route_back_scope.dart';
import 'package:unn_mobile/ui/widgets/theme_aware_indexed_stack.dart';

class AppRouter extends ChangeNotifier {
  final ValueListenable<List<String>> _tabPaths;
  final ValueListenable<Type>? userType;
  final List<MainPageRouteData> _routes;
  final ValueListenable<bool> _showTabBarDate;
  final StatefulShellRouteBuilder _buildShell;
  final WidgetBuilder _buildLoadingPage;
  final WidgetBuilder _buildAuthPage;
  final MainPageRestoration? _restoration;
  final _rootRouteTransitions = RootRouteTransitions();
  final GlobalKey<StatefulNavigationShellState> _shellKey =
      GlobalKey<StatefulNavigationShellState>();
  final Map<String, ({MainPageRouteData route, StatefulShellBranch branch})>
  _branches = {};
  final Map<String, ({Uri uri, Object? extra})> _locations = {};
  Future<String?>? _initialDestination;
  String? _requestedDestination;
  late MainPageRouteConfiguration _configuration;
  late final ValueNotifier<RoutingConfig> _routingConfig;
  late final GoRouter _router;

  AppRouter({
    required this._tabPaths,
    required this._showTabBarDate,
    required List<MainPageRouteData> routes,
    required this._buildShell,
    required this._buildLoadingPage,
    required this._buildAuthPage,
    this._initialDestination,
    this._restoration,
    this.userType,
    String initialLocation = loadingPageRoute,
  }) : _routes = List.unmodifiable(routes) {
    _configuration = _buildConfiguration();
    _routingConfig = ValueNotifier(_buildRoutingConfig());
    _router = GoRouter.routingConfig(
      routingConfig: _routingConfig,
      observers: [_rootRouteTransitions],
      initialLocation: initialLocation,
    );
    _router.routerDelegate.addListener(_rememberLocation);
    _tabPaths.addListener(_updateRoutes);
    userType?.addListener(_updateRoutes);
  }

  static AppRouter of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppRouterScope>()!.notifier!;

  GoRouter get router => _router;
  MainPageRouteConfiguration get configuration => _configuration;

  String locationFor(String path) => _configuration.locationFor(path);

  void requestDestination(String path) {
    if (!_routes.any((route) => route.pagePath == path && !route.isDisabled)) {
      return;
    }
    if (path == MainPagePaths.schedule) {
      _restoration?.resetWeek();
    }
    if (_router.routerDelegate.currentConfiguration.uri.toString() ==
        locationFor(path)) {
      _requestedDestination = null;
      return;
    }
    _requestedDestination = path;
    final uri = _router.routeInformationProvider.value.uri;
    if (uri.path == mainPageRoute || mainPageDestinationPath(uri) != null) {
      _router.refresh();
    }
  }

  void goToDestination(String path, {bool initialLocation = false}) {
    if (!_configuration.containsDestination(path)) {
      return;
    }
    final saved = initialLocation ? null : _locations[path];
    if (saved != null) {
      final destination = mainPageDestinationPath(saved.uri);
      if (destination != null &&
          _configuration.containsDestination(destination) &&
          (path != MainPagePaths.more ||
              destination == MainPagePaths.more ||
              !_configuration.paths.contains(destination))) {
        _router.go(
          _configuration.relocate(saved.uri).toString(),
          extra: saved.extra,
        );
        return;
      }
    }
    _router.go(locationFor(path));
  }

  void _rememberLocation() {
    final matches = _router.routerDelegate.currentConfiguration;
    if (matches.isEmpty || matches.isError) {
      return;
    }
    final requested = _requestedDestination;
    if (requested != null && matches.uri.toString() == locationFor(requested)) {
      _requestedDestination = null;
    }
    _restoration?.rememberLocation(matches.uri);
    final destination = mainPageDestinationPath(matches.uri);
    if (destination == null) {
      _locations.clear();
      return;
    }
    final location = (uri: matches.uri, extra: matches.extra);
    _locations[destination] = location;
    if (!_configuration.paths.contains(destination) ||
        destination == MainPagePaths.more) {
      _locations[MainPagePaths.more] = location;
    }
  }

  MainPageRouteConfiguration _buildConfiguration() =>
      MainPageRouteConfiguration(
        routes: _routes,
        paths: _tabPaths.value,
        userType: userType?.value,
      );

  void _updateRoutes() {
    final next = _buildConfiguration();
    if (listEquals(_configuration.paths, next.paths) &&
        listEquals(_configuration.destinations, next.destinations)) {
      return;
    }
    final matches = _router.routerDelegate.currentConfiguration;
    final information = _router.routeInformationProvider.value;
    final uri = information.uri;
    final state = information.state;
    final extra = state is RouteInformationState ? state.extra : matches.extra;
    _configuration = next;
    _locations.removeWhere((path, _) => !next.containsDestination(path));
    _routingConfig.value = _buildRoutingConfig();
    final relocated = next.relocate(uri);
    if (relocated != uri || uri != matches.uri) {
      _router.go(relocated.toString(), extra: extra);
    }
    notifyListeners();
  }

  StatefulShellBranch _branchFor(MainPageRouteData route) {
    final existing = _branches[route.pagePath];
    if (existing != null &&
        existing.route.builder == route.builder &&
        existing.route.shellBuilder == route.shellBuilder &&
        listEquals(existing.route.subroutes, route.subroutes)) {
      return existing.branch;
    }
    final branch = StatefulShellBranch(routes: [_routeFor(route, isTab: true)]);
    _branches[route.pagePath] = (route: route, branch: branch);
    return branch;
  }

  RouteBase _routeFor(MainPageRouteData route, {bool isTab = false}) {
    final shell = route.shellBuilder;
    final page = GoRoute(
      path: isTab ? _configuration.locationFor(route.pagePath) : route.pagePath,
      name: isTab ? route.pageTitle : null,
      pageBuilder: (context, state) {
        final child = route.builder(context, state);
        if (shell != null) {
          return NoTransitionPage(key: state.pageKey, child: child);
        }
        return _branchPage(route, state, child, isTab: isTab);
      },
      routes: [for (final subroute in route.subroutes) _routeFor(subroute)],
    );
    if (shell == null) {
      return page;
    }
    return ShellRoute(
      pageBuilder: (context, state, child) =>
          _branchPage(route, state, shell(context, state, child), isTab: isTab),
      routes: [page],
    );
  }

  Page<void> _branchPage(
    MainPageRouteData route,
    GoRouterState state,
    Widget child, {
    required bool isTab,
  }) {
    if (isTab && route.pagePath != MainPagePaths.more) {
      child = MainPageTabScope(
        title: route.pageTitle,
        showDate: _showTabBarDate,
        child: child,
      );
    }
    final content = ShellBranchBackScope(
      child: route.managesPanes ? child : PagePane(child: child),
    );
    return isTab
        ? NoTransitionPage(key: ValueKey(route.pagePath), child: content)
        : MaterialPage(key: state.pageKey, child: content);
  }

  FutureOr<String?> _redirect(BuildContext context, GoRouterState state) {
    if (state.uri.path != mainPageRoute &&
        mainPageDestinationPath(state.uri) == null) {
      return null;
    }
    final initial = _initialDestination;
    if (initial != null) {
      return _redirectAfterInitialDestination(state, initial);
    }
    return _redirectToMainPage(state);
  }

  Future<String?> _redirectAfterInitialDestination(
    GoRouterState state,
    Future<String?> initial,
  ) async {
    final destination = await initial;
    if (_initialDestination == initial) {
      _initialDestination = null;
      _requestedDestination ??= destination ?? _restoration?.destination;
    }
    return _redirectToMainPage(state);
  }

  String? _redirectToMainPage(GoRouterState state) {
    final requested = _requestedDestination;
    if (requested != null && _configuration.containsDestination(requested)) {
      final target = locationFor(requested);
      return state.uri.toString() == target ? null : target;
    }
    _requestedDestination = null;
    if (state.uri.path == mainPageRoute) {
      return locationFor(_configuration.paths.first);
    }
    final destination = mainPageDestinationPath(state.uri);
    if (destination == null) {
      return null;
    }
    if (!_configuration.containsDestination(destination)) {
      return locationFor(_configuration.paths.first);
    }
    final canonical = _configuration.relocate(state.uri);
    return canonical == state.uri ? null : canonical.toString();
  }

  Widget _guardRootRoute(Widget child) =>
      RootRouteBackScope(transitions: _rootRouteTransitions, child: child);

  Widget _standalonePage(Widget child) =>
      _guardRootRoute(WindowSafeArea(child: PagePane(child: child)));

  RoutingConfig _buildRoutingConfig() => RoutingConfig(
    routes: [
      GoRoute(
        path: loadingPageRoute,
        pageBuilder: (context, state) => NoTransitionPage(
          child: PrimaryPane(child: _buildLoadingPage(context)),
        ),
      ),
      GoRoute(
        path: authPageRoute,
        name: 'auth',
        builder: (context, state) =>
            _guardRootRoute(PrimaryPane(child: _buildAuthPage(context))),
        routes: [
          GoRoute(
            path: settingsPath,
            name: 'settings',
            builder: (_, _) =>
                _standalonePage(const SettingsScreenView(hasAccount: false)),
          ),
          GoRoute(
            path: aboutPath,
            name: 'about',
            builder: (_, _) => _standalonePage(const AboutScreenView()),
          ),
          GoRoute(
            path: supportPath,
            name: 'support',
            builder: (_, _) => _standalonePage(const DonationsScreenView()),
          ),
        ],
      ),
      StatefulShellRoute(
        navigatorContainerBuilder: (context, shell, children) =>
            ThemeAwareIndexedStack(
              index: shell.currentIndex,
              children: children,
            ),
        key: _shellKey,
        pageBuilder: (context, state, shell) => NoTransitionPage(
          key: const ValueKey('main-shell'),
          child: _guardRootRoute(
            AppRouterScope(
              router: this,
              child: Builder(
                builder: (context) => _buildShell(context, state, shell),
              ),
            ),
          ),
        ),
        branches: [for (final route in _configuration.tabs) _branchFor(route)],
      ),
    ],
    redirect: _redirect,
  );

  @override
  void dispose() {
    _tabPaths.removeListener(_updateRoutes);
    userType?.removeListener(_updateRoutes);
    _router.routerDelegate.removeListener(_rememberLocation);
    _router.dispose();
    _rootRouteTransitions.dispose();
    _routingConfig.dispose();
    super.dispose();
  }
}

class AppRouterScope extends InheritedNotifier<AppRouter> {
  const AppRouterScope({
    required AppRouter router,
    required super.child,
    super.key,
  }) : super(notifier: router);
}
