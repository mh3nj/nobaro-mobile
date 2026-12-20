class Letter {
  String id;
  String writtenDate;
  String unlockDate;
  String toName;
  String content;
  bool isRead;
  String letterType; // 'future' | 'unsent'

  Letter({
    this.id = '',
    this.writtenDate = '',
    this.unlockDate = '',
    this.toName = 'Future Me',
    this.content = '',
    this.isRead = false,
    this.letterType = 'future',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'written_date': writtenDate,
        'unlock_date': unlockDate,
        'to_name': toName,
        'content': content,
        'is_read': isRead,
        'letter_type': letterType,
      };

  factory Letter.fromJson(Map<String, dynamic> json) => Letter(
        id: json['id'] as String? ?? '',
        writtenDate: json['written_date'] as String? ?? '',
        unlockDate: json['unlock_date'] as String? ?? '',
        toName: json['to_name'] as String? ?? 'Future Me',
        content: json['content'] as String? ?? '',
        isRead: json['is_read'] as bool? ?? false,
        letterType: json['letter_type'] as String? ?? 'future',
      );
}
