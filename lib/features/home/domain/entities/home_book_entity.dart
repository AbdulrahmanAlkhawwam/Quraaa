import 'package:equatable/equatable.dart';

/// A book summary displayed in a home feed section.
class HomeBookEntity extends Equatable {
  const HomeBookEntity({
    required this.listingId,
    required this.title,
    required this.author,
    required this.description,
    required this.coverImageUrl,
    required this.categoryId,
    required this.language,
    required this.isbn,
    required this.purchaseCount,
    required this.ratingCount,
    required this.averageRating,
    required this.activeListingCount,
    this.authorPhotoUrl = '',
  });

  final String listingId;
  final String title;
  final String author;
  final String description;
  final String coverImageUrl;
  final String categoryId;
  final String language;
  final String isbn;

  /// Numeric API fields are preserved as strings because the backend can
  /// return values larger than the platform integer range.
  final String purchaseCount;
  final String ratingCount;
  final String averageRating;
  final String activeListingCount;
  final String authorPhotoUrl;

  @override
  List<Object?> get props => <Object?>[
        listingId,
        title,
        author,
        description,
        coverImageUrl,
        categoryId,
        language,
        isbn,
        purchaseCount,
        ratingCount,
        averageRating,
        activeListingCount,
        authorPhotoUrl,
      ];
}
