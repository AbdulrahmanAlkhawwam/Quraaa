import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/http_helper.dart';
import '../../domain/entities/library_book_entity.dart';
import '../models/library_book_model.dart';

/// Data for the library screen's Profile, Branches, Books and Audio tabs.
///
/// Endpoints: `/libraries/{id}`, `/libraries/{id}/authors`,
/// `/libraries/{id}/branches`, `/libraries/{id}/books?Format=` and
/// `/libraries/{id}/audiobooks`.
class LibraryTabsRemoteDataSource {
  LibraryTabsRemoteDataSource(this._http);

  final HttpHelper _http;

  Future<LibraryProfile> getProfile(String libraryId) async {
    final Map<String, dynamic> json = await _getMap(
      ApiEndpoints.libraryById(libraryId),
    );
    return LibraryProfile.fromJson(json);
  }

  Future<List<LibraryAuthor>> getAuthors(String libraryId) async {
    final Map<String, dynamic> json = await _getMap(
      ApiEndpoints.libraryAuthors(libraryId),
      query: <String, dynamic>{'PageNumber': 1, 'PageSize': 100},
    );
    return _items(json).map(LibraryAuthor.fromJson).toList(growable: false);
  }

  Future<List<LibraryBranch>> getBranches(String libraryId) async {
    final Map<String, dynamic> json = await _getMap(
      ApiEndpoints.libraryBranches(libraryId),
    );
    return _items(json).map(LibraryBranch.fromJson).toList(growable: false);
  }

  /// [format]: null for all, 1 digital, 2 printed.
  Future<({List<LibraryBookEntity> items, bool hasMore})> getBooks(
    String libraryId, {
    required int page,
    int? format,
  }) async {
    final Map<String, dynamic> json = await _getMap(
      ApiEndpoints.libraryBooks(libraryId),
      query: <String, dynamic>{
        'PageNumber': page,
        'PageSize': 20,
        if (format != null) 'Format': format,
      },
    );
    return (
      items: _items(json)
          .map(
            (Map<String, dynamic> item) =>
                LibraryBookModel.fromJson(item).toEntity(),
          )
          .toList(growable: false),
      hasMore: json['hasNextPage'] == true,
    );
  }

  Future<List<Audiobook>> getAudiobooks(String libraryId) async {
    final Map<String, dynamic> json = await _getMap(
      ApiEndpoints.libraryAudiobooks(libraryId),
      query: <String, dynamic>{'PageNumber': 1, 'PageSize': 50},
    );
    return _items(json).map(Audiobook.fromJson).toList(growable: false);
  }

  Future<ChapterTranscript> getTranscript(
    String audiobookId,
    int chapterIndex,
  ) async {
    final Map<String, dynamic> json = await _getMap(
      ApiEndpoints.audiobookTranscript(audiobookId, chapterIndex),
    );
    final dynamic words = json['words'];
    return ChapterTranscript(
      (words is List ? words : const <dynamic>[])
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (Map<dynamic, dynamic> w) =>
                TimedWord(_s(w['w']), _d(w['s']), _d(w['e'])),
          )
          .where((TimedWord w) => w.text.isNotEmpty)
          .toList(growable: false),
    );
  }

  Future<Map<String, dynamic>> _getMap(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final Response<dynamic> response = await _http.get(
      path,
      queryParameters: query,
    );
    final dynamic data = response.data;
    if (data is Map<String, dynamic>) return data;
    throw const FormatException('Unexpected response from the server.');
  }

  static List<Map<String, dynamic>> _items(Map<String, dynamic> json) {
    final dynamic items = json['items'];
    if (items is! List) return const <Map<String, dynamic>>[];
    return items
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  }
}

