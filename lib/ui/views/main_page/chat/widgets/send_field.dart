// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/core/misc/file_helpers/file_functions.dart';
import 'package:unn_mobile/core/models/dialog/message/reply_info.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_inside_view_model.dart';
import 'package:unn_mobile/shared/ui/layout/overlay_anchor.dart';
import 'package:unn_mobile/ui/views/main_page/chat/widgets/message.dart';
import 'package:unn_mobile/ui/widgets/sheets/app_bottom_sheet.dart';

class SendField extends StatefulWidget {
  const SendField({required this.model, super.key});

  final ChatInsideViewModel model;

  @override
  State<SendField> createState() => _SendFieldState();
}

class _SendFieldState extends State<SendField> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment(BuildContext buttonContext) async {
    final gallery = await showAppBottomSheet<bool>(
      buttonContext,
      anchorPoint: OverlayAnchor.centerOf(buttonContext),
      heightFactor: null,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Выбрать из галереи'),
            leading: const Icon(Icons.image),
            onTap: () => Navigator.of(context).pop(true),
          ),
          ListTile(
            title: const Text('Выбрать файл'),
            leading: const Icon(Icons.file_present_rounded),
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (!mounted || gallery == null) {
      return;
    }
    final files = await openUploadFilePicker(gallery: gallery);
    if (!mounted || files == null || files.isEmpty) {
      return;
    }
    final text = _textController.text;
    _textController.clear();
    final sent = await widget.model.sendFiles(
      files,
      text: text.isEmpty ? null : text,
    );
    if (!sent && mounted && _textController.text.isEmpty) {
      _textController.text = text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canSend =
        !widget.model.isBusy &&
        widget.model.dialog != null &&
        widget.model.chatId != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(),
        if (widget.model.replyMessage != null)
          Row(
            children: [
              Expanded(
                child: MessageWidget.buildReplyMessage(
                  context,
                  ReplyInfo(
                    replyMessage: widget.model.replyMessage!,
                    messageStatus: widget.model.replyMessage!.messageStatus,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  widget.model.replyMessage = null;
                },
                icon: Icon(Icons.close, color: theme.colorScheme.primary),
              ),
            ],
          ),
        Row(
          children: [
            Builder(
              builder: (buttonContext) => IconButton(
                onPressed: canSend
                    ? () => _pickAttachment(buttonContext)
                    : null,
                icon: const Icon(Icons.attach_file),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0).copyWith(top: 0),
                child: TextField(
                  controller: _textController,
                  minLines: 1,
                  maxLines: 4,
                  autocorrect: true,
                  enableSuggestions: true,
                  enabled: canSend,
                  decoration: const InputDecoration(
                    hintText: 'Текст сообщения',
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: !canSend
                  ? null
                  : () async {
                      final text = _textController.text;
                      if (text.isEmpty) {
                        return;
                      }
                      _textController.text = '';
                      if (!await widget.model.sendMessage(text) && mounted) {
                        _textController.text = text;
                      }
                    },
              color: theme.colorScheme.primary,
              disabledColor: theme.disabledColor,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ],
    );
  }
}
