// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

class VoteKeySigned {
  final String raw;
  final String typeId;
  final String entityId;

  const VoteKeySigned._({
    required this.raw,
    required this.typeId,
    required this.entityId,
  });

  static VoteKeySigned? tryParse(String value) {
    if (value.isEmpty) {
      return null;
    }
    final dashIndex = value.indexOf('-');
    if (dashIndex <= 0 || dashIndex >= value.length - 1) {
      return null;
    }
    final typeId = value.substring(0, dashIndex);
    final rest = value.substring(dashIndex + 1);
    final dotIndex = rest.indexOf('.');
    final entityId = dotIndex == -1 ? rest : rest.substring(0, dotIndex);
    if (entityId.isEmpty) {
      return null;
    }
    return VoteKeySigned._(raw: value, typeId: typeId, entityId: entityId);
  }
}
