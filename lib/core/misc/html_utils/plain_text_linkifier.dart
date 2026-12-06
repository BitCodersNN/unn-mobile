// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:convert';

import 'package:unn_mobile/core/constants/api/protocol_type.dart';
import 'package:unn_mobile/core/constants/regular_expressions.dart';

Uri? normalizeWebUri(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final parsed = Uri.tryParse(trimmed);
  if (parsed == null) {
    return null;
  }
  final uri = parsed.hasScheme
      ? parsed
      : Uri.tryParse('${ProtocolType.https.name}://$trimmed');
  if (uri == null || uri.host.isEmpty) {
    return null;
  }
  return uri;
}

String normalizeWebUrl(String raw) =>
    normalizeWebUri(raw)?.toString() ?? raw.trim();

String plainTextToLinkifiedHtml(String text) {
  const escape = HtmlEscape();
  final result = StringBuffer();
  int offset = 0;
  for (final match in RegularExpressions.plainTextUrlRegExp.allMatches(text)) {
    final label = _trimUrl(match.group(0)!);
    final url = normalizeWebUri(label);
    if (url == null) {
      continue;
    }
    result
      ..write(escape.convert(text.substring(offset, match.start)))
      ..write(
        '<a href="${escape.convert(url.toString())}">${escape.convert(label)}</a>',
      );
    offset = match.start + label.length;
  }
  result.write(escape.convert(text.substring(offset)));
  return result.toString().replaceAll('\n', '<br>');
}

String _trimUrl(String url) {
  String result = url;
  const brackets = {')': '(', ']': '[', '}': '{'};
  while (result.isNotEmpty) {
    final last = result[result.length - 1];
    final opening = brackets[last];
    if ('.,!?;:'.contains(last) ||
        (opening != null &&
            result.split(last).length > result.split(opening).length)) {
      result = result.substring(0, result.length - 1);
    } else {
      break;
    }
  }
  return result;
}
