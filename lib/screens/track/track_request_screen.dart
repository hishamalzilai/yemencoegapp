import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui' as ui;
import 'package:intl/intl.dart';
import '../../presentation/providers/track_provider.dart';
import '../../data/models/track_request_model.dart';

class TailwindColors {
  static const primary = Color(0xFFA30019);
  static const primaryContainer = Color(0xFFCE1126);
  static const onPrimary = Colors.white;
  static const background = Color(0xFFFCF9F8);
  static const onBackground = Color(0xFF1C1B1B);
  static const surface = Color(0xFFFCF9F8);
  static const onSurface = Color(0xFF1C1B1B);
  static const onSurfaceVariant = Color(0xFF5C3F3D);
  static const surfaceVariant = Color(0xFFE5E2E1);
  static const surfaceContainerLowest = Colors.white;
  static const surfaceContainerLow = Color(0xFFF6F3F2);
  static const surfaceContainer = Color(0xFFF0EDED);
  static const surfaceContainerHigh = Color(0xFFEAE7E7);
  static const surfaceContainerHighest = Color(0xFFE5E2E1);
  static const secondary = Color(0xFF006E28);
  static const secondaryContainer = Color(0xFF82FC90);
  static const onSecondary = Colors.white;
  static const error = Color(0xFFBA1A1A);
  static const onError = Colors.white;
}

class TrackRequestScreen extends ConsumerStatefulWidget {
  const TrackRequestScreen({super.key});

  @override
  ConsumerState<TrackRequestScreen> createState() => _TrackRequestScreenState();
}

