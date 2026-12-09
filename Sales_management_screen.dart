
import 'package:flutter/material.dart';

class SalesManagementScreen extends StatefulWidget {
  final VoidCallback? onDashboardTap;
  final VoidCallback? onSalesTap;
  final VoidCallback? onChatsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;

  final VoidCallback? onRecordSalesTap;
  final VoidCallback? onInvoicesTap;
  final VoidCallback? onMarketListTap;
  final VoidCallback? onSalesHistoryTap;
  final VoidCallback? onPaymentRecordsTap;
  final VoidCallback? onDebtManagementTap;
  final VoidCallback? onRemindersTap;
  final VoidCallback? onSalesReportsTap;
  final VoidCallback? onNewSaleTap;
  final VoidCallback? onViewReportTap;

  const SalesManagementScreen({
    super.key,
    this.onDashboardTap,
    this.onSalesTap,
    this.onChatsTap,
    this.onProfileTap,
    this.onSettingsTap,
    this.onRecordSalesTap,
    this.onInvoicesTap,
    this.onMarketListTap,
    this.onSalesHistoryTap,
    this.onPaymentRecordsTap,
    this.onDebtManagementTap,
    this.onRemindersTap,
    this.onSalesReportsTap,
    this.onNewSaleTap,
    this.onViewReportTap,
  });

  @override
  State<SalesManagementScreen> createState() =>
      _SalesManagementScreenState();
}

