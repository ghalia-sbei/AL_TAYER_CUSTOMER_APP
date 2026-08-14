class CreateSupportTicketRequestModel {
  const CreateSupportTicketRequestModel({
    required this.ticketType,
    required this.content,
  });

  final String ticketType;
  final String content;

  Map<String, dynamic> toJson() => {
        'ticket_type': ticketType,
        'content': content,
      };
}
