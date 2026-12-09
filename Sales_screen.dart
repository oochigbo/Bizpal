import 'package:flutter/material.dart';

class SalesScreen extends StatelessWidget {
  final VoidCallback? onRecordSaleTap;
  final VoidCallback? onSalesHistoryTap;
  final VoidCallback? onAnalyticsTap;
  final VoidCallback? onCustomersTap;
  final VoidCallback? onDebtsTap;
  final VoidCallback? onStockTap;

  final String totalSalesText;
  final String moneyReceivedText;
  final String outstandingDebtText;
  final String customersCountText;

  const SalesScreen({
    super.key,
    this.onRecordSaleTap,
    this.onSalesHistoryTap,
    this.onAnalyticsTap,
    this.onCustomersTap,
    this.onDebtsTap,
    this.onStockTap,
    this.totalSalesText = '₦0.00',
    this.moneyReceivedText = '₦0.00',
    this.outstandingDebtText = '₦0.00',
    this.customersCountText = '0',
  });

  static const Color primaryPurple = Color(0xFF6500E8);
  static const Color deepPurple = Color(0xFF20006B);
  static const Color background = Color(0xFFF7F5FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: deepPurple,
        foregroundColor: Colors.white,
        title: const Text(
          'Sales Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF7200F5),
                    Color(0xFF4100B8),
                    Color(0xFF18005A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.point_of_sale_rounded,
                    color: Colors.white,
                    size: 35,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Manage Your Sales',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Record transactions, track customers '
                    'and understand your business performance.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onRecordSaleTap,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Record New Sale'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: deepPurple,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Sales Overview',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: deepPurple,
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: _overviewCard(
                    'Total Sales',
                    totalSalesText,
                    Icons.trending_up_rounded,
                    primaryPurple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _overviewCard(
                    'Money Received',
                    moneyReceivedText,
                    Icons.account_balance_wallet_rounded,
                    const Color(0xFF008F78),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _overviewCard(
                    'Outstanding Debt',
                    outstandingDebtText,
                    Icons.pending_actions_rounded,
                    const Color(0xFFFF8A00),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _overviewCard(
                    'Customers',
                    customersCountText,
                    Icons.people_alt_rounded,
                    const Color(0xFF2676E8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 27),
            const Text(
              'Sales Tools',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: deepPurple,
              ),
            ),
            const SizedBox(height: 13),
            _menuTile(
              'Sales History',
              'View all recorded transactions',
              Icons.receipt_long_rounded,
              const Color(0xFF6500E8),
              onSalesHistoryTap,
            ),
            _menuTile(
              'Sales Analytics',
              'Understand your daily and monthly performance',
              Icons.analytics_rounded,
              const Color(0xFF087FBB),
              onAnalyticsTap,
            ),
            _menuTile(
              'Customer Records',
              'Manage your customers and purchase records',
              Icons.groups_rounded,
              const Color(0xFF008F78),
              onCustomersTap,
            ),
            _menuTile(
              'Outstanding Debts',
              'Track unpaid and partially paid sales',
              Icons.account_balance_rounded,
              const Color(0xFFFF8A00),
              onDebtsTap,
            ),
            _menuTile(
              'Stock Overview',
              'Keep track of your available products',
              Icons.inventory_2_rounded,
              const Color(0xFF2676E8),
              onStockTap,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _overviewCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAE3F8)),
        boxShadow: [
          BoxShadow(
            color: deepPurple.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: deepPurple,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAE3F8)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 8,
          ),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: deepPurple,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: primaryPurple,
          ),
        ),
      ),
    );
  }
}
