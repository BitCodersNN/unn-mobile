// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

class SerialTaskQueue {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() task) {
    final next = _tail.then((_) => task());
    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
