// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unn_mobile/core/models/schedule/schedule_search_suggestion_item.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/core/viewmodels/main_page/schedule/schedule_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/schedule/schedule_tab_view_model.dart';
import 'package:unn_mobile/shared/ui/layout/content_column.dart';
import 'package:unn_mobile/shared/ui/layout/page_pane.dart';
import 'package:unn_mobile/ui/builders/online_status_builder.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/views/main_page/schedule/export_schedule_flow.dart';
import 'package:unn_mobile/ui/views/main_page/schedule/schedule_tab_view.dart';
import 'package:unn_mobile/ui/views/main_page/schedule/widgets/schedule_controls.dart';
import 'package:unn_mobile/ui/views/main_page/schedule/widgets/schedule_search_suggestion_item_view.dart';
import 'package:unn_mobile/ui/views/main_page/schedule/widgets/schedule_week_swipe.dart';
import 'package:unn_mobile/ui/views/main_page/widgets/main_page_app_bar.dart';
import 'package:unn_mobile/ui/widgets/menu_button.dart';
import 'package:unn_mobile/ui/widgets/offline_overlay_displayer.dart';
import 'package:unn_mobile/ui/widgets/route_back_scope.dart';
import 'package:unn_mobile/ui/widgets/search/search_controller.dart';
import 'package:unn_mobile/ui/widgets/search/search_overlay.dart';

class ScheduleScreenView extends StatefulWidget {
  const ScheduleScreenView({super.key});

  @override
  State<ScheduleScreenView> createState() => _ScheduleScreenViewState();
}

class _ScheduleScreenViewState extends State<ScheduleScreenView> {
  late ScheduleScreenViewModel _viewModel;
  late AppSearchController<ScheduleSearchSuggestionItem> _search;
  VoidCallback? _unregisterSearchBack;

  ScheduleTabViewModel? _suggestionsTab;

  @override
  void initState() {
    super.initState();
    _viewModel = context
        .read<MainPageRoutesViewModelsFactory>()
        .getOrCreate<ScheduleScreenViewModel>();
    _search = AppSearchController<ScheduleSearchSuggestionItem>(
      loader: (query) async =>
          (await _viewModel.currentTab?.getSuggestions(query)) ??
          const <ScheduleSearchSuggestionItem>[],
      applier: (suggestion) =>
          unawaited(_suggestionsTab?.applySearchSuggestion(suggestion)),
    );
    _search.addListener(_onSearchNotify);
  }

  @override
  void dispose() {
    _unregisterSearchBack?.call();
    _search
      ..removeListener(_onSearchNotify)
      ..dispose();
    super.dispose();
  }

  void _onSearchNotify() {
    if (mounted) {
      if (_search.isOpen) {
        _unregisterSearchBack ??= RootRouteBackScope.registerBranchOverlay(
          context,
          _search.close,
        );
      } else {
        _unregisterSearchBack?.call();
        _unregisterSearchBack = null;
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => BaseView<ScheduleScreenViewModel>(
    builder: (context, model, _) {
      if (_search.isOpen && _suggestionsTab != model.currentTab) {
        _suggestionsTab = model.currentTab;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _search.isOpen) {
            _search.loadSuggestions();
          }
        });
      }

      return OnlineStatusBuilder(
        builder: (context, online) => DefaultTabController(
          length: model.sortedUserTypeList.length,
          initialIndex: 0,
          child: PagePane(
            header: buildMainPageAppBar(
              context,
              leading: _search.isOpen
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Закрыть поиск',
                      onPressed: _search.close,
                    )
                  : null,
              title: 'Расписание',
              contentConstraints: ContentColumn.reading,
              actions: [
                if (online && !_search.isOpen)
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: 'Поиск',
                    onPressed: _search.open,
                  ),
                if (!_search.isOpen)
                  Builder(
                    builder: (buttonContext) => MenuButton(
                      entries: [
                        AppMenuAction(
                          title: 'Экспорт в календарь',
                          onSelected: () => unawaited(
                            runExportFlow(
                              buttonContext,
                              model,
                              onOpenSearch: _search.open,
                            ),
                          ),
                          icon: Icons.calendar_month,
                          enabled: online && model.canExport,
                        ),
                      ],
                    ),
                  ),
              ],
              bottom: ScheduleControls(
                week: model.selectedWeek,
                weekNumber: model.weekNumber,
                types: model.sortedUserTypeList,
                search: _search,
                previousWeek: model.previousWeek,
                nextWeek: model.nextWeek,
                onTypeChanged: (type) => model.selectedUser = type,
              ),
            ),
            child: ContentColumn(
              constraints: ContentColumn.reading,
              child: OfflineOverlayDisplayer(
                child: Stack(
                  children: [
                    ScheduleWeekSwipe(
                      enabled: !_search.isOpen,
                      weekOffset: model.weekOffset,
                      onWeekChanged: model.selectWeek,
                      weekBuilder: (context, weekOffset) => TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: model.sortedUserTypeList
                            .map(
                              (t) => model.modelsByType[t] == null
                                  ? const Center(
                                      child: SizedBox(
                                        width: 96,
                                        height: 96,
                                        child:
                                            CircularProgressIndicator.adaptive(),
                                      ),
                                    )
                                  : ScheduleTabView(
                                      key: ValueKey(t),
                                      viewModel: model.modelsByType[t]!,
                                      weekOffset: weekOffset,
                                      onSearchRequested: _search.open,
                                    ),
                            )
                            .toList(),
                      ),
                    ),
                    if (_search.isOpen) ...[
                      GestureDetector(
                        onTap: _search.close,
                        child: Container(color: Colors.black.withAlpha(80)),
                      ),
                      if (_search.suggestions.isNotEmpty ||
                          _search.isLoading ||
                          _search.query.isNotEmpty)
                        SearchOverlay<ScheduleSearchSuggestionItem>(
                          controller: _search,
                          suggestionBuilder:
                              (context, suggestion, query, onTap) =>
                                  ScheduleSearchSuggestionItemView(
                                    model: suggestion,
                                    searchType: model.selectedUser,
                                    query: query,
                                    onSelected: onTap,
                                  ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        statusChanged: (online) async {
          if (online) {
            await Future.wait(
              model.modelsByType.values
                  .where((tab) => !tab.isBusy)
                  .map((tab) async => await tab.refresh()),
            );
          }
        },
      );
    },
    model: _viewModel,
    onModelReady: (model) => model.init(),
  );
}
