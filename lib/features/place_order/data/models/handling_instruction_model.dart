class HandlingInstructionModel {
  const HandlingInstructionModel({required this.id, required this.name});

  final int id;
  final String name;

  factory HandlingInstructionModel.fromJson(Map<String, dynamic> json) {
    return HandlingInstructionModel(
      id: (json['id'] is int)
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] as String?) ?? '',
    );
  }
}
