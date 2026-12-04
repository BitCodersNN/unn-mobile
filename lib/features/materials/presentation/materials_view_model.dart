// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';
import 'dart:io';

import 'package:unn_mobile/core/viewmodels/base_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/main_page_route_view_model.dart';
import 'package:unn_mobile/features/materials/domain/materials_repository.dart';
import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/domain/study_course.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/domain/webinar.dart';

class MaterialsViewModel extends BaseViewModel
    implements MainPageRouteViewModel {
  final MaterialsRepository _repository;
  final DateTime Function() _now;

  final Map<Semester, List<StudyCourse>> _materialsMap = {};
  final Map<Semester, Map<DateTime, List<Webinar>>> _webinarsMap = {};
  final Set<String> _downloadingFiles = {};

  List<Semester> _semesters = const [];
  int? _currentSemesterIndex;
  bool _hasMaterialsError = false;
  bool _hasWebinarsError = false;

  MaterialsViewModel(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  List<Semester> get semesters => _semesters;

  int? get currentSemesterIndex => _currentSemesterIndex;

  Semester? get currentSemester =>
      _currentSemesterIndex == null ? null : _semesters[_currentSemesterIndex!];

  List<StudyCourse> get courses => _materialsMap[currentSemester] ?? const [];

  Map<DateTime, List<Webinar>> get webinars =>
      _webinarsMap[currentSemester] ?? const {};

  bool get hasMaterialsError => _hasMaterialsError;

  bool get hasWebinarsError => _hasWebinarsError;

  bool isDownloading(StudyFile file) =>
      _downloadingFiles.contains(file.downloadUrl);

  Future<void> init() async {
    if (_semesters.isEmpty) {
      await busyCallAsync(_init);
    }
  }

  Future<void> _init() async {
    _hasMaterialsError = false;
    _hasWebinarsError = false;

    final semesters = await _repository.getSemesters();
    if (disposed) {
      return;
    }

    if (semesters == null) {
      _semesters = const [];
    } else {
      final sorted = semesters.toList()..sort();
      _semesters = List.unmodifiable(sorted);
    }

    final now = _now();
    final index = _semesters.indexWhere((s) => s.contains(now));
    _currentSemesterIndex = index == -1
        ? (_semesters.isEmpty ? null : _semesters.length - 1)
        : index;

    await _loadCurrentSemester();
  }

  @override
  Future<void> refresh() async {
    await busyCallAsync(() async {
      if (_currentSemesterIndex == null) {
        await _init();
      } else {
        await _loadCurrentSemester();
      }
    });
  }

  Future<void> _loadCurrentSemester() async {
    final semester = currentSemester;
    if (semester == null) {
      _hasMaterialsError = true;
      _hasWebinarsError = true;
      return;
    }

    _hasMaterialsError = false;
    _hasWebinarsError = false;

    final courses = await _repository.getCourses(semester: semester);
    if (disposed) {
      return;
    }
    if (courses == null) {
      _hasMaterialsError = true;
    } else {
      _materialsMap[semester] = List.unmodifiable(courses);
    }

    final webinars = await _repository.getWebinars(semester: semester);
    if (disposed) {
      return;
    }
    if (webinars == null) {
      _hasWebinarsError = true;
      return;
    }

    _webinarsMap[semester] = _groupWebinarsByDateDescending(webinars);
  }

  Map<DateTime, List<Webinar>> _groupWebinarsByDateDescending(
    List<Webinar> webinars,
  ) {
    final grouped = <DateTime, List<Webinar>>{};
    for (final webinar in webinars) {
      final date = DateTime(
        webinar.startTime.year,
        webinar.startTime.month,
        webinar.startTime.day,
      );
      (grouped[date] ??= []).add(webinar);
    }
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return Map.unmodifiable({
      for (final date in sortedDates)
        date: List<Webinar>.unmodifiable(grouped[date]!),
    });
  }

  Future<void> setSemester(int index) async {
    if (isBusy ||
        index == _currentSemesterIndex ||
        index < 0 ||
        index >= _semesters.length) {
      return;
    }
    _currentSemesterIndex = index;
    _hasMaterialsError = false;
    _hasWebinarsError = false;
    notifyListeners();
    if (!_materialsMap.containsKey(currentSemester) ||
        !_webinarsMap.containsKey(currentSemester)) {
      await refresh();
    }
  }

  Future<File?> downloadFile(StudyFile file, {bool force = false}) async {
    final key = file.downloadUrl;
    if (disposed || _downloadingFiles.contains(key)) {
      return null;
    }
    _downloadingFiles.add(key);
    notifyListeners();
    try {
      return await _repository.downloadFile(file: file, force: force);
    } finally {
      _downloadingFiles.remove(key);
      if (!disposed) {
        notifyListeners();
      }
    }
  }
}
