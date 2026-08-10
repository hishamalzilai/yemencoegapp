import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:ui' as ui;

class TailwindColors {
  static const primary = Color(0xFFA30019);
  static const background = Color(0xFFFCF9F8);
  static const onBackground = Color(0xFF1C1B1B);
  static const surface = Color(0xFFFCF9F8);
  static const surfaceContainer = Color(0xFFF0EDED);
  static const surfaceContainerHigh = Color(0xFFEAE7E7);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF1C1B1B);
  static const onSurfaceVariant = Color(0xFF5C3F3D);
  static const outlineVariant = Color(0xFFE6BDBA);
}

class NewsDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> newsItem;

  const NewsDetailsScreen({super.key, required this.newsItem});

  @override
  Widget build(BuildContext context) {
    // Safe fallbacks
    final categoryColor =
        newsItem['categoryColor'] ?? TailwindColors.surfaceContainerHigh;
    final categoryTextColor =
        newsItem['categoryTextColor'] ?? TailwindColors.onSurfaceVariant;
    final String content =
        newsItem['content'] ??
        'تفاصيل الخبر غير متوفرة حالياً، يرجى المحاولة لاحقاً...';
    final String imageUrl =
        newsItem['image'] ?? 'https://via.placeholder.com/400';
    final String title = newsItem['title'] ?? '';

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 320,
              pinned: true,
              backgroundColor: TailwindColors.background,
              elevation: 0,
              scrolledUnderElevation: 1,
              shadowColor: Colors.black.withAlpha(20),
              iconTheme: const IconThemeData(
                color: TailwindColors.onBackground,
              ),
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: TailwindColors.surfaceContainerLowest.withAlpha(200),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: TailwindColors.onBackground,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'news_image_$title',
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: TailwindColors.surfaceContainerHigh,
                            child: const Center(
                              child: FaIcon(
                                FontAwesomeIcons.newspaper,
                                color: TailwindColors.onSurfaceVariant,
                                size: 50,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 80,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              TailwindColors.background,
                              TailwindColors.background.withAlpha(0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                decoration: const BoxDecoration(
                  color: TailwindColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                transform: Matrix4.translationValues(0.0, -32.0, 0.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor is String
                                ? TailwindColors.surfaceContainerHigh
                                : categoryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            newsItem['category'] ?? 'عام',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: categoryTextColor is String
                                  ? TailwindColors.onSurfaceVariant
                                  : categoryTextColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: TailwindColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: TailwindColors.surfaceContainerHigh,
                            ),
                          ),
                          child: Row(
                            children: [
                              const FaIcon(
                                FontAwesomeIcons.clock,
                                size: 14,
                                color: TailwindColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                newsItem['time'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: TailwindColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: TailwindColors.onBackground,

                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(
                      color: TailwindColors.surfaceContainerHigh,
                      thickness: 1,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      content,
                      style: const TextStyle(
                        fontSize: 16,
                        color: TailwindColors.onSurfaceVariant,
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
