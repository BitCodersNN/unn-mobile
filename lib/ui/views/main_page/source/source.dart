// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:async';

import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/core/viewmodels/main_page/source/source_page_view_model.dart';
import 'package:unn_mobile/shared/ui/layout/content_column.dart';
import 'package:unn_mobile/shared/ui/layout/primary_pane.dart';
import 'package:unn_mobile/ui/builders/online_status_builder.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/views/main_page/source/source_course_view.dart';
import 'package:unn_mobile/ui/views/main_page/source/source_webinar_view.dart';
import 'package:unn_mobile/ui/views/main_page/widgets/main_page_app_bar.dart';
import 'package:unn_mobile/ui/widgets/menu_button.dart';
import 'package:unn_mobile/ui/widgets/offline_overlay_displayer.dart';

class SourcePageView extends StatelessWidget {
  const SourcePageView({super.key});

  Future<void> _selectSemester(
    BuildContext context,
    SourcePageViewModel model,
  ) async {
    final actions = model.semesters
        .asMap()
        .map(
          (index, semester) => MapEntry(
            index,
            AlertDialogAction<int>(
              key: index,
              label: semester.toString(),
              isDefaultAction: index == model.currentSemesterIndex,
            ),
          ),
        )
        .values
        .toList();

    final selectedSem = await showConfirmationDialog<int>(
      context: context,
      builder: PrimaryPane.dialogBuilder(context),
      title: 'Выберите семестр',
      actions: actions,
      cancelLabel: 'Отмена',
      shrinkWrap: true,
      initialSelectedActionKey: model.currentSemesterIndex,
    );

    if (selectedSem == null) {
      return;
    }

    model.setSemester(selectedSem);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context
        .read<MainPageRoutesViewModelsFactory>()
        .getOrCreate<SourcePageViewModel>();
    return OfflineOverlayDisplayer(
      child: OnlineStatusBuilder(
        builder: (context, online) => BaseView<SourcePageViewModel>(
          model: viewModel,
          builder: (context, model, child) => DefaultTabController(
            length: 2,
            child: Scaffold(
              appBar: buildMainPageAppBar(
                context,
                title: 'Материалы',
                contentConstraints: ContentColumn.reading,
                bottom: const TabBar.secondary(
                  labelPadding: EdgeInsets.symmetric(horizontal: 6),
                  tabs: [
                    Tab(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Учебные материалы'),
                      ),
                    ),
                    Tab(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Онлайн-занятия'),
                      ),
                    ),
                  ],
                ),
                actions: [
                  if (model.semesters.isNotEmpty)
                    Builder(
                      builder: (buttonContext) => MenuButton(
                        entries: [
                          AppMenuAction(
                            title: 'Выбрать семестр',
                            onSelected: () => unawaited(
                              _selectSemester(buttonContext, model),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              body: ContentColumn(
                constraints: ContentColumn.reading,
                child: TabBarView(
                  children: [
                    Builder(
                      builder: (context) {
                        if (model.isBusy) {
                          return const Center(
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (model.hasMaterialsError || model.courses.isEmpty) {
                          return RefreshIndicator(
                            onRefresh: () async => await model.refresh(),
                            child: LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth,
                                        minHeight: constraints.maxHeight,
                                      ),
                                      child: Center(
                                        child: Text(
                                          model.materialsError ??
                                              (model.courses.isEmpty
                                                  ? 'Нет доступных материалов'
                                                  : ''),
                                        ),
                                      ),
                                    ),
                                  ),
                            ),
                          );
                        }
                        final list = model.courses.toList();
                        return RefreshIndicator(
                          onRefresh: () async => model.refresh(),
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: list.length,
                            itemBuilder: (context, index) =>
                                SourceCourseView(model: list[index]),
                          ),
                        );
                      },
                    ),
                    // --------------------------
                    // ссылки
                    // --------------------------
                    Builder(
                      builder: (context) {
                        if (model.isBusy) {
                          return const Center(
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (model.hasWebinarsError || model.webinars.isEmpty) {
                          return RefreshIndicator(
                            onRefresh: () async => await model.refresh(),
                            child: LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth,
                                        minHeight: constraints.maxHeight,
                                      ),
                                      child: Center(
                                        child: Text(
                                          model.webinarsError ??
                                              (model.webinars.isEmpty
                                                  ? 'Нет доступных ссылок'
                                                  : ''),
                                        ),
                                      ),
                                    ),
                                  ),
                            ),
                          );
                        }
                        final dates = model.webinars.keys
                            .toList()
                            .reversed
                            .toList();
                        final theme = Theme.of(context);
                        return RefreshIndicator(
                          onRefresh: () async => await model.refresh(),
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: dates.length,
                            itemBuilder: (context, index) {
                              final date = dates[index];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12.0,
                                      horizontal: 28.0,
                                    ),
                                    child: Text(
                                      date.format(DatePattern.dMMMM),
                                      style: theme.textTheme.headlineSmall,
                                    ),
                                  ),
                                  for (final webinar
                                      in model.webinars[date] ?? [])
                                    SourceWebinarView(model: webinar),
                                ],
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          onModelReady: (model) => model.init(),
        ),
      ),
    );
  }
}
