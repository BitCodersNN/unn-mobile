// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/widgets.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_drag_controller.dart';

class TabBarContextMenuResult {
  final List<String> paths;
  final bool customize;
  final String? destinationPath;

  TabBarContextMenuResult({
    required Iterable<String> paths,
    this.customize = false,
    this.destinationPath,
  }) : paths = List.unmodifiable(paths);
}

class TabBarContextMenuSession extends ChangeNotifier {
  final List<String> originalPaths;
  final Rect barRect;
  late final Rect _firstItem;
  final TextDirection textDirection;
  final String selectedPath;
  final TabBarDragController _drag;
  List<String> _basePaths;
  bool _closeRequested = false;
  TabBarContextMenuResult? _result;

  TabBarContextMenuSession({
    required List<String> paths,
    required this.barRect,
    required Axis axis,
    required Rect anchor,
    required String heldPath,
    required this.selectedPath,
    required Offset pointerOrigin,
    required this.textDirection,
  }) : originalPaths = List.unmodifiable(paths),
       _basePaths = List.unmodifiable(paths),
       _drag = TabBarDragController(
         axis: axis,
         itemCount: paths.length,
         editableCount: paths.length - 1,
       ) {
    final index = _drag.physicalIndex(paths.indexOf(heldPath), textDirection);
    _firstItem = anchor.shift(
      vertical
          ? Offset(0, -index * anchor.height)
          : Offset(-index * anchor.width, 0),
    );
    _drag.addListener(notifyListeners);
    begin(heldPath, pointerOrigin);
  }

  List<String> get paths =>
      List.unmodifiable(_drag.visualOrder.map((index) => _basePaths[index]));
  String get heldPath => _basePaths[_drag.heldIndex!];
  bool get isDragging => _drag.isDragging;
  bool get closeRequested => _closeRequested;
  TabBarContextMenuResult? get result => _result;
  bool get vertical => _drag.axis == Axis.vertical;
  double get _itemExtent => vertical ? _firstItem.height : _firstItem.width;

  Rect itemRect(String path) {
    final dragging = isDragging && heldPath == path;
    final position = dragging
        ? _drag.draggedOffset(_itemExtent, textDirection)
        : _drag.physicalIndex(paths.indexOf(path), textDirection) * _itemExtent;
    final lift = dragging ? 8.0 : 0.0;
    return _firstItem.shift(
      vertical ? Offset(lift, position) : Offset(position, -lift),
    );
  }

  void begin(String path, Offset pointerOrigin) {
    if (_closeRequested) {
      return;
    }
    final currentPaths = paths;
    final index = currentPaths.indexOf(path);
    _basePaths = currentPaths;
    _drag.begin(index, pointerOrigin);
  }

  void move(Offset pointer) {
    if (_closeRequested) {
      return;
    }
    _drag.update(
      pointer: pointer,
      itemExtent: _itemExtent,
      direction: textDirection,
    );
  }

  void end() {
    if (_closeRequested || _drag.finish() == null) {
      return;
    }
    _result = TabBarContextMenuResult(paths: paths);
    _closeRequested = true;
    notifyListeners();
  }

  void restoreOrder() {
    final path = heldPath;
    _basePaths = originalPaths;
    _drag.begin(originalPaths.indexOf(path), Offset.zero);
  }

  void cancel() {
    if (_closeRequested) {
      return;
    }
    _closeRequested = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }
}
