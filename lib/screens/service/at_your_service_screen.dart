import 'package:flutter/material.dart';
import 'dart:ui' as ui;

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
  static const secondaryContainer = Color(0xFF82FC90);
  static const onSecondaryContainer = Color(0xFF00752A);
  static const tertiaryContainer = Color(0xFFC9A900);
  static const onTertiaryContainer = Color(0xFF4C3E00);
}

class AtYourServiceScreen extends StatelessWidget {
  const AtYourServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        appBar: _buildHeader(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWelcomeSection(),
              const SizedBox(height: 32),
              _buildServicesGrid(),
              const SizedBox(height: 32),
              _buildValuesSection(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader(BuildContext context) {
    return AppBar(
      backgroundColor: TailwindColors.surface.withAlpha(240),
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black.withAlpha(10),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.transparent),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: TailwindColors.onSurface, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: const Text(
        'في خدمتكم',
        style: TextStyle(
          color: TailwindColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: TailwindColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TailwindColors.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TailwindColors.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.security_rounded,
              color: TailwindColors.primary,
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'نحن هنا من أجلكم',
            style: TextStyle(
              color: TailwindColors.onBackground,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'تحرص الجالية اليمنية في مصر على تقديم أفضل الخدمات وتوفير الدعم المستمر لكافة أبناء اليمن المقيمين والوافدين في جمهورية مصر العربية. نلتزم بتذليل العقبات وتوفير بيئة داعمة تلبي احتياجاتكم في مختلف الجوانب الحياتية.',
            style: TextStyle(
              color: TailwindColors.onSurfaceVariant,
              fontSize: 14,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildServicesGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'خدماتنا الشاملة',
            style: TextStyle(
              color: TailwindColors.onBackground,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildServiceCard(
          icon: Icons.gavel_rounded,
          title: 'الخدمات القانونية والقنصلية',
          description: 'مساعدات في إنهاء الإجراءات القانونية، التوجيه القنصلي، وحل المشكلات الإدارية التي قد تواجهكم.',
          iconColor: TailwindColors.onSecondaryContainer,
          bgColor: TailwindColors.secondaryContainer,
        ),
        const SizedBox(height: 16),
        _buildServiceCard(
          icon: Icons.local_hospital_rounded,
          title: 'الرعاية الصحية',
          description: 'توجيهات صحية، التعاون مع المستشفيات، وتقديم استشارات لحالات الطوارئ الطبية والمساعدة في التخفيضات.',
          iconColor: TailwindColors.primary,
          bgColor: TailwindColors.primary.withAlpha(30),
        ),
        const SizedBox(height: 16),
        _buildServiceCard(
          icon: Icons.school_rounded,
          title: 'شؤون الطلاب والتعليم',
          description: 'دعم الطلاب الوافدين والمقيمين، التنسيق الجامعي، ومتابعة شؤون المدارس اليمنية في مصر.',
          iconColor: TailwindColors.onTertiaryContainer,
          bgColor: TailwindColors.tertiaryContainer,
        ),
        const SizedBox(height: 16),
        _buildServiceCard(
          icon: Icons.handshake_rounded,
          title: 'الدعم الاجتماعي والإنساني',
          description: 'التكافل الاجتماعي، رعاية الأسر المتعففة، وتنظيم فعاليات مجتمعية تجمع أبناء الجالية.',
          iconColor: const Color(0xFF005C8A),
          bgColor: const Color(0xFF005C8A).withAlpha(30),
        ),
      ],
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String description,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TailwindColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TailwindColors.surfaceVariant.withAlpha(100)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: TailwindColors.onBackground,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: TailwindColors.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValuesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'قيمنا وأهدافنا',
            style: TextStyle(
              color: TailwindColors.onBackground,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: TailwindColors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            children: [
              _ValueRow(
                icon: Icons.check_circle_rounded,
                text: 'الشفافية والمصداقية في العمل المجتمعي.',
              ),
              SizedBox(height: 12),
              _ValueRow(
                icon: Icons.check_circle_rounded,
                text: 'تقديم الدعم والرعاية بدون تمييز.',
              ),
              SizedBox(height: 12),
              _ValueRow(
                icon: Icons.check_circle_rounded,
                text: 'تعزيز الروابط الأخوية بين أبناء الوطن.',
              ),
              SizedBox(height: 12),
              _ValueRow(
                icon: Icons.check_circle_rounded,
                text: 'التعاون المستمر مع الجهات الرسمية في مصر لضمان حقوق المواطن.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ValueRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ValueRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: TailwindColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: TailwindColors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
