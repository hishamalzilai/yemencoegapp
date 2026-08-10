import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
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

class DeveloperSupportScreen extends StatelessWidget {
  const DeveloperSupportScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        appBar: AppBar(
          backgroundColor: TailwindColors.surface.withAlpha(200),
          elevation: 1,
          scrolledUnderElevation: 1,
          shadowColor: Colors.black.withAlpha(10),
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.transparent),
            ),
          ),
          iconTheme: const IconThemeData(color: TailwindColors.primary),
          title: const Text(
            'مطور التطبيق',
            style: TextStyle(
              color: TailwindColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Developer Avatar / Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TailwindColors.surfaceContainerLowest,
                  boxShadow: [
                    BoxShadow(
                      color: TailwindColors.primary.withAlpha(20),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: TailwindColors.primary.withAlpha(30),
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          TailwindColors.primary.withAlpha(20),
                          TailwindColors.primary.withAlpha(50),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: FaIcon(
                        FontAwesomeIcons.code,
                        size: 40,
                        color: TailwindColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Name and Title
              const Text(
                'م. هشام الزيلعي',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: TailwindColors.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: TailwindColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'مهندس برمجيات ومطور التطبيق',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: TailwindColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Description
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: TailwindColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: TailwindColors.primary,
                      size: 32,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'هذه الصفحة مخصصة لاستقبال الشكاوى والاقتراحات الفنية الخاصة بتطوير التطبيق وتحسين أدائه. يسعدني تواصلكم لسماع أفكاركم ومقترحاتكم.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: TailwindColors.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Contact Links Header
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'قنوات التواصل',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: TailwindColors.onBackground,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // WhatsApp Button
              _buildContactCard(
                icon: FontAwesomeIcons.whatsapp,
                iconColor: const Color(0xFF25D366),
                title: 'تواصل عبر واتساب',
                subtitle: '+20 106 913 1699',
                onTap: () => _launchUrl('https://wa.me/201069131699'),
              ),

              const SizedBox(height: 16),

              // Facebook Button
              _buildContactCard(
                icon: FontAwesomeIcons.facebookF,
                iconColor: const Color(0xFF1877F2),
                title: 'حساب فيسبوك',
                subtitle: '@hishamalzailai',
                onTap: () =>
                    _launchUrl('https://www.facebook.com/hishamalzailai'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required dynamic icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: TailwindColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Center(child: FaIcon(icon, color: iconColor, size: 22)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: TailwindColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textDirection: ui.TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 13,
                      color: TailwindColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left,
              color: TailwindColors.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}
