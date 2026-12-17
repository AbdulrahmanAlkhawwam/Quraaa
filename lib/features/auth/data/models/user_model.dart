import 'dart:convert';

import '../../../../core/domain/entities/location.dart';
import '../../domain/entities/user.dart';

/// Wire and cache shape of [User]. Carries the session tokens the backend
/// returns on sign-in, which the entity intentionally does not expose.
class UserModel extends User {
  const UserModel({
    super.id,
    super.firstName,
    super.lastName,
    super.phoneNumber,
    super.country,
    super.interests,
    super.birthday,
    super.gender,
    super.location,
    super.language,
    super.deviceAndroidVersion,
    this.accessToken,
    this.refreshToken,
    this.accessTokenExpiration,
  });

  final String? accessToken;
  final String? refreshToken;
  final DateTime? accessTokenExpiration;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final Object? location = json['location'];
    return UserModel(
      id: _string(json['id']) ?? _string(json['userId']),
      firstName: _string(json['firstName']) ?? _string(json['name']),
      lastName: _string(json['lastName']),
      phoneNumber: _string(json['phoneNumber']),
      country: _string(json['country']),
      interests: _interests(json['interests']),
      birthday: _string(json['birthday']) ?? _string(json['dateOfBirth']),
      gender: _string(json['gender']),
      location: location is Map<String, dynamic>
          ? Location.fromJson(location)
          : null,
      language: _string(json['language']),
      deviceAndroidVersion: _string(json['deviceAndroidVersion']),
      accessToken: _string(json['accessToken']),
      refreshToken: _string(json['refreshToken']),
      accessTokenExpiration: _expiration(json['accessTokenExpiration']),
    );
  }

  /// The API sends some of these as numbers (gender is 1 or 2), which a
  /// strict `as String?` cast turned into a failed sign-in.
  static String? _string(Object? value) => value?.toString();

  /// Interest ids, whether the API sends ids or category objects.
  static List<String>? _interests(Object? value) {
    if (value is! List) return null;
    return value
        .map((Object? item) => item is Map ? item['id'] : item)
        .where((Object? id) => id != null)
        .map((Object? id) => id.toString())
        .toList();
  }

  /// An ISO-8601 date, or seconds / milliseconds since the epoch.
  static DateTime? _expiration(Object? value) {
    if (value is num) {
      final int ms = value > 100000000000 ? value.toInt() : (value * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }
    return value == null ? null : DateTime.tryParse(value.toString());
  }

  /// Plain entity with the session tokens stripped, for everything above the
  /// data layer.
  User toEntity() {
    return User(
      id: id,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      country: country,
      interests: interests,
      birthday: birthday,
      gender: gender,
      location: location,
      language: language,
      deviceAndroidVersion: deviceAndroidVersion,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'country': country,
      'interests': interests,
      'birthday': birthday,
      'gender': gender,
      'location': location?.toJson(),
      'language': language,
      'deviceAndroidVersion': deviceAndroidVersion,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'accessTokenExpiration': accessTokenExpiration?.toIso8601String(),
    };
  }

  String toRawJson() => jsonEncode(toJson());

  factory UserModel.fromRawJson(String raw) {
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return UserModel.fromJson(decoded);
  }

  @override
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? country,
    List<String>? interests,
    String? birthday,
    String? gender,
    Location? location,
    String? language,
    String? deviceAndroidVersion,
    String? accessToken,
    String? refreshToken,
    DateTime? accessTokenExpiration,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      country: country ?? this.country,
      interests: interests ?? this.interests,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      location: location ?? this.location,
      language: language ?? this.language,
      deviceAndroidVersion: deviceAndroidVersion ?? this.deviceAndroidVersion,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      accessTokenExpiration:
          accessTokenExpiration ?? this.accessTokenExpiration,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    ...super.props,
    accessToken,
    refreshToken,
    accessTokenExpiration,
  ];
}
