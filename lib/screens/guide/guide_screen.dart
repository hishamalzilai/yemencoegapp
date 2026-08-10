import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class TailwindColors {
  static const primary = Color(0xFFA30019);
  static const primaryContainer = Color(0xFFCE1126);
  static const onPrimary = Colors.white;
  static const onPrimaryContainer = Color(0xFFFFE0DD);
  static const background = Color(0xFFFCF9F8);
  static const onBackground = Color(0xFF1C1B1B);
  static const surface = Color(0xFFFCF9F8);
  static const surfaceContainer = Color(0xFFF0EDED);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF1C1B1B);
  static const onSurfaceVariant = Color(0xFF5C3F3D);
  static const surfaceVariant = Color(0xFFE5E2E1);
  static const outline = Color(0xFF916F6C);
  static const tertiary = Color(0xFF705D00);
  static const tertiaryContainer = Color(0xFFFFE16B);
  static const onTertiaryContainer = Color(0xFF221B00);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF410002);
}

class GuideItem {
  final String title;
  final String subtitle;
  final dynamic icon;
  final Color color;
  final String intro;
  final List<String> points;
  final String? alert;

  GuideItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.intro = '',
    required this.points,
    this.alert,
  });
}

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  List<GuideItem> _getGuideItems() {
    return [
      GuideItem(
        title: 'إرشادات هامة للقادمين إلى مصر',
        subtitle: 'للسياحة، العلاج، أو الدراسة',
        icon: Icons.flight_land_rounded,
        color: const Color(0xFF00668A),
        points: [
          'كن خير سفير لبلدك وعليك تمثيلها باحترام القوانين والأخلاق العالية.',
          'قبل السفر حاول الاطلاع على معرفة وضع البلد أولاً بأول حتى تتمكن من ترتيب ما ستحتاج إليه خلال رحلة سفرك كاملة.',
          'اسأل عن أسعار الإيجارات، وتكاليف العلاج والسياحة أو الدراسة والمعيشة والمواصلات قبل سفرك.',
          'حافظ على نقودك في مكان آمن واستبدل العملات الأجنبية في البنوك والأماكن المصرح لها قانوناً.',
          'بعد وصولك، توجه إلى مصلحة الجوازات في العباسية لعمل تسجيل الدخول (ختم المثلث) والحصول على الإقامة خلال سبعة أيام.',
        ],
      ),
      GuideItem(
        title: 'المبالغ المصرح حيازتها أثناء السفر',
        subtitle: 'تعليمات الجمارك والنقد الأجنبي',
        icon: Icons.currency_exchange_rounded,
        color: const Color(0xFF006D37),
        points: [
          'يسمح بإدخال النقد الأجنبي عبر المنافذ الرسمية بشرط الإفصاح عنها إذا تجاوز المبلغ عشرة آلاف دولار.',
          'للمغادرين، يُسمح بحمل 10 آلاف دولار أو ما يعادلها، ويُشترط وجود نموذج إفصاح إذا تجاوز المبلغ ذلك.',
          'يُسمح للقادمين والمغادرين بحمل مبلغ لا يتجاوز خمسة آلاف جنيه مصري.',
        ],
        alert: 'ومن يخالف هذه التعليمات يعرض نفسه للمساءلة القانونية.',
      ),
      GuideItem(
        title: 'شراء عقار لضمان حقوقك',
        subtitle: 'إرشادات قانونية هامة قبل الشراء',
        icon: Icons.real_estate_agent_rounded,
        color: const Color(0xFF7A5733),
        intro: 'ملكية العقار لا تنتقل إلا بالتسجيل الرسمي في الشهر العقاري.',
        points: [
          'تقديم ما يفيد تحويل مقابل الثمن بالعملة الأجنبية من الخارج بأحد البنوك المصرية (لغير المصريين).',
          'الاتفاق مع مكتب محاماة موثوق للتحقق من أمان العقار وسلامته قانونياً.',
          'الإطلاع على مستندات الملكية كاملة وترخيص البناء.',
          'مراجعة الجهات المعنية للتأكد من عدم وجود مديونية أو قرار إزالة.',
          'طلب التوكيلات اللازمة من البائع (موثقة) لتسهيل نقل الملكية.',
        ],
      ),
      GuideItem(
        title: 'نصيحة قانونية هامة',
        subtitle: 'حمل الأمتعة والأغراض',
        icon: Icons.balance_rounded,
        color: const Color(0xFF6B4FA2),
        points: [
          'يُرجى التحلي بأقصى درجات الحذر عند السفر.',
          'تجنب حمل أي أمتعة أو حقائب أو أغراض لا تعود ملكيتها للمسافر شخصياً.',
        ],
        alert: 'هذا الإجراء يهدف إلى حمايتك من الوقوع تحت طائلة المساءلة القانونية.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _getGuideItems();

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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'الدليل الشامل',
                      style: TextStyle(
                        color: TailwindColors.onBackground,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildGuideCard(context, item),
                  )),
                ],
              ),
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
        'دليل المواطنين',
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
              Icons.menu_book_rounded,
              color: TailwindColors.primary,
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'إرشادات هامة',
            style: TextStyle(
              color: TailwindColors.onBackground,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'للجالية اليمنية والوافدين إلى جمهورية مصر العربية. قمنا بإعداد هذا الدليل ليكون مرجعك الشامل في التعرف على الأنظمة، والتوجيهات القانونية والصحية لحماية حقوقك وتسهيل إقامتك.',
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

  Widget _buildGuideCard(BuildContext context, GuideItem item) {
    return Container(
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
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: 20,
            top: 0,
          ),
          iconColor: TailwindColors.primary,
          collapsedIconColor: TailwindColors.onSurfaceVariant,
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: item.color.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.color, size: 24),
          ),
          title: Text(
            item.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: TailwindColors.onBackground,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              item.subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: TailwindColors.onSurfaceVariant,
              ),
            ),
          ),
          children: [
            const Divider(color: TailwindColors.surfaceVariant, height: 24),
            if (item.intro.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TailwindColors.tertiaryContainer.withAlpha(50),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TailwindColors.tertiaryContainer),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: TailwindColors.tertiary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.intro,
                        style: const TextStyle(
                          fontSize: 13,
                          color: TailwindColors.onSurface,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            ...item.points.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: item.color.withAlpha(200),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        point,
                        style: const TextStyle(
                          fontSize: 13,
                          color: TailwindColors.onSurface,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (item.alert != null) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TailwindColors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TailwindColors.errorContainer),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: TailwindColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.alert!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: TailwindColors.onErrorContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
