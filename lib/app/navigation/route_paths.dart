// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

const loadingPageRoute = '/';
const mainPageRoute = '/main';
const authPageRoute = '/auth';

const settingsPath = MainPagePaths.settings;
const aboutPath = MainPagePaths.about;
const supportPath = 'support';
const postCommentsPathPattern = 'comments/:postId';
const feedUserProfilePathPattern = 'profile/:userId';

String mainPageTabLocation(String pagePath) => '$mainPageRoute/$pagePath';

String postCommentsPath(int postId) =>
    postCommentsPathPattern.replaceFirst(':postId', postId.toString());

String feedUserProfilePath(int userId) =>
    feedUserProfilePathPattern.replaceFirst(':userId', userId.toString());

String mainPageDestinationLocation(
  String pagePath, {
  required List<String> tabPaths,
}) {
  final destination = pagePath.split('/').first;
  return tabPaths.contains(destination)
      ? mainPageTabLocation(pagePath)
      : '$mainPageRoute/${MainPagePaths.more}/$pagePath';
}

String? mainPageDestinationPath(Uri uri) {
  final segments = uri.pathSegments;
  if (segments.length < 2 || '/${segments.first}' != mainPageRoute) {
    return null;
  }
  return segments[1] == MainPagePaths.more && segments.length > 2
      ? segments[2]
      : segments[1];
}

abstract final class MainPagePaths {
  static const feed = 'feed';
  static const schedule = 'schedule';
  static const chats = 'chats';
  static const source = 'source';
  static const more = 'more';
  static const myProfile = 'myProfile';
  static const grades = 'grades';
  static const onlineCertificates = 'online_certificates';
  static const settings = 'settings';
  static const donations = 'donations';
  static const about = 'about';
}