class _TrackRequestScreenState extends ConsumerState<TrackRequestScreen>
    with SingleTickerProviderStateMixin {
  final _trackingIdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _trackingIdController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onTrackPressed() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      ref
          .read(trackRequestProvider.notifier)
          .trackRequest(_trackingIdController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackState = ref.watch(trackRequestProvider);

    ref.listen<AsyncValue<TrackRequestModel?>>(trackRequestProvider, (
      previous,
      next,
    ) {
      if (next.hasValue && next.value != null && !next.isLoading) {
        _animationController.forward(from: 0.0);
      }
    });

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TailwindColors.background,
        appBar: _buildHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSearchSection(trackState.isLoading),

              trackState.when(
                data: (data) {
                  if (data == null) return const SizedBox.shrink();
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        _buildRequestDetailsCard(data),
                        const SizedBox(height: 16),
                        _buildTimelineSection(data),
                        if (data.notes != null &&
                            data.notes!.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _buildAdminNotesSection(data.notes!),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (error, stack) => Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: _buildErrorCard(error.toString()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return AppBar(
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
      leading:
          const SizedBox.shrink(), // Usually inside BottomNav, no back button needed, or keep it empty
      leadingWidth: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset('assets/images/logo.png', width: 32, height: 32),
              const SizedBox(width: 8),
              const Text(
                'تتبع الطلب',
                style: TextStyle(
                  color: TailwindColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'متابعة حالة الطلب',
          style: TextStyle(
            color: TailwindColors.onBackground,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'أدخل رقم الطلب المسجل لمتابعة حالة طلبك الحالي.',
          style: TextStyle(
            color: TailwindColors.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: TailwindColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextFormField(
                  controller: _trackingIdController,
                  style: const TextStyle(
                    fontSize: 16,
                    color: TailwindColors.onSurface,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'رقم الطلب',
                    hintStyle: TextStyle(
                      color: TailwindColors.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    suffixIcon: Icon(
                      Icons.search,
                      color: TailwindColors.onSurfaceVariant,
                    ),
                  ),
                  validator: (value) =>
                      value!.trim().isEmpty ? 'يرجى إدخال رقم الطلب' : null,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _onTrackPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TailwindColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 2,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: TailwindColors.onPrimary,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'بحث عن الطلب',
                              style: TextStyle(
                                color: TailwindColors.onPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.manage_search_outlined,
                              color: TailwindColors.onPrimary,
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequestDetailsCard(TrackRequestModel request) {
    Color statusColor;
    Color statusBgColor;
    String statusText = request.statusText;
    bool isPulse = false;

    switch (request.status) {
      case 'processing':
        statusColor = TailwindColors.onSurface;
        statusBgColor = TailwindColors.surfaceContainer;
        isPulse = true;
        break;
      case 'completed':
        statusColor = TailwindColors.secondary;
        statusBgColor = TailwindColors.secondaryContainer.withAlpha(50);
        break;
      case 'rejected':
        statusColor = TailwindColors.error;
        statusBgColor = TailwindColors.error.withAlpha(30);
        break;
      default:
        statusColor = TailwindColors.onSurface;
        statusBgColor = TailwindColors.surfaceContainer;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TailwindColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'رقم الطلب',
                    style: TextStyle(
                      color: TailwindColors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${request.trackingId}',
                    style: const TextStyle(
                      color: TailwindColors.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isPulse) ...[
                      // Manual pulse approximation (or just a colored dot)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: TailwindColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: TailwindColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'نوع الخدمة',
                  style: TextStyle(
                    color: TailwindColors.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
                Text(
                  request.aidType.isEmpty ? 'غير محدد' : request.aidType,
                  style: const TextStyle(
                    color: TailwindColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: TailwindColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'تاريخ التقديم',
                  style: TextStyle(
                    color: TailwindColors.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
                Text(
                  _formatDate(request.createdAt),
                  style: const TextStyle(
                    color: TailwindColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: ui.TextDirection.ltr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection(TrackRequestModel request) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Text(
            'مسار الطلب',
            style: TextStyle(
              color: TailwindColors.onBackground,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: TailwindColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildTimelineLogic(request),
        ),
      ],
    );
  }

  Widget _buildTimelineLogic(TrackRequestModel request) {
    final status = request.status;

    // Status can be: pending, processing, completed, rejected.
    // Wait, the new logic:
    // Step 1: Received
    // Step 2: Processing
    // Step 3: Final Result (Only show 'Rejected' if actually rejected)

    bool step1Done = true; // Always true if we have a record
    bool step1Active = status == 'pending';

    bool step2Done = status == 'completed' || status == 'rejected';
    bool step2Active = status == 'processing';

    bool step3Done = status == 'completed' || status == 'rejected';
    bool isRejected = status == 'rejected';

    return Column(
      children: [
        _buildTimelineItem(
          title: 'استلام الطلب',
          subtitle: 'تم استلام جميع المستندات المطلوبة بنجاح.',
          time: _formatDateTime(request.createdAt),
          isCompleted: step1Done && !step1Active,
          isActive: step1Active,
          isLast: false,
          activeIcon: Icons.check,
          completedColor: TailwindColors.secondary,
        ),
        _buildTimelineItem(
          title: 'قيد المراجعة',
          subtitle: 'جاري مراجعة البيانات من قبل القسم المختص.',
          time: null, // we don't have timestamp for step 2 usually
          isCompleted: step2Done,
          isActive: step2Active,
          isLast: false,
          activeIcon: Icons.hourglass_bottom, // or a dot
          completedColor: TailwindColors.secondary,
          isPulsing: step2Active,
        ),
        _buildTimelineItem(
          title: step3Done
              ? (isRejected ? 'تم الرفض' : 'تمت الموافقة')
              : 'النتيجة النهائية',
          subtitle: step3Done
              ? (isRejected
                    ? 'نعتذر، لم يتم قبول طلبك.'
                    : 'تمت الموافقة على طلبك بنجاح.')
              : 'سيتم إعلامك فور صدور القرار النهائي.',
          time: null,
          isCompleted: step3Done,
          isActive: false,
          isLast: true,
          activeIcon: isRejected ? Icons.close : Icons.more_horiz,
          completedColor: isRejected
              ? TailwindColors.error
              : TailwindColors.secondary,
          pendingIcon: Icons.more_horiz,
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required String? time,
    required bool isCompleted,
    required bool isActive,
    required bool isLast,
    required IconData activeIcon,
    required Color completedColor,
    IconData? pendingIcon,
    bool isPulsing = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Indicator column
          SizedBox(
            width: 32,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (!isLast)
                  Positioned(
                    top: 32,
                    bottom: 0,
                    child: Container(
                      width: 2,
                      color: isCompleted
                          ? completedColor
                          : TailwindColors.surfaceContainerHighest,
                    ),
                  ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? completedColor
                        : (isActive
                              ? TailwindColors.surfaceContainerLowest
                              : TailwindColors.surfaceContainerHigh),
                    shape: BoxShape.circle,
                    boxShadow: (isCompleted || isActive)
                        ? [
                            BoxShadow(
                              color: Colors.black.withAlpha(10),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: isCompleted
                      ? Icon(activeIcon, color: Colors.white, size: 16)
                      : (isActive
                            ? Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (isPulsing)
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: TailwindColors.primaryContainer
                                              .withAlpha(100),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: const BoxDecoration(
                                        color: TailwindColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Icon(
                                pendingIcon ?? Icons.circle,
                                color: TailwindColors.onSurfaceVariant,
                                size: 16,
                              )),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isActive
                          ? TailwindColors.primary
                          : TailwindColors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: TailwindColors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  if (time != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      time,
                      style: const TextStyle(
                        color: TailwindColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                      textDirection: ui.TextDirection.ltr,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminNotesSection(String notes) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TailwindColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info, color: TailwindColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ملاحظات الإدارة',
                  style: TextStyle(
                    color: TailwindColors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notes,
                  style: const TextStyle(
                    color: TailwindColors.onSurfaceVariant,
                    fontSize: 14,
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

  Widget _buildErrorCard(String errorMsg) {
    final cleanMsg = errorMsg.replaceAll('Exception: ', '');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TailwindColors.error.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TailwindColors.error.withAlpha(50)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: TailwindColors.error,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              cleanMsg,
              style: const TextStyle(
                color: TailwindColors.error,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy', 'en').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _formatDateTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM, hh:mm a', 'en').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
