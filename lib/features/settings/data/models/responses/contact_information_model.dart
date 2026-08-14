class ContactInformationModel {
  const ContactInformationModel({
    required this.id,
    required this.type,
    required this.value,
    required this.orderNumber,
  });

  final int id;
  final String type;
  final String value;
  final int orderNumber;

  bool get isWhatsapp => type.toLowerCase() == 'whatsapp';
  bool get isEmail => type.toLowerCase() == 'email';

  factory ContactInformationModel.fromJson(Map<String, dynamic> json) {
    return ContactInformationModel(
      id: _asInt(json['id']) ?? 0,
      type: (json['type'] as String?) ?? '',
      value: (json['value'] as String?) ?? '',
      orderNumber: _asInt(json['order_number']) ?? 0,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