String _s(Object? v) => v?.toString() ?? '';
int _i(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

class OpeningHours {
  const OpeningHours({
    required this.days,
    required this.daysAr,
    required this.hours,
  });

  factory OpeningHours.fromJson(Map<String, dynamic> json) => OpeningHours(
    days: _s(json['days']),
    daysAr: _s(json['daysAr']),
    hours: _s(json['hours']),
  );

  final String days;
  final String daysAr;
  final String hours;
}

class LibraryCategoryCount {
  const LibraryCategoryCount({
    required this.nameAr,
    required this.nameEn,
    required this.booksCount,
  });

  final String nameAr;
  final String nameEn;
  final int booksCount;
}

class LibraryProfile {
  const LibraryProfile({
    required this.name,
    required this.location,
    required this.email,
    required this.phone,
    required this.whatsapp,
    required this.foundedYear,
    required this.description,
    required this.openingHours,
    required this.books,
    required this.digitalBooks,
    required this.printedBooks,
    required this.audiobooks,
    required this.authors,
    required this.branches,
    required this.categories,
  });

  factory LibraryProfile.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> stats = json['stats'] is Map
        ? Map<String, dynamic>.from(json['stats'] as Map)
        : const <String, dynamic>{};
    List<Map<String, dynamic>> list(Object? v) => v is List
        ? v
              .whereType<Map<dynamic, dynamic>>()
              .map((Map<dynamic, dynamic> e) => Map<String, dynamic>.from(e))
              .toList()
        : const <Map<String, dynamic>>[];
    return LibraryProfile(
      name: _s(json['libraryName']),
      location: _s(json['location']),
      email: _s(json['email']),
      phone: _s(json['phone']),
      whatsapp: _s(json['whatsapp']),
      foundedYear: json['foundedYear'] == null ? null : _i(json['foundedYear']),
      description: _s(json['description']),
      openingHours: list(
        json['openingHours'],
      ).map(OpeningHours.fromJson).toList(growable: false),
      books: _i(stats['books']),
      digitalBooks: _i(stats['digitalBooks']),
      printedBooks: _i(stats['printedBooks']),
      audiobooks: _i(stats['audiobooks']),
      authors: _i(stats['authors']),
      branches: _i(stats['branches']),
      categories: list(json['categories'])
          .map(
            (Map<String, dynamic> c) => LibraryCategoryCount(
              nameAr: _s(c['nameAr']),
              nameEn: _s(c['nameEn']),
              booksCount: _i(c['booksCount']),
            ),
          )
          .toList(growable: false),
    );
  }

  final String name;
  final String location;
  final String email;
  final String phone;
  final String whatsapp;
  final int? foundedYear;
  final String description;
  final List<OpeningHours> openingHours;
  final int books;
  final int digitalBooks;
  final int printedBooks;
  final int audiobooks;
  final int authors;
  final int branches;
  final List<LibraryCategoryCount> categories;
}

class LibraryAuthor {
  const LibraryAuthor({
    required this.id,
    required this.name,
    required this.bio,
    required this.photoUrl,
    required this.booksCount,
  });

  factory LibraryAuthor.fromJson(Map<String, dynamic> json) => LibraryAuthor(
    id: _s(json['id']),
    name: _s(json['name']),
    bio: _s(json['bio']),
    photoUrl: _s(json['photoUrl']),
    booksCount: _i(json['booksCount']),
  );

  final String id;
  final String name;
  final String bio;
  final String photoUrl;
  final int booksCount;
}

class LibraryBranch {
  const LibraryBranch({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.city,
    required this.address,
    required this.phone,
    required this.openingHours,
    required this.latitude,
    required this.longitude,
    required this.isMain,
  });

  factory LibraryBranch.fromJson(Map<String, dynamic> json) => LibraryBranch(
    id: _s(json['id']),
    name: _s(json['name']),
    nameAr: _s(json['nameAr']),
    city: _s(json['city']),
    address: _s(json['address']),
    phone: _s(json['phone']),
    openingHours: _s(json['openingHours']),
    latitude: _d(json['latitude']),
    longitude: _d(json['longitude']),
    isMain: json['isMain'] == true,
  );

  final String id;
  final String name;
  final String nameAr;
  final String city;
  final String address;
  final String phone;
  final String openingHours;
  final double latitude;
  final double longitude;
  final bool isMain;
}

class AudioChapter {
  const AudioChapter({
    required this.index,
    required this.title,
    required this.url,
    required this.seconds,
    required this.hasTranscript,
  });

  /// Position in the book's full chapter list, used by the transcript endpoint.
  final int index;
  final String title;
  final String url;
  final int seconds;

