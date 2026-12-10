import 'package:flutter/material.dart';

class SaleDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> sale;

  const SaleDetailsScreen({
    super.key,
    required this.sale,
  });

  static const Color primaryPurple = Color(0xFF6500E8);
  static const Color deepPurple = Color(0xFF20006B);
  static const Color background = Color(0xFFF7F5FF);

  String money(dynamic value) {
    if (value == null) return 'Not recorded';

    final amount = (value as num).toDouble();
    final parts = amount.toStringAsFixed(2).split('.');

    final formatted = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );

    return '₦$formatted.${parts[1]}';
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    final date = DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return 'Date unavailable';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Color statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'partially paid':
        return Colors.orange;
      case 'credit':
        return Colors.red;
      default:
        return primaryPurple;
    }
  }

  Widget buildHeader(BuildContext context) {
    final canPop = Navigator.canPop(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        canPop ? 12 : 24,
        MediaQuery.paddingOf(context).top + 18,
        24,
        25,
      ),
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
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Row(
            children: [
              if (canPop)
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                  ),
                ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sale Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Complete transaction information',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.receipt_long,
                color: Colors.white,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryPurple),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: deepPurple,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget detailRow(
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? deepPurple,
                fontSize: 13,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatus(String? status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status ?? 'Not recorded',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget buildProductList() {
    final items = List>.from(sale['items'] ?? []);

    if (items.isEmpty) {
      return const Text(
        'No product details available.',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Column(
      children: items.map((item) {
        final quantity = (item['quantity'] as num?)?.toDouble() ?? 0;
        final unitPrice = (item['unit_price'] as num?)?.toDouble() ?? 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                color: primaryPurple,
                size: 23,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['item_name']?.toString() ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: deepPurple,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${quantity.toString()} × ${money(unitPrice)}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                money(item['total_amount']),
                style: const TextStyle(
                  color: primaryPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerName = sale['customer_name']?.toString() ?? '';
    final customerPhone = sale['customer_phone']?.toString() ?? '';
    final status = sale['payment_status']?.toString();

    final customerSection = buildSection(
      title: 'Customer Information',
      icon: Icons.person_outline,
      children: [
        detailRow('Customer name', customerName),
        detailRow(
          'Phone number',
          customerPhone.isEmpty ? 'Not recorded' : customerPhone,
        ),
        detailRow('Transaction date', formatDate(sale['created_at'])),
        detailRow('Payment status', status ?? 'Not recorded'),
      ],
    );

    final productsSection = buildSection(
      title: 'Products Purchased',
      icon: Icons.shopping_bag_outlined,
      children: [
        buildProductList(),
      ],
    );

    final paymentSection = buildSection(
      title: 'Payment Information',
      icon: Icons.account_balance_wallet_outlined,
      children: [
        detailRow(
          'Total amount',
          money(sale['total_amount']),
          bold: true,
        ),
        detailRow(
          'Payment method',
          sale['payment_method']?.toString() ?? 'Not recorded',
        ),
        detailRow(
          'Amount paid',
          money(sale['amount_paid']),
        ),
        const Divider(height: 22),
        detailRow(
          'Outstanding balance',
          money(sale['outstanding_balance']),
          valueColor: Colors.red,
          bold: true,
        ),
        const SizedBox(height: 12),
        Center(child: buildStatus(status)),
      ],
    );

    return Scaffold(
      backgroundColor: background,
      body: Column(
        children: [
          buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 750;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: customerSection),
                                const SizedBox(width: 17),
                                Expanded(child: paymentSection),
                              ],
                            )
                          else ...[
                            customerSection,
                            const SizedBox(height: 17),
                            paymentSection,
                          ],
                          const SizedBox(height: 17),
                          productsSection,
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
