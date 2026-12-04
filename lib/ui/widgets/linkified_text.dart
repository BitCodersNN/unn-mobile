// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:unn_mobile/core/misc/html_utils/html_widget_callbacks.dart';
import 'package:unn_mobile/core/misc/html_utils/plain_text_linkifier.dart';
import 'package:unn_mobile/ui/widgets/context_menu/link_context_menu.dart';

class LinkifiedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final bool selectable;

  const LinkifiedText({
    required this.text,
    this.style,
    this.selectable = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final linkStyle = (style ?? Theme.of(context).textTheme.bodyMedium)
        ?.copyWith(
          color: color,
          decoration: TextDecoration.underline,
          decorationColor: color,
        );
    final content = HtmlWidget(
      plainTextToLinkifiedHtml(text),
      textStyle: style,
      customWidgetBuilder: (element) {
        final url = element.attributes['href'];
        if (element.localName != 'a' || url == null) {
          return null;
        }
        return InlineCustomWidget(
          child: LinkContextMenu(
            url: url,
            label: element.text,
            onOpen: () => htmlWidgetOnTapUrl(url),
            child: Text(element.text, style: linkStyle),
          ),
        );
      },
    );
    return selectable ? SelectionArea(child: content) : content;
  }
}
