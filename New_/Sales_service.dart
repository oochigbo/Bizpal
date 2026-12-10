
class SalesService {
  static String _transactionKey(Map<String, dynamic> sale) {
    final transactionId =
        sale['transaction_id']?.toString().trim();

    if (transactionId == null || transactionId.isEmpty) {
      return 'single_${sale['id']}';
    }

    return transactionId;
  }

  // Calculate the total for all products in one transaction.
  static double calculateTransactionTotal(
    List<Map<String, dynamic>> items,
  ) {
    double total = 0;

    for (final item in items) {
      final quantity =
          (item['quantity'] as num?)?.toDouble() ?? 0;

      final unitPrice =
          (item['unit_price'] as num?)?.toDouble() ?? 0;

      total += quantity * unitPrice;
    }

    return total;
  }

  // Calculate outstanding customer balance.
  static double calculateOutstandingBalance({
    required double totalAmount,
    required double amountPaid,
  }) {
    final balance = totalAmount - amountPaid;

    return balance > 0.0001 ? balance : 0;
  }

  // Determine payment status.
  static String calculatePaymentStatus({
    required double totalAmount,
    required double amountPaid,
  }) {
    if (amountPaid <= 0) {
      return 'Credit';
    }

    if (amountPaid + 0.0001 >= totalAmount) {
      return 'Paid';
    }

    return 'Partially Paid';
  }

  // Calculate the total quantity of products sold.
  static double calculateTotalQuantity(
    List<Map<String, dynamic>> items,
  ) {
    double totalQuantity = 0;

    for (final item in items) {
      totalQuantity +=
          (item['quantity'] as num?)?.toDouble() ?? 0;
    }

    return totalQuantity;
  }

  // Calculate total goods sold from sales records.
  static double calculateTotalSales(
    List<Map<String, dynamic>> sales,
  ) {
    double total = 0;

    for (final sale in sales) {
      total +=
          (sale['total_amount'] as num?)?.toDouble() ?? 0;
    }

    return total;
  }

  // Calculate actual money received.
  // Counts payment once per transaction.
  static double calculateMoneyReceived(
    List<Map<String, dynamic>> sales,
  ) {
    final Map<String, double> transactions = {};

    for (final sale in sales) {
      final key = _transactionKey(sale);

      transactions.putIfAbsent(
        key,
        () =>
            (sale['amount_paid'] as num?)?.toDouble() ?? 0,
      );
    }

    return transactions.values.fold(
      0.0,
      (total, amount) => total + amount,
    );
  }

  // Calculate outstanding debt.
  // Counts each transaction once.
  static double calculateTotalDebt(
    List<Map<String, dynamic>> sales,
  ) {
    final Map<String, double> transactions = {};

    for (final sale in sales) {
      final key = _transactionKey(sale);

      transactions.putIfAbsent(
        key,
        () =>
            (sale['outstanding_balance'] as num?)?.toDouble() ?? 0,
      );
    }

    return transactions.values.fold(
      0.0,
      (total, amount) => total + amount,
    );
  }

  // Count unique transactions.
  static int countTransactions(
    List<Map<String, dynamic>> sales,
  ) {
    final Set<String> transactions = {};

    for (final sale in sales) {
      transactions.add(_transactionKey(sale));
    }

    return transactions.length;
  }

  // Count unique customers.
  static int countCustomers(
    List<Map<String, dynamic>> sales,
  ) {
    final Set<String> customers = {};

    for (final sale in sales) {
      final phone =
          sale['customer_phone']?.toString().trim() ?? '';

      final name =
          sale['customer_name']?.toString().trim() ?? '';

      final customerKey = phone.isNotEmpty
          ? phone.toLowerCase()
          : name.toLowerCase();

      if (customerKey.isNotEmpty) {
        customers.add(customerKey);
      }
    }

    return customers.length;
  }

  // Find best-selling products by quantity sold.
  static List<Map<String, dynamic>> getBestSellingProducts(
    List<Map<String, dynamic>> sales, {
    int limit = 5,
  }) {
    if (limit <= 0) return [];

    final Map<String, Map<String, dynamic>> products = {};

    for (final sale in sales) {
      final name =
          sale['item_name']?.toString().trim() ?? '';

      if (name.isEmpty) continue;

      final key = name.toLowerCase();

      final quantity =
          (sale['quantity'] as num?)?.toDouble() ?? 0;

      final revenue =
          (sale['total_amount'] as num?)?.toDouble() ?? 0;

      final product = products.putIfAbsent(
        key,
        () => {
          'name': name,
          'quantity': 0.0,
          'revenue': 0.0,
        },
      );

      product['quantity'] =
          (product['quantity'] as double) + quantity;

      product['revenue'] =
          (product['revenue'] as double) + revenue;
    }

    final result = products.values.toList()
      ..sort(
        (a, b) =>
            (b['quantity'] as double).compareTo(
              a['quantity'] as double,
            ),
      );

    return result.take(limit).toList();
  }
}