class _SalesManagementScreenState
    extends State<SalesManagementScreen> {

  static const Color purple = Color(0xFF6500E8);
  static const Color deepPurple = Color(0xFF20006B);
  static const Color background = Color(0xFFF7F5FF);

  String selectedPeriod = 'This Month';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [

            // BIZPAL HEADER
            SliverToBoxAdapter(
              child: _buildHeader(),
            ),

            // SALES MANAGEMENT TITLE
            SliverToBoxAdapter(
              child: _buildTitle(),
            ),

            // SALES SUMMARY CARDS
            SliverToBoxAdapter(
              child: _buildSummaryCards(),
            ),

            // SALES PERFORMANCE
            SliverToBoxAdapter(
              child: _buildPerformance(),
            ),

            // MANAGEMENT TOOLS HEADER
            SliverToBoxAdapter(
              child: _buildToolsHeader(),
            ),

            // EIGHT MANAGEMENT SECTIONS
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                16, 12, 16, 12,
              ),
              sliver: SliverGrid(
                delegate: SliverChildListDelegate([
                  _toolCard(
                    icon: Icons.receipt_long_rounded,
                    title: 'Record Sales',
                    subtitle: 'Enter new sale',
                    color: purple,
                    lightColor: const Color(0xFFEDE0FF),
                    onTap: widget.onRecordSalesTap,
                  ),

                  _toolCard(
                    icon: Icons.description_rounded,
                    title: 'Invoices',
                    subtitle: 'Create bills',
                    color: const Color(0xFF079B63),
                    lightColor: const Color(0xFFD9F8E9),
                    onTap: widget.onInvoicesTap,
                  ),

                  _toolCard(
                    icon: Icons.shopping_cart_rounded,
                    title: 'Market List',
                    subtitle: 'Plan purchases',
                    color: const Color(0xFFEF8500),
                    lightColor: const Color(0xFFFFE9C9),
                    onTap: widget.onMarketListTap,
                  ),

                  _toolCard(
                    icon: Icons.history_rounded,
                    title: 'Sales History',
                    subtitle: 'View past sales',
                    color: const Color(0xFF0867E9),
                    lightColor: const Color(0xFFDCEBFF),
                    onTap: widget.onSalesHistoryTap,
                  ),

                  _toolCard(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Payment Records',
                    subtitle: 'Track payments',
                    color: const Color(0xFF087D86),
                    lightColor: const Color(0xFFD9F5F5),
                    onTap: widget.onPaymentRecordsTap,
                  ),

                  _toolCard(
                    icon: Icons.groups_rounded,
                    title: 'Debt Management',
                    subtitle: 'Manage customers',
                    color: const Color(0xFFE87516),
                    lightColor: const Color(0xFFFFE6D4),
                    onTap: widget.onDebtManagementTap,
                  ),

                  _toolCard(
                    icon: Icons.notifications_active_rounded,
                    title: 'Reminders',
                    subtitle: 'Set follow-ups',
                    color: const Color(0xFF7600D9),
                    lightColor: const Color(0xFFF0DFFF),
                    onTap: widget.onRemindersTap,
                  ),

                  _toolCard(
                    icon: Icons.analytics_rounded,
                    title: 'Sales Reports',
                    subtitle: 'View reports',
                    color: const Color(0xFF087F70),
                    lightColor: const Color(0xFFD8F5EC),
                    onTap: widget.onSalesReportsTap,
                  ),
                ]),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.12,
                ),
              ),
            ),

            // NEW SALE BUTTON
            SliverToBoxAdapter(
              child: _buildNewSaleButton(),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // =====================================
  // BIZPAL HEADER
  // =====================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        22, 20, 22, 22,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF8500FF),
            Color(0xFF5000D9),
            Color(0xFF20006B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(38),
          bottomRight: Radius.circular(38),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white70,
                width: 2,
              ),
              color: Colors.white.withOpacity(0.13),
            ),
            alignment: Alignment.center,
            child: const Text(
              'B',
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 14),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bizpal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Your business is our priority',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SALES MANAGEMENT TITLE
  // =====================================

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20, 22, 20, 18,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.query_stats_rounded,
            color: purple,
            size: 45,
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sales Management',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: deepPurple,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Track sales, manage stock and grow your business',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            initialValue: selectedPeriod,
            onSelected: (value) {
              setState(() {
                selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              'Today',
              'This Week',
              'This Month',
              'This Year',
              'All Time',
            ].map((period) {
              return PopupMenuItem(
                value: period,
                child: Text(period),
              );
            }).toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE0FF),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: const Color(0xFFD5B9FF),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: purple,
                    size: 17,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    selectedPeriod,
                    style: const TextStyle(
                      color: deepPurple,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: purple,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SUMMARY CARDS
  // =====================================

  Widget _buildSummaryCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.45,
        children: [
          _summaryCard(
            title: 'Total Sales',
            amount: '₦0.00',
            icon: Icons.shopping_cart_rounded,
            colors: const [
              Color(0xFFB52CFF),
              Color(0xFF6500E8),
            ],
          ),

          _summaryCard(
            title: 'Payments Received',
            amount: '₦0.00',
            icon: Icons.account_balance_wallet_rounded,
            colors: const [
              Color(0xFF08D69A),
              Color(0xFF008779),
            ],
          ),

          _summaryCard(
            title: 'Outstanding Debt',
            amount: '₦0.00',
            icon: Icons.handshake_rounded,
            colors: const [
              Color(0xFFFFC928),
              Color(0xFFF05A00),
            ],
          ),

          _summaryCard(
            title: 'Total Transactions',
            amount: '0',
            icon: Icons.receipt_long_rounded,
            colors: const [
              Color(0xFF35B6FF),
              Color(0xFF0052DD),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String amount,
    required IconData icon,
    required List<Color> colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.23),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 23,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Text(
            'Your business summary',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SALES PERFORMANCE
  // =====================================

  Widget _buildPerformance() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        16, 22, 16, 20,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE8DCFF),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: purple,
                size: 30,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Sales Performance',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: deepPurple,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.onViewReportTap,
                child: const Text(
                  'View Report →',
                  style: TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 145,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(4, (index) {
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: 100,
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 36,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5D8FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Week ${index + 1}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Your sales performance will appear here once you start recording sales.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black45,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // MANAGEMENT TOOLS HEADER
  // =====================================

  Widget _buildToolsHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF7900FF),
            Color(0xFF4100C9),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.20),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(
            Icons.apps_rounded,
            color: Colors.white,
            size: 30,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sales Management Tools',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Everything you need to manage your sales',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // INDIVIDUAL MANAGEMENT TOOL CARD
  // =====================================

  Widget _toolCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color lightColor,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Ink(
          decoration: BoxDecoration(
            color: lightColor,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: color.withOpacity(0.17),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 32,
                  color: color,
                ),

                const SizedBox(height: 9),

                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: deepPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 7),

                Container(
                  height: 28,
                  width: 28,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.15),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================
  // NEW SALE BUTTON
  // =====================================

  Widget _buildNewSaleButton() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        18, 5, 18, 10,
      ),
      height: 76,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF8500FF),
            Color(0xFF4C00CF),
            Color(0xFF26006D),
          ],
        ),
        borderRadius: BorderRadius.circular(45),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onNewSaleTap ??
              widget.onRecordSalesTap,
          borderRadius: BorderRadius.circular(45),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                color: Colors.white,
                size: 35,
              ),
              SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New Sale',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Record a new transaction now',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              SizedBox(width: 14),
              CircleAvatar(
                radius: 17,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: purple,
                  size: 17,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // BOTTOM NAVIGATION
  // =====================================

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: 1,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: purple,
          unselectedItemColor: Colors.blueGrey,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          onTap: (index) {
            switch (index) {
              case 0:
                widget.onDashboardTap?.call();
                break;
              case 1:
                widget.onSalesTap?.call();
                break;
              case 2:
                widget.onChatsTap?.call();
                break;
              case 3:
                widget.onProfileTap?.call();
                break;
              case 4:
                widget.onSettingsTap?.call();
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Sales',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_rounded),
              label: 'Chats',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
