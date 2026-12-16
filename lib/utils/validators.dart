String normalizeEmail(String? value) => (value ?? '').trim().toLowerCase();

String normalizeVietnamesePhone(String? value) {
  final cleaned = (value ?? '').replaceAll(RegExp(r'[\s().-]'), '');
  if (cleaned.isEmpty) return '';
  final digits = cleaned.startsWith('+') ? cleaned.substring(1) : cleaned;
  if (RegExp(r'^84[35789]\d{8}$').hasMatch(digits)) {
    return '0${digits.substring(2)}';
  }
  return cleaned;
}

String normalizeIdentity(String? value) =>
    (value ?? '').replaceAll(RegExp(r'\s+'), '').toUpperCase();

String? validateEmail(String? value, {bool required = true}) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return required ? 'Vui lòng nhập email' : null;
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
    return 'Email không hợp lệ';
  }
  return null;
}

String? validateVietnamesePhone(String? value, {bool required = true}) {
  final text = (value ?? '').replaceAll(RegExp(r'[\s().-]'), '');
  if (text.isEmpty) {
    return required ? 'Vui lòng nhập số điện thoại' : null;
  }
  final normalized = text.startsWith('+') ? text.substring(1) : text;
  if (!RegExp(r'^(?:0|84)[35789]\d{8}$').hasMatch(normalized)) {
    return 'Số điện thoại phải là số di động Việt Nam hợp lệ';
  }
  return null;
}

String? validateIdentity(String? value, {bool required = false}) {
  final text = (value ?? '').replaceAll(RegExp(r'\s'), '');
  if (text.isEmpty) return required ? 'Vui lòng nhập CCCD/Passport' : null;
  if (RegExp(r'^(?:\d{9}|\d{12})$').hasMatch(text)) return null;
  if (RegExp(r'^[A-Za-z][A-Za-z0-9]{6,8}$').hasMatch(text)) return null;
  return 'CCCD phải có 9 hoặc 12 chữ số; Passport cần 7-9 ký tự';
}

class TenantContactSnapshot {
  final String id;
  final String name;
  final String roomName;
  final String email;
  final String phone;
  final String identity;

  const TenantContactSnapshot({
    required this.id,
    required this.name,
    this.roomName = '',
    this.email = '',
    this.phone = '',
    this.identity = '',
  });
}

String formatConflictTenantOwner(String rawName, [String rawRoomName = '']) {
  final name = rawName.trim().isEmpty ? 'người thuê khác' : rawName.trim();
  final room = rawRoomName.trim();
  return room.isEmpty ? name : '$name ($room)';
}

String? findDuplicateTenantEmail(
  String? rawEmail,
  Iterable<TenantContactSnapshot> existing, {
  Set<String> excludeIds = const {},
}) {
  final target = normalizeEmail(rawEmail);
  if (target.isEmpty) return null;
  for (final other in existing) {
    if (excludeIds.contains(other.id)) continue;
    if (normalizeEmail(other.email) == target) {
      return 'Email này đã được dùng cho ${formatConflictTenantOwner(other.name, other.roomName)}';
    }
  }
  return null;
}

String? findDuplicateTenantPhone(
  String? rawPhone,
  Iterable<TenantContactSnapshot> existing, {
  Set<String> excludeIds = const {},
}) {
  final target = normalizeVietnamesePhone(rawPhone);
  if (target.isEmpty) return null;
  for (final other in existing) {
    if (excludeIds.contains(other.id)) continue;
    if (normalizeVietnamesePhone(other.phone) == target) {
      return 'Số điện thoại này đã được dùng cho ${formatConflictTenantOwner(other.name, other.roomName)}';
    }
  }
  return null;
}

String? findDuplicateTenantIdentity(
  String? rawIdentity,
  Iterable<TenantContactSnapshot> existing, {
  Set<String> excludeIds = const {},
}) {
  final target = normalizeIdentity(rawIdentity);
  if (target.isEmpty) return null;
  for (final other in existing) {
    if (excludeIds.contains(other.id)) continue;
    if (normalizeIdentity(other.identity) == target) {
      return 'CCCD/Passport này đã được dùng cho ${formatConflictTenantOwner(other.name, other.roomName)}';
    }
  }
  return null;
}
