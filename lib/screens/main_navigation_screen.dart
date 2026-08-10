import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/theme/app_colors.dart';
import 'home/home_screen.dart';
import 'news/news_screen.dart';
import 'service/service_request_screen.dart';
import 'contact/contact_screen.dart';
import 'track/track_request_screen.dart';

class TailwindColors {
  static const primary = Color(0xFFA30019);
  static const background = Color(0xFFFCF9F8);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const onSurfaceVariant = Color(0xFF5C3F3D);
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(onNavigateToTab: _onItemTapped),
      const ServiceRequestScreen(),
      const TrackRequestScreen(),
      const NewsScreen(),
      const ContactScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  BottomNavigationBarItem _buildBottomNavItem(
    dynamic icon,
    String label,
    int index,
  ) {
    final isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuint,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? TailwindColors.primary.withAlpha(20)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: FaIcon(icon, size: 20),
      ),
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200], // Background outside the mobile view
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 450,
          ), // Mobile width limit
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Scaffold(
              backgroundColor: TailwindColors.background,
              body: SafeArea(
                child: Column(
                  children: [
                    // Top Yemen Flag Bar
                    Container(
                      height: 4,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.yemenRed,
                            AppColors.yemenWhite,
                            AppColors.yemenBlack,
                          ],
                          stops: [0.33, 0.66, 1.0],
                        ),
                      ),
                    ),
                    Expanded(
                      child: IndexedStack(
                        index: _currentIndex,
                        children: _screens,
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: TailwindColors.surfaceContainerLowest,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: BottomNavigationBar(
                      currentIndex: _currentIndex,
                      onTap: _onItemTapped,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      type: BottomNavigationBarType.fixed,
                      selectedItemColor: TailwindColors.primary,
                      unselectedItemColor: TailwindColors.onSurfaceVariant
                          .withAlpha(150),
                      selectedLabelStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      showUnselectedLabels: true,
                      items: [
                        _buildBottomNavItem(
                          FontAwesomeIcons.house,
                          'الرئيسية',
                          0,
                        ),
                        _buildBottomNavItem(
                          FontAwesomeIcons.handHoldingHeart,
                          'مساعدة',
                          1,
                        ),
                        _buildBottomNavItem(
                          FontAwesomeIcons.listCheck,
                          'تتبع',
                          2,
                        ),
                        _buildBottomNavItem(
                          FontAwesomeIcons.newspaper,
                          'الأخبار',
                          3,
                        ),
                        _buildBottomNavItem(
                          FontAwesomeIcons.headset,
                          'تواصل',
                          4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
