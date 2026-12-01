// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:io';

abstract interface class LogoDownloaderService {
  /// Загружает файл логотипа с указанным именем [fileName].
  ///
  /// [fileName] - имя файла логотипа, который нужно загрузить.
  ///
  /// Проверяет кэш указанной ревизии и ранее сохранённый файл без ревизии.
  ///
  /// Возвращает [File], если загрузка прошла успешно, или `null`, если произошла ошибка.
  Future<File?> downloadFile(String fileName, {required String revision});

  /// Подготавливает файлы логотипов [fileNames] для указанной ревизии.
  ///
  /// [fileNames] - список имен файлов логотипов для загрузки.
  ///
  /// Возвращает список [File], если загрузка прошла успешно, или `null`, если произошла ошибка.
  Future<List<File>?> downloadFiles({
    required List<String> fileNames,
    required String revision,
  });
}
