// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:unn_mobile/core/misc/user/user_functions.dart';
import 'package:unn_mobile/core/models/profile/employee/employee_data.dart';
import 'package:unn_mobile/core/models/profile/employee/employee_profile.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/ui/views/main_page/profile/widgets/profile_card.dart';
import 'package:unn_mobile/ui/views/main_page/profile/widgets/profile_info_tile.dart';

class EmploymentInfoCard extends StatelessWidget {
  final EmployeeData data;

  const EmploymentInfoCard({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    if (data.profiles.isEmpty) {
      return const SizedBox.shrink();
    }
    return ProfileCard(
      title: 'Работа',
      tiles: [
        for (final profile in data.profiles)
          _EmployeeProfileSection(profile: profile),
      ],
    );
  }
}

class _EmployeeProfileSection extends StatelessWidget {
  final EmployeeProfile profile;

  const _EmployeeProfileSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    final departments = profile.previewEmployeeProfile.departments;
    final manager = profile.manager;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProfileInfoTile(
          icon: Icons.badge_outlined,
          label: profile.jobType.isNotEmpty ? profile.jobType : 'Должность',
          value: profile.previewEmployeeProfile.jobTitle,
        ),
        if (departments.isNotEmpty)
          ProfileInfoTile(
            label: 'Подразделение',
            value: departments.map((department) => department.title).join(', '),
          ),
        if (manager != null)
          ProfileInfoTile(
            leading: _ManagerAvatar(manager: manager),
            label: 'Руководитель',
            value: manager.fullname ?? '',
          ),
      ],
    );
  }
}

class _ManagerAvatar extends StatelessWidget {
  final UserShortInfo manager;

  const _ManagerAvatar({required this.manager});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photoSrc = manager.photoSrc;
    final hasPhoto = photoSrc != null && photoSrc.isNotEmpty;
    return CircleAvatar(
      radius: 20,
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      backgroundImage: hasPhoto ? CachedNetworkImageProvider(photoSrc) : null,
      child: hasPhoto
          ? null
          : Text(
              generateInitials(manager.fullname?.split(' ') ?? []),
              style: theme.textTheme.labelMedium,
            ),
    );
  }
}
