class TermsSectionModel {
  const TermsSectionModel({
    required this.id,
    required this.title,
    required this.content,
  });

  final int id;
  final String title;
  final String content;

  factory TermsSectionModel.fromJson(Map<String, dynamic> json) {
    return TermsSectionModel(
      id: _asInt(json['id']) ?? 0,
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class TermsDocumentModel {
  const TermsDocumentModel({
    this.version,
    this.updatedAt,
    this.acceptedAt,
    this.sections = const [],
    this.total = 0,
  });

  final int? version;
  final String? updatedAt;
  final String? acceptedAt;
  final List<TermsSectionModel> sections;
  final int total;

  bool get isEmpty => sections.isEmpty;

  String get updatedAtLabel {
    final raw = updatedAt?.trim();
    if (raw == null || raw.isEmpty) return '';
    final datePart = raw.split(' ').first;
    final parts = datePart.split('-');
    if (parts.length == 3) {
      final year = parts[0];
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (month != null && day != null) {
        return '$day/$month/$year';
      }
    }
    return raw;
  }

  String get acceptedAtLabel {
    final raw = acceptedAt?.trim();
    if (raw == null || raw.isEmpty) return '';
    final datePart = raw.split(' ').first;
    final parts = datePart.split('-');
    if (parts.length == 3) {
      final year = parts[0];
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (month != null && day != null) {
        return '$day/$month/$year';
      }
    }
    return raw;
  }

  factory TermsDocumentModel.fromJson(Map<String, dynamic> json) {
    final sectionsRaw = json['sections'];
    final sections = <TermsSectionModel>[];
    if (sectionsRaw is List) {
      for (final item in sectionsRaw) {
        if (item is Map<String, dynamic>) {
          sections.add(TermsSectionModel.fromJson(item));
        } else if (item is Map) {
          sections.add(
            TermsSectionModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return TermsDocumentModel(
      version: _asInt(json['version']),
      updatedAt: json['updated_at'] as String?,
      acceptedAt: json['accepted_at'] as String?,
      sections: sections,
      total: _asInt(json['total']) ?? sections.length,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
