class RateDriverRequestModel {
  const RateDriverRequestModel({
    required this.rating,
    required this.tagIds,
    this.comment,
  });

  final int rating;
  final List<int> tagIds;
  final String? comment;

  Map<String, dynamic> toJson() {
    final trimmed = comment?.trim();
    return {
      'rating': rating,
      'tag_ids': tagIds,
      if (trimmed != null && trimmed.isNotEmpty) 'comment': trimmed,
    };
  }
}
