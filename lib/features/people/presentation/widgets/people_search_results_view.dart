// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/features/people/domain/person_search_mode.dart';
import 'package:unn_mobile/features/people/presentation/people_screen_view_model.dart';
import 'package:unn_mobile/features/people/presentation/person_preview_formatter.dart';
import 'package:unn_mobile/features/people/presentation/widgets/person_search_tile.dart';
import 'package:unn_mobile/ui/widgets/empty_state_widget.dart';

class PeopleSearchResultsView extends StatelessWidget {
  final PersonSearchMode mode;
  final PeopleSearchPage page;
  final bool hasQuery;
  final int queryVersion;
  final ScrollController scrollController;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final ValueChanged<int> onPersonTap;

  const PeopleSearchResultsView({
    required this.mode,
    required this.page,
    required this.hasQuery,
    required this.queryVersion,
    required this.scrollController,
    required this.onRetry,
    required this.onLoadMore,
    required this.onPersonTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasQuery) {
      return EmptyStateWidget(
        icon: Icons.person_search_outlined,
        title: mode.emptyTitle,
        caption: 'Введите имя, фамилию или группу, чтобы найти человека и открыть его профиль',
      );
    }
    if (page.isSearching || !page.hasLoaded) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (page.hasError) {
      return Column(
        children: [
          const Expanded(
            child: EmptyStateWidget(
              icon: Icons.cloud_off_outlined,
              title: 'Не удалось выполнить поиск',
              caption: 'Проверьте подключение к интернету и попробуйте ещё раз',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Повторить'),
            ),
          ),
        ],
      );
    }
    if (page.people.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'Никого не найдено',
        caption: 'Попробуйте изменить запрос или выбрать другой режим поиска',
      );
    }
    return CustomScrollView(
      key: PageStorageKey('people-${mode.name}-$queryVersion'),
      controller: scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              'Найдено: ${page.total}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: page.people.length,
            itemBuilder: (context, index) {
              final person = page.people[index];
              return Padding(
                key: ValueKey(person.userId),
                padding: const EdgeInsets.only(bottom: 8),
                child: PersonSearchTile(
                  person: person,
                  onTap: () => onPersonTap(person.userId),
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: page.isLoadingMore
                ? const Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator.adaptive(),
                    ),
                  )
                : page.hasMore
                ? Center(
                    child: TextButton(
                      onPressed: onLoadMore,
                      child: Text(
                        page.hasMoreError
                            ? 'Не удалось загрузить. Повторить'
                            : 'Загрузить ещё',
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
