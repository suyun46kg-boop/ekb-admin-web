import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class AdminApiException implements Exception {
  AdminApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AdminStats {
  AdminStats({
    required this.tokens,
    required this.withSubscriptions,
    required this.withoutSubscriptions,
    required this.android,
    required this.ios,
    required this.byCategory,
    required this.recentBroadcasts,
  });

  final int tokens;
  final int withSubscriptions;
  final int withoutSubscriptions;
  final int android;
  final int ios;
  final List<CategoryStat> byCategory;
  final List<Map<String, dynamic>> recentBroadcasts;

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    final totals = (json['totals'] as Map?)?.cast<String, dynamic>() ?? {};
    final categories = (json['by_category'] as List? ?? [])
        .whereType<Map>()
        .map((e) => CategoryStat.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final broadcasts = (json['recent_broadcasts'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    return AdminStats(
      tokens: (totals['tokens'] as num?)?.toInt() ?? 0,
      withSubscriptions: (totals['with_subscriptions'] as num?)?.toInt() ?? 0,
      withoutSubscriptions:
          (totals['without_subscriptions'] as num?)?.toInt() ?? 0,
      android: (totals['android'] as num?)?.toInt() ?? 0,
      ios: (totals['ios'] as num?)?.toInt() ?? 0,
      byCategory: categories,
      recentBroadcasts: broadcasts,
    );
  }
}

class CategoryStat {
  CategoryStat({required this.id, required this.name, required this.subscribers});

  final int id;
  final String name;
  final int subscribers;

  factory CategoryStat.fromJson(Map<String, dynamic> json) => CategoryStat(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        subscribers: (json['subscribers'] as num?)?.toInt() ?? 0,
      );
}

class AdminApi {
  AdminApi(this.adminKey);

  final String adminKey;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'apikey': kSupabaseAnonKey,
        'Authorization': 'Bearer $kSupabaseAnonKey',
        'x-admin-key': adminKey,
      };

  Future<Map<String, dynamic>> _post(
    String url,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse(url),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> _postContent(Map<String, dynamic> body) =>
      _post(kAdminContentUrl, body);

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw AdminApiException(
        'Некорректный ответ сервера (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AdminApiException(
        (json['error'] as String?) ?? 'Ошибка ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return json;
  }

  /// Validates the admin key against the stats endpoint.
  Future<AdminStats> verifyAndFetchStats() => fetchStats();

  Future<AdminStats> fetchStats() async {
    final json = await _post(kAdminStatsUrl, {});
    return AdminStats.fromJson(json);
  }

  Future<List<Map<String, dynamic>>> listCarousel() async {
    final json = await _postContent({'action': 'list_carousel'});
    return _asList(json['items']);
  }

  Future<void> addCarousel({
    String? images,
    String? links,
    List<int>? imageBytes,
    String contentType = 'image/jpeg',
  }) async {
    await _postContent({
      'action': 'add_carousel',
      if (images != null && images.isNotEmpty) 'images': images,
      if (links != null) 'links': links,
      if (imageBytes != null && imageBytes.isNotEmpty)
        'image_base64': base64Encode(imageBytes),
      if (imageBytes != null && imageBytes.isNotEmpty)
        'content_type': contentType,
    });
  }

  Future<void> deleteCarousel(int id) async {
    await _postContent({'action': 'delete_carousel', 'id': id});
  }

  Future<List<Map<String, dynamic>>> listRecommendations() async {
    final json = await _postContent({'action': 'list_recommendations'});
    return _asList(json['items']);
  }

  Future<void> addRecommendation({
    required String listingId,
    int sortOrder = 0,
  }) async {
    await _postContent({
      'action': 'add_recommendation',
      'listing_id': listingId,
      'sort_order': sortOrder,
    });
  }

  Future<void> deleteRecommendation(String id) async {
    await _postContent({'action': 'delete_recommendation', 'id': id});
  }

  Future<List<Map<String, dynamic>>> searchListings(String query) async {
    final json = await _postContent({
      'action': 'search_listings',
      'query': query,
    });
    return _asList(json['items']);
  }

  Future<List<Map<String, dynamic>>> listReports() async {
    final json = await _postContent({'action': 'list_reports'});
    return _asList(json['items']);
  }

  Future<void> reviewListing({
    required String listingId,
    required String decision,
    String? reason,
  }) async {
    await _postContent({
      'action': 'review_listing',
      'listing_id': listingId,
      'decision': decision,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  Future<List<Map<String, dynamic>>> listBroadcasts() async {
    final json = await _postContent({'action': 'list_broadcasts'});
    return _asList(json['items']);
  }

  Future<Map<String, dynamic>> sendBroadcast({
    required String title,
    required String body,
    String type = 'news',
    String? imageUrl,
    String? linkRoute,
    int? categoryId,
  }) async {
    return _post(kSendBroadcastUrl, {
      'title': title,
      'body': body,
      'type': type,
      if (imageUrl != null && imageUrl.isNotEmpty) 'image_url': imageUrl,
      if (linkRoute != null && linkRoute.isNotEmpty) 'link_route': linkRoute,
      if (categoryId != null) 'category_id': categoryId,
    });
  }

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
