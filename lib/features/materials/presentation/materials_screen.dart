// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/domain/study_course.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/domain/webinar.dart';
import 'package:unn_mobile/features/materials/presentation/materials_view_model.dart';
import 'package:unn_mobile/features/materials/presentation/widgets/course_card.dart';
import 'package:unn_mobile/features/materials/presentation/widgets/semester_selector.dart';
import 'package:unn_mobile/features/materials/presentation/widgets/webinar_card.dart';
import 'package:unn_mobile/ui/builders/online_status_builder.dart';
import 'package:unn_mobile/ui/functions.dart';
import 'package:unn_mobile/ui/views/main_page/widgets/main_page_app_bar.dart';
import 'package:unn_mobile/ui/widgets/empty_state_widget.dart';
import 'package:unn_mobile/ui/widgets/offline_overlay_displayer.dart';
import 'package:unn_mobile/ui/widgets/section_header.dart';
import 'package:unn_mobile/ui/widgets/segmented_tab_bar.dart';

class MaterialsScreen extends StatefulWidget {
  final MaterialsViewModel? viewModel;
  final Future<void> Function(BuildContext context, File file, String message)?
  onViewFile;

  const MaterialsScreen({this.viewModel, this.onViewFile, super.key});

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  late final MaterialsViewModel _model;

  @override
  void initState() {
    super.initState();
    _model =
        widget.viewModel ??
        context
            .read<MainPageRoutesViewModelsFactory>()
            .getOrCreate<MaterialsViewModel>();
    unawaited(_model.init());
  }

  Future<void> _handleDownloadFile(StudyFile file) async {
    final downloaded = await _model.downloadFile(file);
    if (downloaded != null && mounted) {
      final viewFile = widget.onViewFile ?? viewFileAndShowMessage;
      await viewFile(context, downloaded, 'Файл сохранён');
    }
  }

  @override
  Widget build(BuildContext context) => OfflineOverlayDisplayer(
    child: OnlineStatusBuilder(
      builder: (context, online) => ListenableBuilder(
        listenable: _model,
        builder: (context, _) => DefaultTabController(
          length: 2,
          child: Builder(
            builder: (context) {
              final tabs = DefaultTabController.of(context);
              return Scaffold(
                appBar: buildMainPageAppBar(context, title: 'Материалы'),
                body: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: SemesterSelector(
                              semesters: _model.semesters,
                              currentSemester: _model.currentSemester,
                              currentSemesterIndex: _model.currentSemesterIndex,
                              isBusy: _model.isBusy,
                              enabled: online,
                              onSemesterSelected: (index) =>
                                  unawaited(_model.setSemester(index)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: ListenableBuilder(
                              listenable: tabs,
                              builder: (context, _) => SegmentedTabBar(
                                items: const [
                                  SegmentedTabItem(label: 'Учебные материалы'),
                                  SegmentedTabItem(label: 'Онлайн-занятия'),
                                ],
                                selectedIndex: tabs.index,
                                position: tabs.animation,
                                onSelected: tabs.animateTo,
                              ),
                            ),
                          ),
                          Expanded(
                            child: TabBarView(
                              children: [
                                _MaterialsTabContent(
                                  semester: _model.currentSemester,
                                  courses: _model.courses,
                                  isBusy: _model.isBusy,
                                  hasError: _model.hasMaterialsError,
                                  isDownloading: _model.isDownloading,
                                  onDownloadFile: _handleDownloadFile,
                                  onRefresh: _model.refresh,
                                ),
                                _WebinarsTabContent(
                                  semester: _model.currentSemester,
                                  webinars: _model.webinars,
                                  isBusy: _model.isBusy,
                                  hasError: _model.hasWebinarsError,
                                  onRefresh: _model.refresh,
                                ),
                              ],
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
        ),
      ),
    ),
  );
}

class _MaterialsTabContent extends StatelessWidget {
  final Semester? semester;
  final List<StudyCourse> courses;
  final bool isBusy;
  final bool hasError;
  final bool Function(StudyFile file) isDownloading;
  final Future<void> Function(StudyFile file) onDownloadFile;
  final Future<void> Function() onRefresh;

  const _MaterialsTabContent({
    required this.semester,
    required this.courses,
    required this.isBusy,
    required this.hasError,
    required this.isDownloading,
    required this.onDownloadFile,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) => _MaterialsScrollContainer(
    storageKey: PageStorageKey('${semester?.year}-${semester?.semester}-false'),
    isBusy: isBusy,
    hasError: hasError,
    isEmpty: courses.isEmpty,
    emptyIcon: Icons.folder_open_outlined,
    emptyTitle: 'Пока нет материалов',
    onRefresh: onRefresh,
    contentSlivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        sliver: SliverList.builder(
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            return Padding(
              key: ObjectKey(course),
              padding: const EdgeInsets.only(bottom: 12),
              child: CourseCard(
                course: course,
                even: index.isEven,
                isDownloading: isDownloading,
                onDownloadFile: onDownloadFile,
              ),
            );
          },
        ),
      ),
    ],
  );
}

class _WebinarsTabContent extends StatelessWidget {
  final Semester? semester;
  final Map<DateTime, List<Webinar>> webinars;
  final bool isBusy;
  final bool hasError;
  final Future<void> Function() onRefresh;

  const _WebinarsTabContent({
    required this.semester,
    required this.webinars,
    required this.isBusy,
    required this.hasError,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) => _MaterialsScrollContainer(
    storageKey: PageStorageKey('${semester?.year}-${semester?.semester}-true'),
    isBusy: isBusy,
    hasError: hasError,
    isEmpty: webinars.isEmpty,
    emptyIcon: Icons.videocam_outlined,
    emptyTitle: 'Нет онлайн-занятий',
    onRefresh: onRefresh,
    contentSlivers: [
      for (final entry in webinars.entries) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: entry.key.format(DatePattern.dMMMM),
            count: entry.value.length,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverList.builder(
            itemCount: entry.value.length,
            itemBuilder: (context, index) {
              final webinar = entry.value[index];
              return Padding(
                key: ObjectKey(webinar),
                padding: const EdgeInsets.only(bottom: 12),
                child: WebinarCard(webinar: webinar, even: index.isEven),
              );
            },
          ),
        ),
      ],
    ],
  );
}

class _MaterialsScrollContainer extends StatelessWidget {
  final PageStorageKey<String> storageKey;
  final bool isBusy;
  final bool hasError;
  final bool isEmpty;
  final IconData emptyIcon;
  final String emptyTitle;
  final Future<void> Function() onRefresh;
  final List<Widget> contentSlivers;

  const _MaterialsScrollContainer({
    required this.storageKey,
    required this.isBusy,
    required this.hasError,
    required this.isEmpty,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.onRefresh,
    required this.contentSlivers,
  });

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: CustomScrollView(
      key: storageKey,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (isBusy)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator.adaptive()),
          )
        else if (hasError || isEmpty)
          SliverLayoutBuilder(
            builder: (context, constraints) => SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.remainingPaintExtent,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EmptyStateWidget(
                      icon: hasError ? Icons.cloud_off_outlined : emptyIcon,
                      title: hasError ? 'Не удалось загрузить' : emptyTitle,
                      caption: hasError
                          ? 'Проверьте подключение и попробуйте ещё раз'
                          : 'Попробуйте выбрать другой семестр или обновить страницу',
                    ),
                    if (hasError)
                      TextButton.icon(
                        onPressed: onRefresh,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Повторить'),
                      ),
                  ],
                ),
              ),
            ),
          )
        else
          ...contentSlivers,
      ],
    ),
  );
}
