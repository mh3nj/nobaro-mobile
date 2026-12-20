class MediaRef {
  String id;
  String name;
  String path;
  String dataUrl;
  String mimeType;
  String mediaType;
  String caption;

  MediaRef({
    this.id = '',
    this.name = '',
    this.path = '',
    this.dataUrl = '',
    this.mimeType = '',
    this.mediaType = 'file',
    this.caption = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'path': path,
        'media_type': mediaType,
        'dataUrl': dataUrl,
        'mimeType': mimeType,
        'caption': caption,
      };

  factory MediaRef.fromJson(Map<String, dynamic> json) => MediaRef(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        path: json['path'] as String? ?? '',
        dataUrl: json['dataUrl'] as String? ?? '',
        mimeType: json['mimeType'] as String? ?? '',
        mediaType: json['media_type'] as String? ?? 'file',
        caption: json['caption'] as String? ?? '',
      );
}

class Note {
  String id;
  String date;
  String timeWritten;
  String mood;
  String content;
  String html;
  String tags;
  String noteType;
  String sealedUntil;
  String linkedNoteId;
  int xpEarned;
  int wordCount;
  List<Map<String, dynamic>> formatting;
  List<MediaRef> media;

  Note({
    this.id = '',
    this.date = '',
    this.timeWritten = '',
    this.mood = ':|',
    this.content = '',
    this.html = '',
    this.tags = '',
    this.noteType = 'normal',
    this.sealedUntil = '',
    this.linkedNoteId = '',
    this.xpEarned = 0,
    this.wordCount = 0,
    List<Map<String, dynamic>>? formatting,
    List<MediaRef>? media,
  })  : formatting = formatting ?? [],
        media = media ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'time_written': timeWritten,
        'mood': mood,
        'content': content,
        'html': html,
        'tags': tags,
        'note_type': noteType,
        'sealed_until': sealedUntil,
        'linked_note_id': linkedNoteId,
        'xp_earned': xpEarned,
        'word_count': wordCount,
        'formatting': formatting,
        'media': media.map((m) => m.toJson()).toList(),
      };

  static Note clone(Note other) => Note(
        id: other.id,
        date: other.date,
        timeWritten: other.timeWritten,
        mood: other.mood,
        content: other.content,
        html: other.html,
        tags: other.tags,
        noteType: other.noteType,
        sealedUntil: other.sealedUntil,
        linkedNoteId: other.linkedNoteId,
        xpEarned: other.xpEarned,
        wordCount: other.wordCount,
        formatting: other.formatting.map((e) => Map<String, dynamic>.from(e)).toList(),
        media: other.media
            .map((m) => MediaRef(
                  id: m.id,
                  name: m.name,
                  path: m.path,
                  dataUrl: m.dataUrl,
                  mimeType: m.mimeType,
                  mediaType: m.mediaType,
                  caption: m.caption,
                ))
            .toList(),
      );

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        timeWritten: json['time_written'] as String? ?? '',
        mood: json['mood'] as String? ?? ':|',
        content: json['content'] as String? ?? '',
        html: json['html'] as String? ?? '',
        tags: json['tags'] as String? ?? '',
        noteType: json['note_type'] as String? ?? 'normal',
        sealedUntil: json['sealed_until'] as String? ?? '',
        linkedNoteId: json['linked_note_id'] as String? ?? '',
        xpEarned: (json['xp_earned'] as num?)?.toInt() ?? 0,
        wordCount: (json['word_count'] as num?)?.toInt() ?? 0,
        formatting: (json['formatting'] as List<dynamic>?)
                ?.map((e) => Map<String, dynamic>.from(e as Map))
                .toList() ??
            [],
        media: (json['media'] as List<dynamic>?)
                ?.whereType<Map>()
                .map((e) => MediaRef.fromJson(Map<String, dynamic>.from(e)))
                .toList() ??
            [],
      );
}
