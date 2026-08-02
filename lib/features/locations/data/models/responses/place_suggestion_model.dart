class PlaceSuggestionModel {
  const PlaceSuggestionModel({
    required this.placeId,
    required this.description,
  });

  final String placeId;
  final String description;

  factory PlaceSuggestionModel.fromJson(Map<String, dynamic> json) {
    final prediction =
        json['placePrediction'] as Map<String, dynamic>? ?? json;
    final text = prediction['text'];
    final description = text is Map<String, dynamic>
        ? (text['text'] as String? ?? '')
        : (prediction['description'] as String? ??
              prediction['text'] as String? ??
              '');

    return PlaceSuggestionModel(
      placeId: (prediction['placeId'] ?? prediction['place_id'] ?? '')
          as String,
      description: description,
    );
  }
}
