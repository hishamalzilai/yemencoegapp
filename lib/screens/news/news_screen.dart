import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import '../../data/news_service.dart';
import 'news_details_screen.dart';

class TailwindColors {
  static const primary = Color(0xFFA30019);
  static const onPrimary = Colors.white;
  static const background = Color(0xFFFCF9F8);
  static const onBackground = Color(0xFF1C1B1B);
  static const surface = Color(0xFFFCF9F8);
  static const onSurface = Color(0xFF1C1B1B);
  static const onSurfaceVariant = Color(0xFF5C3F3D);
  static const surfaceVariant = Color(0xFFE5E2E1);
  static const surfaceContainer = Color(0xFFF0EDED);
  static const surfaceContainerLowest = Colors.white;
  static const secondary = Color(0xFF006E28);
  static const tertiary = Color(0xFF705D00);
  static const error = Color(0xFFBA1A1A);
  static const onError = Colors.white;
}

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        appBar: _buildHeader(),
        body: Column(
          children: [
            _buildAnnouncementsBar(),
            Expanded(child: _buildNewsList()),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return AppBar(
      backgroundColor: TailwindColors.surface.withAlpha(220),
      elevation: 1,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black.withAlpha(10),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.transparent),
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Stack(
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: TailwindColors.onSurfaceVariant,
                size: 28,
              ),
              Positioned(
                top: 2,
                left: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: TailwindColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Image.asset('assets/images/logo.png', width: 32, height: 32),
              const SizedBox(width: 8),
              const Text(
                'الأخبار',
                style: TextStyle(
                  color: TailwindColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: AssetImage(
                  'assets/images/logo.png',
                ), // fallback to profile
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementsBar() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: NewsService.newsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox();

        final announcements = snapshot.data!.where((item) => 
            item['category'] == 'إعلانات' || item['category'] == 'طارئ' || item['category'] == 'عاجل').toList();

        if (announcements.isEmpty) return const SizedBox();
        
        final latestAnnouncement = announcements.first;
        final bool isEmergency = latestAnnouncement['category'] == 'طارئ' || latestAnnouncement['category'] == 'عاجل';

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewsDetailsScreen(newsItem: latestAnnouncement),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isEmergency 
                    ? [TailwindColors.error, TailwindColors.error.withAlpha(200)]
                    : [const Color(0xFFD97706), const Color(0xFFF59E0B)],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (isEmergency ? TailwindColors.error : const Color(0xFFD97706)).withAlpha(60),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(50),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isEmergency ? Icons.warning_rounded : Icons.campaign_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEmergency ? 'تنبيه طارئ' : 'إعلان هام',
                        style: TextStyle(
                          color: Colors.white.withAlpha(220),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        latestAnnouncement['title'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNewsList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: NewsService.newsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return _buildShimmerLoading();
        }

        final newsList = snapshot.data ?? [];
        if (newsList.isEmpty) {
          return const Center(
            child: Text(
              'لا توجد أخبار حالياً',
              style: TextStyle(
                color: TailwindColors.onSurfaceVariant,
                fontSize: 16,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          itemCount: newsList.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final item = newsList[index];
            return _buildNewsCard(item);
          },
        );
      },
    );
  }

  Widget _buildNewsCard(Map<String, dynamic> item) {
    final String category = item['category'] ?? 'أخبار';
    final String title = item['title'] ?? '';
    final String timeStr =
        item['time'] ?? DateFormat('d MMMM yyyy', 'ar').format(DateTime.now());

    Color badgeColor;
    String badgeText = category;
    if (category.contains('طارئ') || category.contains('عاجل')) {
      badgeColor = TailwindColors.error;
      badgeText = 'طارئ';
    } else if (category.contains('إعلان')) {
      badgeColor = TailwindColors.tertiary;
    } else {
      badgeColor = TailwindColors.secondary;
    }

    final bool isEmergency = badgeText == 'طارئ';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NewsDetailsScreen(newsItem: item),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TailwindColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image on the right (RTL start)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    item['image'] ?? 'https://via.placeholder.com/150',
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 96,
                        height: 96,
                        color: TailwindColors.surfaceVariant,
                        child: const Center(
                          child: Icon(
                            Icons.newspaper,
                            color: TailwindColors.onSurfaceVariant,
                            size: 30,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (isEmergency)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: TailwindColors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'طارئ',
                        style: TextStyle(
                          color: TailwindColors.onError,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isEmergency) ...[
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: const BoxDecoration(
                            color: TailwindColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Text(
                          'جديد',
                          style: TextStyle(
                            color: TailwindColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else ...[
                        Text(
                          badgeText,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        timeStr,
                        style: const TextStyle(
                          color: TailwindColors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: const TextStyle(
                      color: TailwindColors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: TailwindColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: TailwindColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 12,
                      color: TailwindColors.surfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 16,
                      color: TailwindColors.surfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 150,
                      height: 16,
                      color: TailwindColors.surfaceVariant,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
