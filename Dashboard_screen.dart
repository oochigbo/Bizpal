
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onChatsTap;
  final VoidCallback? onSalesTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;

  const DashboardScreen({
    super.key,
    this.onChatsTap,
    this.onSalesTap,
    this.onProfileTap,
    this.onSettingsTap,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  // BIZPAL BRAND COLORS
  static const Color primaryPurple = Color(0xFF6500E8);
  static const Color deepPurple = Color(0xFF20006B);
  static const Color backgroundColor = Color(0xFFF7F5FF);

  void _openSection(int index, VoidCallback? action) {
    setState(() {
      selectedIndex = index;
    });

    if (action != null) {
      action();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_sectionName(index)} screen connection is not set yet.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _sectionName(int index) {
    const names = ['Chats', 'Sales', 'Profile', 'Settings'];
    return names[index];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 20),

                    // FOUR MAIN DASHBOARD CARDS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildFeatureCard(
                                  title: 'Chats',
                                  subtitle: 'Connect and\ncommunicate',
                                  icon: Icons.chat_bubble_rounded,
                                  colors: const [
                                    Color(0xFFAD32FF),
                                    Color(0xFF5100D9),
                                    Color(0xFF30008C),
                                  ],
                                  index: 0,
                                  action: widget.onChatsTap,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _buildFeatureCard(
                                  title: 'Sales',
                                  subtitle: 'Manage your\nsales records',
                                  icon: Icons
                                      .insert_chart_rounded,
                                  colors: const [
                                    Color(0xFF00D7B1),
                                    Color(0xFF00A795),
                                    Color(0xFF006B70),
                                  ],
                                  index: 1,
                                  action: widget.onSalesTap,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: _buildFeatureCard(
                                  title: 'Profile',
                                  subtitle: 'Your business\nprofile',
                                  icon: Icons.person_rounded,
                                  colors: const [
                                    Color(0xFF2695FF),
                                    Color(0xFF0860E9),
                                    Color(0xFF0039B7),
                                  ],
                                  index: 2,
                                  action: widget.onProfileTap,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _buildFeatureCard(
                                  title: 'Settings',
                                  subtitle: 'Manage your\npreferences',
                                  icon: Icons.settings_rounded,
                                  colors: const [
                                    Color(0xFFFFA500),
                                    Color(0xFFFF7100),
                                    Color(0xFFD93600),
                                  ],
                                  index: 3,
                                  action: widget.onSettingsTap,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // BUSINESS GROWTH BANNER
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildGrowthBanner(),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // WHATSAPP-STYLE BOTTOM NAVIGATION
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF7200F5),
                Color(0xFF4100B8),
                Color(0xFF18005A),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(45),
              bottomRight: Radius.circular(45),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    height: 62,
                    width: 62,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFB56AFF),
                          Color(0xFF6500E8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.35),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'B',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 43,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Bizpal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Your business is our priority',
                          style: TextStyle(
                            color: Color(0xFFE8D9FF),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notifications coming soon.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // WELCOME SECTION
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 4),
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back,',
                      style: TextStyle(
                        color: Color(0xFF170D52),
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    const Text(
                      'Bizpal User! 👋',
                      style: TextStyle(
                        color: Color(0xFF170D52),
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Manage your business and stay connected with ease.',
                      style: TextStyle(
                        color: Color(0xFF535078),
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
                      height: 6,
                      width: 90,
                      decoration: BoxDecoration(
                        color: primaryPurple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              Expanded(
                flex: 4,
                child: _buildStoreIllustration(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // BUSINESS ILLUSTRATION
  // --------------------------------------------------

  Widget _buildStoreIllustration() {
    return Container(
      height: 175,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE8DAFF),
            Color(0xFFF9F5FF),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 15,
            right: 12,
            child: Icon(
              Icons.auto_awesome,
              color: primaryPurple.withOpacity(0.5),
              size: 23,
            ),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.storefront_rounded,
                color: Color(0xFF6200D9),
                size: 88,
              ),

              Container(
                width: 90,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFBBA0FF),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'BIZPAL',
                style: TextStyle(
                  color: Color(0xFF4100B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),

          Positioned(
            bottom: 15,
            right: 10,
            child: Icon(
              Icons.trending_up_rounded,
              color: Colors.deepPurple.shade300,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // FEATURE CARDS
  // --------------------------------------------------

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required int index,
    required VoidCallback? action,
  }) {
    return InkWell(
      onTap: () => _openSection(index, action),
      borderRadius: BorderRadius.circular(27),
      child: Container(
        height: 155,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.23),
              blurRadius: 12,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              top: -40,
              child: Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 42,
                ),

                const SizedBox(height: 9),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                height: 31,
                width: 31,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: colors.last,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BUSINESS GROWTH BANNER
  // --------------------------------------------------

  Widget _buildGrowthBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF0E8FF),
            Color(0xFFE4D5FF),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFFD6C2FF),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.track_changes_rounded,
            color: Color(0xFF6500E8),
            size: 49,
          ),

          const SizedBox(width: 12),

          Container(
            height: 55,
            width: 2,
            color: const Color(0xFF8B40F5),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Grow Your Business with Bizpal',
                  style: TextStyle(
                    color: Color(0xFF2D087C),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  'Smart tools. Better connections. Greater success.',
                  style: TextStyle(
                    color: Color(0xFF4A269B),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 5),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7100F5),
                  Color(0xFF3500A4),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: primaryPurple.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Text(
              "Let's Go",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BOTTOM NAVIGATION
  // --------------------------------------------------

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.only(
        top: 10,
        bottom: 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF35106D).withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.chat_bubble_rounded,
            label: 'Chats',
            index: 0,
            action: widget.onChatsTap,
          ),

          _buildNavItem(
            icon: Icons.bar_chart_rounded,
            label: 'Sales',
            index: 1,
            action: widget.onSalesTap,
          ),

          _buildNavItem(
            icon: Icons.person_rounded,
            label: 'Profile',
            index: 2,
            action: widget.onProfileTap,
          ),

          _buildNavItem(
            icon: Icons.settings_rounded,
            label: 'Settings',
            index: 3,
            action: widget.onSettingsTap,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required VoidCallback? action,
  }) {
    final bool isSelected = selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => _openSection(index, action),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 29,
              color: isSelected
                  ? primaryPurple
                  : const Color(0xFF686786),
            ),

            const SizedBox(height: 5),

            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? primaryPurple
                    : const Color(0xFF686786),
                fontSize: 12,
                fontWeight: isSelected
                    ? FontWeight.w900
                    : FontWeight.w600,
              ),
            ),

            const SizedBox(height: 7),

            Container(
              height: 4,
              width: isSelected ? 65 : 0,
              decoration: BoxDecoration(
                color: primaryPurple,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
