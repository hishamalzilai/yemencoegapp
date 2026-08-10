import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui' as ui;
import '../data/services/api_service.dart';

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

class EmergencyDialog extends StatelessWidget {
  const EmergencyDialog({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: TailwindColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: TailwindColors.primary.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: const FaIcon(
                          FontAwesomeIcons.phoneVolume,
                          color: TailwindColors.primary,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'أرقام التواصل',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: TailwindColors.onBackground,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: TailwindColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: const FaIcon(
                        FontAwesomeIcons.xmark,
                        color: TailwindColors.onSurfaceVariant,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Content
              FutureBuilder<List<dynamic>>(
                future: ApiService().getEmergencyNumbers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: TailwindColors.primary,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError ||
                      !snapshot.hasData ||
                      snapshot.data!.isEmpty) {
                    // Fallback to default static numbers
                    return Column(
                      children: [
                        _buildPhoneButton(
                          title: 'طوارئ الجالية المباشر',
                          number: '0100000000',
                          isEmergency: true,
                        ),
                        const SizedBox(height: 12),
                        _buildPhoneButton(
                          title: 'السفارة اليمنية بالقاهرة',
                          number: '0220000000',
                          isEmergency: false,
                        ),
                      ],
                    );
                  }

                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.5,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: snapshot.data!.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = snapshot.data![index];
                        final type = item['type'] ?? 'other';
                        final isEmergency =
                            (type == 'police' ||
                            type == 'ambulance' ||
                            type == 'fire');
                        return _buildPhoneButton(
                          title: item['name'] ?? 'رقم الطوارئ',
                          number: item['number'] ?? '',
                          isEmergency: isEmergency,
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneButton({
    required String title,
    required String number,
    required bool isEmergency,
  }) {
    final bgColor = isEmergency
        ? TailwindColors.primary.withAlpha(15)
        : TailwindColors.surfaceContainerLowest;
    final borderColor = isEmergency
        ? TailwindColors.primary.withAlpha(30)
        : TailwindColors.surfaceContainerHigh;
    final iconColor = isEmergency
        ? TailwindColors.primary
        : TailwindColors.onSurfaceVariant;

    return GestureDetector(
      onTap: () => _makePhoneCall(number),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isEmergency
                    ? TailwindColors.primary.withAlpha(30)
                    : TailwindColors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.call, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: TailwindColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    number,
                    textDirection: ui.TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      color: isEmergency
                          ? TailwindColors.primary
                          : TailwindColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left, color: TailwindColors.outlineVariant),
          ],
        ),
      ),
    );
  }
}