  /// Whether word timings exist, for follow-along reading.
  final bool hasTranscript;
}

/// One spoken word and when it is said, in seconds from the chapter start.
class TimedWord {
  const TimedWord(this.text, this.start, this.end);

  final String text;
  final double start;
  final double end;
}

/// A chapter's words, grouped into paragraphs for reading along.
class ChapterTranscript {
  ChapterTranscript(List<TimedWord> raw) : words = _merge(raw) {
    paragraphs = _paragraphs(words);
  }

  final List<TimedWord> words;

  /// Each paragraph as [first word index, end word index).
  late final List<(int, int)> paragraphs;

  static final RegExp _sentenceEnd = RegExp(r'[.!?]["\u201d\u2019)]*$');

  /// Whisper sometimes splits punctuation (".org.", "'s") into its own token.
  static List<TimedWord> _merge(List<TimedWord> raw) {
    final List<TimedWord> out = <TimedWord>[];
    for (final TimedWord w in raw) {
      if (out.isNotEmpty && RegExp(r"^[.,;:!?'\u2019%)]").hasMatch(w.text)) {
        final TimedWord prev = out.removeLast();
        out.add(TimedWord('${prev.text}${w.text}', prev.start, w.end));
      } else {
        out.add(w);
      }
    }
    return out;
  }

  /// A new paragraph starts after a sentence that ends with a long pause,
  /// or after a sentence once the paragraph is long.
  static List<(int, int)> _paragraphs(List<TimedWord> words) {
    final List<(int, int)> out = <(int, int)>[];
    int start = 0;
    for (int i = 0; i < words.length; i++) {
      if (!_sentenceEnd.hasMatch(words[i].text)) continue;
      final double pause = i + 1 < words.length
          ? words[i + 1].start - words[i].end
          : 0;
      final int length = i + 1 - start;
      if ((pause > 1.2 && length >= 8) || length >= 70) {
        out.add((start, i + 1));
        start = i + 1;
      }
    }
    if (start < words.length) out.add((start, words.length));
    return out;
  }

  /// The word being said at [seconds], or -1 before the first word.
  int wordAt(double seconds) {
    int lo = 0, hi = words.length - 1, found = -1;
    while (lo <= hi) {
      final int mid = (lo + hi) >> 1;
      if (words[mid].start <= seconds) {
        found = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return found;
  }

  /// The paragraph holding word [word] (the first before any word is said).
  int paragraphOf(int word) {
    if (word < 0) return 0;
    int lo = 0, hi = paragraphs.length - 1;
    while (lo < hi) {
      final int mid = (lo + hi + 1) >> 1;
      if (paragraphs[mid].$1 <= word) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }
}

class Audiobook {
  const Audiobook({
    required this.id,
    required this.bookId,
    required this.title,
    required this.authorName,
    required this.coverImageUrl,
    required this.language,
    required this.narrator,
    required this.source,
    required this.totalSeconds,
    required this.chapters,
  });

  factory Audiobook.fromJson(Map<String, dynamic> json) => Audiobook(
    id: _s(json['id']),
    bookId: _s(json['bookId']),
    title: _s(json['title']),
    authorName: _s(json['authorName']),
    coverImageUrl: _s(json['coverImageUrl']),
    language: _s(json['language']),
    narrator: _s(json['narrator']),
    source: _s(json['source']),
    totalSeconds: _i(json['totalSeconds']),
    chapters:
        (json['chapters'] is List
                ? json['chapters'] as List<dynamic>
                : const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .toList()
            .asMap()
            .entries
            .map(
              (MapEntry<int, Map<dynamic, dynamic>> e) => AudioChapter(
                index: e.key,
                title: _s(e.value['title']),
                url: _s(e.value['url']),
                seconds: _i(e.value['seconds']),
                hasTranscript: _s(e.value['transcriptUrl']).isNotEmpty,
              ),
            )
            .where((AudioChapter c) => c.url.startsWith('https://'))
            .toList(growable: false),
  );

  final String id;
  final String bookId;
  final String title;
  final String authorName;
  final String coverImageUrl;
  final String language;
  final String narrator;
  final String source;
  final int totalSeconds;
  final List<AudioChapter> chapters;
}
