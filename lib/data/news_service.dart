import 'dart:async';
import 'package:flutter/material.dart';
import 'services/api_service.dart';

class NewsService {
  static List<Map<String, dynamic>> _currentNews = [];
  static final StreamController<List<Map<String, dynamic>>> _newsController =
      StreamController<List<Map<String, dynamic>>>.broadcast();

  static Stream<List<Map<String, dynamic>>> get newsStream async* {
    if (_currentNews.isNotEmpty) {
      yield _currentNews;
    }
    yield* _newsController.stream;
  }

  static Future<void> initialize() async {
    try {
      final newsList = await ApiService().getNews();
      final mappedNews = newsList.map<Map<String, dynamic>>((item) {
        final createdAt = item['createdAt'] != null
            ? item['createdAt'].toString().substring(0, 10)
            : '';
        return {
          'title': item['title'] ?? 'بدون عنوان',
          'content': item['content'] ?? '',
          'category': 'أخبار',
          'categoryColor': Colors.red[50],
          'categoryTextColor': Colors.red,
          'image':
              item['imageUrl'] ??
              'https://images.unsplash.com/photo-1572252821143-035252882191?w=800&auto=format&fit=crop&q=80',
          'time': createdAt,
        };
      }).toList();

      _currentNews = mappedNews;
      _newsController.add(_currentNews);
    } catch (e) {
      print("Error fetching news: $e");
      // Fallback in case of error
      _currentNews = [];
      _newsController.add(_currentNews);
    }
  }

  static Future<void> refresh() async {
    await initialize();
  }
}
