// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:unn_mobile/core/constants/main_page_paths.dart';
import 'package:unn_mobile/core/misc/haptic_utils.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/features/people/domain/person_search_mode.dart';
import 'package:unn_mobile/features/people/presentation/people_screen_view_model.dart';
import 'package:unn_mobile/features/people/presentation/person_preview_formatter.dart';
import 'package:unn_mobile/features/people/presentation/widgets/people_search_results_view.dart';
import 'package:unn_mobile/shared/ui/search/search_input.dart';
import 'package:unn_mobile/shared/ui/tabs/mode_tab_bar.dart';
import 'package:unn_mobile/ui/router.dart';
import 'package:unn_mobile/ui/views/main_page/widgets/main_page_app_bar.dart';
import 'package:unn_mobile/ui/widgets/offline_overlay_displayer.dart';

class PeopleScreen extends StatefulWidget {
  final PeopleScreenViewModel? viewModel;
  final void Function(BuildContext context, int userId)? onOpenProfile;

  const PeopleScreen({super.key, this.viewModel, this.onOpenProfile});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen>
    with SingleTickerProviderStateMixin {
  late final PeopleScreenViewModel _model;
  late final TextEditingController _search;
  late final TabController _tabs;
  final FocusNode _searchFocus = FocusNode();
  final Map<PersonSearchMode, ScrollController> _scrolls = {
    for (final mode in PersonSearchMode.values) mode: ScrollController(),
  };
  int _queryVersion = 0;

  @override
  void initState() {
    super.initState();
    _model =
        widget.viewModel ??
        context
            .read<MainPageRoutesViewModelsFactory>()
            .getOrCreate<PeopleScreenViewModel>();
    _search = TextEditingController(text: _model.query)
      ..addListener(_queryChanged);
    _tabs = TabController(
      length: PersonSearchMode.values.length,
      initialIndex: PersonSearchMode.values.indexOf(_model.mode),
      vsync: this,
    )..addListener(_tabChanged);
    for (final entry in _scrolls.entries) {
      entry.value.addListener(() => _loadMore(entry.key));
    }
  }

  void _queryChanged() {
    if (_model.query == _search.text.trim()) {
      return;
    }
    _queryVersion++;
    _model.updateQuery(_search.text);
    for (final scroll in _scrolls.values) {
      if (scroll.hasClients) {
        scroll.jumpTo(0);
      }
    }
  }

  void _loadMore(PersonSearchMode mode) {
    final scroll = _scrolls[mode]!;
    if (mode == _model.mode &&
        scroll.hasClients &&
        scroll.position.extentAfter < 300 &&
        !_model.pageFor(mode).hasMoreError) {
      unawaited(_model.loadMore(mode: mode));
    }
  }

  void _tabChanged() {
    final mode = PersonSearchMode.values[_tabs.index];
    if (mode != _model.mode) {
      triggerHaptic(HapticIntensity.selection);
      _model.selectMode(mode);
    }
  }

  void _openProfile(BuildContext context, int userId) {
    FocusScope.of(context).unfocus();
    if (widget.onOpenProfile case final openProfile?) {
      openProfile(context, userId);
      return;
    }
    final location = AppRouter.of(context).locationFor(MainPagePaths.people);
    unawaited(context.push<void>('$location/profile/$userId'));
  }

  @override
  void dispose() {
    _search.removeListener(_queryChanged);
    _search.dispose();
    _searchFocus.dispose();
    _tabs.dispose();
    for (final scroll in _scrolls.values) {
      scroll.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OfflineOverlayDisplayer(
    child: ListenableBuilder(
      listenable: _model,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        return Scaffold(
          backgroundColor: colors.surfaceContainerLow,
          appBar: buildMainPageAppBar(
            context,
            title: 'Поиск людей',
            backgroundColor: colors.surfaceContainerLow,
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: SearchInput(
                        controller: _search,
                        focusNode: _searchFocus,
                        autofocus: false,
                        hintText: 'Имя, фамилия или группа',
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                          _model.submit();
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ModeTabBar(
                        controller: _tabs,
                        isScrollable: false,
                        indicatorSize: TabBarIndicatorSize.tab,
                        labels: PersonSearchMode.values
                            .map((mode) => mode.label)
                            .toList(),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _searchFocus.unfocus,
                        child: TabBarView(
                          controller: _tabs,
                          children: [
                            for (final mode in PersonSearchMode.values)
                              PeopleSearchResultsView(
                                key: ValueKey(mode),
                                mode: mode,
                                page: _model.pageFor(mode),
                                hasQuery: _model.query.isNotEmpty,
                                queryVersion: _queryVersion,
                                scrollController: _scrolls[mode]!,
                                onRetry: () => _model.submit(mode: mode),
                                onLoadMore: () =>
                                    unawaited(_model.loadMore(mode: mode)),
                                onPersonTap: (userId) =>
                                    _openProfile(context, userId),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
