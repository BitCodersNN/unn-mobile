// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unn_mobile/app/navigation/app_router.dart';
import 'package:unn_mobile/app/navigation/chat_navigation.dart';
import 'package:unn_mobile/app/navigation/main_page_route_data.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';
import 'package:unn_mobile/app/shell/navigation_preferences.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_customization_sheet.dart';
import 'package:unn_mobile/core/models/profile/student/student_data.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/feed_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/main_page_route_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/schedule/schedule_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/source/source_page_view_model.dart';
import 'package:unn_mobile/ui/views/main_page/about/about.dart';
import 'package:unn_mobile/ui/views/main_page/certificates_online/certificates_online.dart';
import 'package:unn_mobile/ui/views/main_page/chat/chat.dart';
import 'package:unn_mobile/ui/views/main_page/chat/chat_inside.dart';
import 'package:unn_mobile/ui/views/main_page/donations/donations.dart';
import 'package:unn_mobile/ui/views/main_page/feed/feed.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/comments_page.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/pinned_posts_page.dart';
import 'package:unn_mobile/ui/views/main_page/grades/grades.dart';
import 'package:unn_mobile/ui/views/main_page/profile/profile_page.dart';
import 'package:unn_mobile/ui/views/main_page/schedule/schedule_screen_view.dart';
import 'package:unn_mobile/ui/views/main_page/settings/settings.dart';
import 'package:unn_mobile/ui/views/main_page/source/source.dart';

final MainPageRouteData _postCommentsRoute = MainPageRouteData(
  Icons.comment,
  Icons.comment,
  'Комментарии к записи',
  postCommentsPathPattern,
  builder: (_, state) => CommentsPage(
    postId: int.tryParse(state.pathParameters['postId'] ?? '0') ?? 0,
    scrollToComments: state.uri.fragment == 'comments',
  ),
  isDisabled: false,
  userTypes: [],
);
final MainPageRouteData _pinnedPostsRoute = MainPageRouteData(
  Icons.pin,
  Icons.pin,
  'Закреплённые посты',
  'pinned',
  userTypes: [],
  builder: (_, _) => const PinnedPostsPage(),
  subroutes: [_postCommentsRoute],
);

final MainPageRouteData _feedUserProfileRoute = MainPageRouteData(
  Icons.person,
  Icons.person_outline,
  'Профиль',
  feedUserProfilePathPattern,
  userTypes: [],
  builder: (_, state) => ProfilePage(
    userId: int.tryParse(state.pathParameters['userId'] ?? '0') ?? 0,
    loadFromPost: true,
  ),
);

List<MainPageRouteData> buildMainPageRoutes({
  required WidgetBuilder buildMorePage,
  required NavigationPreferences preferences,
}) => [
  MainPageRouteData(
    Icons.star,
    Icons.star_border,
    'Лента',
    MainPagePaths.feed,
    builder: (_, _) => const FeedScreenView(),
    onReselect: _refresh<FeedScreenViewModel>,
    userTypes: [],
    subroutes: [_postCommentsRoute, _pinnedPostsRoute, _feedUserProfileRoute],
  ),
  MainPageRouteData(
    Icons.calendar_month,
    Icons.calendar_month_outlined,
    'Расписание',
    MainPagePaths.schedule,
    managesPanes: true,
    builder: (_, _) => const ScheduleScreenView(),
    onReselect: _refresh<ScheduleScreenViewModel>,
    userTypes: [],
  ),
  MainPageRouteData(
    Icons.chat,
    Icons.chat_bubble_outline,
    'Сообщения',
    MainPagePaths.chats,
    managesPanes: true,
    shellBuilder: (_, state, detail) => ChatScreenView(
      detail: detail,
      hasSelection: state.chatReference != null,
      selectedChatId: state.chatId,
      selectedDialog: state.initialDialog,
    ),
    builder: (_, _) => const ChatPlaceholder(),
    onReselect: _refresh<ChatScreenViewModel>,
    subroutes: [
      MainPageRouteData(
        Icons.chat,
        Icons.chat,
        'Чат',
        ':chatId',
        managesPanes: true,
        builder: (_, state) => ChatInside(
          key: ValueKey((
            state.chatId,
            state.initialDialog?.dialogId.stringValue,
          )),
          chatId: state.chatId,
          initialDialog: state.initialDialog,
        ),
        userTypes: [],
      ),
    ],
    isDisabled: false,
    userTypes: [],
  ),
  MainPageRouteData(
    Icons.menu_book,
    Icons.menu_book_outlined,
    'Материалы',
    MainPagePaths.source,
    builder: (_, _) => const SourcePageView(),
    onReselect: _refresh<SourcePageViewModel>,
    isDisabled: false,
    userTypes: [],
  ),
  MainPageRouteData(
    Icons.menu,
    Icons.menu,
    'Ещё',
    MainPagePaths.more,
    builder: (context, _) => buildMorePage(context),
    userTypes: [],
  ),
  MainPageRouteData(
    Icons.person,
    Icons.person_outline,
    'Мой профиль',
    MainPagePaths.myProfile,
    userTypes: [],
    builder: (_, _) => const ProfilePage(isMe: true),
  ),
  MainPageRouteData(
    Icons.book,
    Icons.book_outlined,
    'Зачётная книжка',
    MainPagePaths.grades,
    builder: (_, _) => const GradesScreenView(),
    userTypes: [StudentData],
  ),
  MainPageRouteData(
    Icons.description,
    Icons.description_outlined,
    'Справки онлайн',
    MainPagePaths.onlineCertificates,
    builder: (_, _) => const OnlineCertificatesScreenView(),
    userTypes: [StudentData],
  ),
  MainPageRouteData(
    Icons.settings,
    Icons.settings_outlined,
    'Настройки',
    MainPagePaths.settings,
    builder: (_, _) => SettingsScreenView(
      onCustomizeTabBar: (context) async {
        await showTabBarCustomizationSheet(
          context,
          routes: AppRouter.of(context).configuration.destinations,
          initialPaths: preferences.tabPaths.value,
          savePaths: preferences.saveTabPaths,
        );
      },
    ),
    userTypes: [],
  ),
  MainPageRouteData(
    Icons.credit_card,
    Icons.credit_card_outlined,
    'Поддержать',
    MainPagePaths.donations,
    builder: (_, _) => const DonationsScreenView(),
    userTypes: [],
    onlineOnly: true,
  ),
  MainPageRouteData(
    Icons.info,
    Icons.info_outline,
    'О нас',
    MainPagePaths.about,
    builder: (_, _) => const AboutScreenView(),
    userTypes: [],
  ),
];

void _refresh<T extends BaseViewModel>(BuildContext context) {
  final model = context.read<MainPageRoutesViewModelsFactory>().getCached<T>();
  if (model case final MainPageRouteViewModel routeModel) {
    routeModel.refresh();
  }
}
