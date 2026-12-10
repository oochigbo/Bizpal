
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SalesHistoryScreen extends StatefulWidget {
  final String businessId;

  const SalesHistoryScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<SalesHistoryScreen> createState() =>
      _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final supabase = Supabase.instance.client;

  static const Color primaryPurple = Color(0xFF6500E8);
  static const Color deepPurple = Color(0xFF20006B);
  static const Color background = Color(0xFFF7F5FF);

  late Future<List<Map<String, dynamic>>> salesFuture;

  String selectedStatus = 'All';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    salesFuture = loadSales();
  }

  // Load actual sales records from Supabase.
  Future<List<Map<String, dynamic>>> loadSales() async {
    final response = await supabase
        .from('sales_record')
        .select()
        .eq('business_id', widget.businessId)
        .order('created_at', ascending: false);

    final rows =
        List<Map<String, dynamic>>.from(response);

    final Map<String, Map<String, dynamic>> groupedSales = {};

    for (final row in rows) {
      final transactionId =
          row['transaction_id']?.toString();

      final groupKey =
          transactionId == null || transactionId.isEmpty
              ? 'single_${row['id']}'
              : transactionId;

      if (!groupedSales.containsKey(groupKey)) {
        groupedSales[groupKey] = {
          'customer_name': row['customer_name'],
          'customer_phone': row['customer_phone'],
          'created_at': row['created_at'],
          'payment_method': row['payment_method'],
          'payment_status': row['payment_status'],
          'amount_paid': row['amount_paid'],
          'outstanding_balance':
              row['outstanding_balance'],
          'items': <Map<String, dynamic>>[],
          'total_amount': 0.0,
        };
      }

      final sale = groupedSales[groupKey]!;

      sale['items'].add(row);

      sale['total_amount'] =
          (sale['total_amount'] as double) +
          ((row['total_amount'] as num?)?.toDouble() ?? 0);
    }

    return groupedSales.values.toList();
  }

  // Search and filter sales.
  List<Map<String, dynamic>> filterSales(
    List<Map<String, dynamic>> sales,
  ) {
    return sales.where((sale) {
      final status =
          sale['payment_status']?.toString().toLowerCase() ?? '';

      final matchesStatus = selectedStatus == 'All' ||
          status == selectedStatus.toLowerCase();

      final query = searchQuery.trim().toLowerCase();

      if (query.isEmpty) {
        return matchesStatus;
      }

      final customer =
          sale['customer_name']?.toString().toLowerCase() ?? '';

      final phone =
          sale['customer_phone']?.toString().toLowerCase() ?? '';

      final items =
          List<Map<String, dynamic>>.from(sale['items']);

      final matchesItem = items.any(
        (item) =>
            (item['item_name']?.toString().toLowerCase() ?? '')
                .contains(query),
      );

      return matchesStatus &&
          (customer.contains(query) ||
              phone.contains(query) ||
              matchesItem);
    }).toList();
  }

  // Format actual monetary values.
  String money(dynamic value) {
    if (value == null) return 'Not recorded';

    final amount = (value as num).toDouble();

    final parts = amount.toStringAsFixed(2).split('.');

    final formattedInt = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );

    return '₦$formattedInt.${parts[1]}';
  }

  // Format the sale date.
  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    final date =
        DateTime.tryParse(value.toString())?.toLocal();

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

  // Purple Bizpal header.
  Widget buildHeader() {
    final topInset = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.canPop(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        canPop ? 12 : 24,
        topInset + 22,
        24,
        24,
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
          constraints: const BoxConstraints(maxWidth: 1280),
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
                      'Sales History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your business records at a glance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Refresh records',
                onPressed: refreshSales,
                icon: const Icon(
                  Icons.refresh,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 4),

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

  // Search field and payment filters.
  Widget buildFilterControls() {
    const statuses = [
      'All',
      'Paid',
      'Partially paid',
      'Credit',
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Search customer, phone, or product...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: primaryPurple,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: statuses.map((status) {
                  final selected = selectedStatus == status;

                  return ChoiceChip(
                    label: Text(status),
                    selected: selected,
                    selectedColor: primaryPurple,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : deepPurple,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedStatus = status;
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Payment status badge.
  Widget buildStatus(String? status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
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
          fontSize: 11,
        ),
      ),
    );
  }

  // Individual transaction card.
  Widget buildSaleCard(
    Map<String, dynamic> sale, {
    bool inGrid = false,
  }) {
    final items =
        List<Map<String, dynamic>>.from(sale['items']);

    return Container(
      margin: inGrid
          ? EdgeInsets.zero
          : const EdgeInsets.only(bottom: 17),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E5FF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: primaryPurple,
                  size: 25,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale['customer_name']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: deepPurple,
                      ),
                    ),

                    if (sale['customer_phone'] != null &&
                        sale['customer_phone'].toString().isNotEmpty)
                      Text(
                        sale['customer_phone'].toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),

              buildStatus(
                sale['payment_status']?.toString(),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 14,
                color: primaryPurple,
              ),
              const SizedBox(width: 7),
              Text(
                formatDate(sale['created_at']),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),

          const Divider(height: 27),

          const Text(
            'PRODUCTS PURCHASED',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.7,
              fontWeight: FontWeight.bold,
              color: primaryPurple,
            ),
          ),

          const SizedBox(height: 12),

          ...items.map((item) {
            final quantity =
                (item['quantity'] as num?)?.toDouble() ?? 0;

            final unitPrice =
                (item['unit_price'] as num?)?.toDouble() ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: primaryPurple,
                    size: 21,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['item_name']?.toString() ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),

                        Text(
                          '${quantity.toString()} × ${money(unitPrice)}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    money(item['total_amount']),
                    style: const TextStyle(
                      color: deepPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL AMOUNT',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: deepPurple,
                ),
              ),

              Text(
                money(sale['total_amount']),
                style: const TextStyle(
                  fontSize: 19,
                  color: primaryPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          buildDetailRow(
            Icons.payment,
            'Payment method',
            sale['payment_method']?.toString(),
          ),

          buildDetailRow(
            Icons.check_circle_outline,
            'Amount paid',
            money(sale['amount_paid']),
          ),

          buildDetailRow(
            Icons.account_balance_wallet_outlined,
            'Outstanding balance',
            money(sale['outstanding_balance']),
            valueColor: Colors.red,
          ),
        ],
      ),
    );
  }

  // Transaction payment details.
  Widget buildDetailRow(
    IconData icon,
    String title,
    String? value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: primaryPurple,
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
              ),
            ),
          ),

          Text(
            value ?? 'Not recorded',
            style: TextStyle(
              color: valueColor ?? deepPurple,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Empty state when there are no matching records.
  Widget buildEmptyState({bool isFiltered = false}) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 110),

        const Icon(
          Icons.receipt_long_outlined,
          size: 75,
          color: primaryPurple,
        ),

        const SizedBox(height: 18),

        Center(
          child: Text(
            isFiltered
                ? 'No matching sales found'
                : 'No sales records yet',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: deepPurple,
            ),
          ),
        ),

        const SizedBox(height: 8),

        Center(
          child: Text(
            isFiltered
                ? 'Try adjusting your search or filter.'
                : 'Your recorded sales will appear here.',
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  // Refresh sales history.
  Future<void> refreshSales() async {
    final future = loadSales();

    setState(() {
      salesFuture = future;
    });

    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Column(
        children: [
          buildHeader(),

          buildFilterControls(),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: salesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: primaryPurple,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 45,
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'Unable to load sales history.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 16),

                          ElevatedButton(
                            onPressed: refreshSales,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allSales = snapshot.data ?? [];

                final sales = filterSales(allSales);

                if (sales.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refreshSales,
                    color: primaryPurple,
                    child: buildEmptyState(
                      isFiltered: allSales.isNotEmpty,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refreshSales,
                  color: primaryPurple,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxWidth =
                          constraints.maxWidth > 1280
                              ? 1280.0
                              : constraints.maxWidth;

                      final columns = maxWidth >= 1000
                          ? 3
                          : (maxWidth >= 650 ? 2 : 1);

                      if (columns == 1) {
                        return ListView(
                          padding: const EdgeInsets.all(18),
                          children: [
                            ...sales.map(
                              (sale) => buildSaleCard(sale),
                            ),
                          ],
                        );
                      }

                      const spacing = 17.0;

                      final cardWidth =
                          (maxWidth -
                              36 -
                              (spacing * (columns - 1))) /
                          columns;

                      return SingleChildScrollView(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(18),
                        child: Center(
                          child: SizedBox(
                            width: maxWidth - 36,
                            child: Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: sales.map((sale) {
                                return SizedBox(
                                  width: cardWidth,
                                  child: buildSaleCard(
                                    sale,
                                    inGrid: true,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
