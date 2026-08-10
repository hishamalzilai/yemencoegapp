import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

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
  static const secondaryContainer = Color(0xFF82FC90);
  static const onSecondaryContainer = Color(0xFF00752A);
  static const onPrimary = Colors.white;
  static const outlineVariant = Color(0xFFE6BDBA);
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _launchUrl(String scheme, String path) async {
    final Uri launchUri = Uri(scheme: scheme, path: path);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _launchWebUrl(String url) async {
    final Uri launchUri = Uri.parse(url);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Banner Section
                  Container(
                    height: 256,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(32),
                        bottomRight: Radius.circular(32),
                      ),
                      image: DecorationImage(
                        image: NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuCdL46jmHhR-ykIrvXM9bkYKKIUtDzWG0EbyaewBLfbqZLllKd81DMaeecZQbtGIqbGv07yGKbBNm_qkz7o00ss87IbCUS8JO2-UEwKO21un2qlQpF0PPvr3SZd-NoeHy52ov6uLtYxck3lu9Oy-7YQiPhD-9vuBee1DI9JfutMtsjlSRapzCI9e26S2hGQKzomf9V1DR3zfQpjd8u5hw3t40f2N1xYeZEbKTVLXh4trgVkC63uVpkt',
                        ),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(32),
                              bottomRight: Radius.circular(32),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                TailwindColors.background,
                                TailwindColors.background.withValues(
                                  alpha: 0.4,
                                ),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 24,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'نحن هنا لخدمتك',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: TailwindColors.onBackground,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 280,
                                child: Text(
                                  'تواصل معنا في أي وقت، نحن نعمل على توفير الدعم والمساعدة لجميع أفراد الجالية اليمنية في مصر.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: TailwindColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),

                        // Location Section
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: TailwindColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'مقر الجالية اليمنية',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: TailwindColors.onBackground,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: TailwindColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color:
                                          TailwindColors.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.map,
                                      color: TailwindColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'العنوان الرئيسي',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: TailwindColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '25 شارع الدقي، الدور الرابع، متفرع من ميدان المساحة، محافظة الجيزة، جمهورية مصر العربية.',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color:
                                                TailwindColors.onSurfaceVariant,
                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                height: 160,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  image: const DecorationImage(
                                    image: NetworkImage(
                                      'https://lh3.googleusercontent.com/aida-public/AB6AXuBRjOR1KOmr9gvZE_i3o8cc2xTpo2P5Uu5m2hTLOwPEYE3yNyz_bL9etDhA9NAxB0aaxlk9d75RIfsyGxjJTZzgNfscLl95fsytJEtnr28Zmv3vJyeTuh4k6dQUf6LZjXlzx_YiieaBJo6bOCz53akounkV8yNEXvg_NUPXFmBis_fjj-ApBW5Ir07qG2f_ZNtNrIePYQAfRD09gv9d4AbcQQeGxTpTKR5t4iIxgwKNipzJ3h9n-GJw',
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: TailwindColors.surface.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => _launchWebUrl(
                                  'https://www.google.com/maps/search/?api=1&query=25+Dokki+Street+Giza',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      TailwindColors.secondaryContainer,
                                  foregroundColor:
                                      TailwindColors.onSecondaryContainer,
                                  elevation: 1,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.directions, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'الحصول على الاتجاهات',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Official Contact Info
                        Row(
                          children: [
                            Icon(
                              Icons.contact_support,
                              color: TailwindColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'معلومات التواصل الرسمية',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: TailwindColors.onBackground,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildContactCard(
                          icon: Icons.call,
                          title: 'الاستفسارات العامة',
                          subtitle: '+20 123 456 7890',
                          onTap: () => _launchUrl('tel', '+201234567890'),
                        ),
                        const SizedBox(height: 12),
                        _buildContactCard(
                          icon: Icons.support_agent,
                          title: 'شؤون الطلاب',
                          subtitle: '+20 109 876 5432',
                          onTap: () => _launchUrl('tel', '+201098765432'),
                        ),
                        const SizedBox(height: 12),
                        _buildContactCard(
                          icon: Icons.mail,
                          title: 'البريد الإلكتروني',
                          subtitle: 'info@yemenicommunity.eg',
                          onTap: () =>
                              _launchUrl('mailto', 'info@yemenicommunity.eg'),
                        ),

                        const SizedBox(height: 32),

                        // Social Media
                        Center(
                          child: Text(
                            'تابعنا على منصات التواصل',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: TailwindColors.onBackground,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildSocialButton(
                              icon: FontAwesomeIcons.whatsapp,
                              color: const Color(0xFF25D366),
                              onTap: () {},
                            ),
                            const SizedBox(width: 16),
                            _buildSocialButton(
                              icon: FontAwesomeIcons.instagram,
                              color: const Color(0xFFE1306C),
                              onTap: () {},
                            ),
                            const SizedBox(width: 16),
                            _buildSocialButton(
                              icon: FontAwesomeIcons.xTwitter,
                              color: Colors.black,
                              onTap: () {},
                            ),
                            const SizedBox(width: 16),
                            _buildSocialButton(
                              icon: FontAwesomeIcons.facebookF,
                              color: const Color(0xFF1877F2),
                              onTap: () {},
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Emergency Button
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: ElevatedButton(
                onPressed: () => _launchUrl('tel', '112'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: TailwindColors.primary,
                  foregroundColor: TailwindColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 8,
                  shadowColor: TailwindColors.primary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.sos, size: 20, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'مكالمة طوارئ عاجلة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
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
              color: Colors.black.withValues(alpha: 0.08),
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
                color: icon == Icons.mail
                    ? TailwindColors.surfaceContainerHigh
                    : TailwindColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: icon == Icons.mail
                      ? TailwindColors.onSurfaceVariant
                      : TailwindColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: TailwindColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: TailwindColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              icon == Icons.mail ? Icons.open_in_new : Icons.chevron_left,
              color: TailwindColors.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required dynamic icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child: FaIcon(icon, color: Colors.white, size: 28)),
      ),
    );
  }
}
