import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RecordSaleScreen extends StatefulWidget {
  const RecordSaleScreen({super.key});

  @override
  State<RecordSaleScreen> createState() => _RecordSaleScreenState();
}

class _RecordSaleScreenState extends State<RecordSaleScreen> {
  // OFFICIAL BIZPAL COLOURS
  static const Color primaryPurple = Color(0xFF6500E8);
  static const Color deepPurple = Color(0xFF20006B);
  static const Color background = Color(0xFFF7F5FF);
  static const Color white = Color(0xFFFFFFFF);

  final _formKey = GlobalKey<FormState>();

  final customerNameController = TextEditingController();
  final customerPhoneController = TextEditingController();
  final amountPaidController = TextEditingController();

  final List<SaleItemInput> items = [SaleItemInput()];

  String paymentMethod = 'Cash';
  String paymentStatus = 'Partially Paid';

  double get grandTotal {
    return items.fold(0, (sum, item) => sum + item.total);
  }

  double get amountPaid {
    if (paymentStatus == 'Paid') return grandTotal;
    if (paymentStatus == 'Credit') return 0;
    return double.tryParse(amountPaidController.text) ?? 0;
  }

  double get outstandingBalance {
    final balance = grandTotal - amountPaid;
    return balance < 0 ? 0 : balance;
  }

  String money(double value) {
    return '₦${value.toStringAsFixed(2)}';
  }

  void refreshTotals() {
    setState(() {
      if (paymentStatus == 'Paid') {
        amountPaidController.text = grandTotal.toStringAsFixed(2);
      }
    });
  }

  void addItem() {
    setState(() {
      items.add(SaleItemInput());
      if (paymentStatus == 'Paid') {
        amountPaidController.text = grandTotal.toStringAsFixed(2);
      }
    });
  }

  void removeItem(int index) {
    if (items.length == 1) return;

    setState(() {
      items[index].dispose();
      items.removeAt(index);

      if (paymentStatus == 'Paid') {
        amountPaidController.text = grandTotal.toStringAsFixed(2);
      }
    });
  }

  void changePaymentStatus(String? value) {
    if (value == null) return;

    setState(() {
      paymentStatus = value;

      if (paymentStatus == 'Paid') {
        amountPaidController.text = grandTotal.toStringAsFixed(2);
      } else if (paymentStatus == 'Credit') {
        amountPaidController.text = '0';
      } else {
        amountPaidController.clear();
      }
    });
  }

  InputDecoration inputDecoration(
    String label, {
    String? hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: white,
      labelStyle: const TextStyle(color: deepPurple),
      hintStyle: const TextStyle(color: primaryPurple),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: primaryPurple.withValues(alpha: 0.25),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: primaryPurple.withValues(alpha: 0.25),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryPurple,
          width: 2,
        ),
      ),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryPurple, size: 23),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: deepPurple,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget buildCustomerSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Customer Information', Icons.person_outline),
          const SizedBox(height: 18),
          TextFormField(
            controller: customerNameController,
            decoration: inputDecoration(
              'Customer Name',
              hint: 'Enter customer name',
              prefixIcon: const Icon(
                Icons.person,
                color: primaryPurple,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter customer name';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: customerPhoneController,
            keyboardType: TextInputType.phone,
            decoration: inputDecoration(
              'Phone Number (Optional)',
              hint: 'Enter phone number',
              prefixIcon: const Icon(
                Icons.phone,
                color: primaryPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildItemsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Products Purchased', Icons.shopping_basket_outlined),
          const SizedBox(height: 6),
          const Text(
            'Add all the products this customer buys in one sale.',
            style: TextStyle(color: deepPurple, fontSize: 12),
          ),
          const SizedBox(height: 16),
          ...List.generate(items.length, (index) {
            final item = items[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: primaryPurple.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Item ${index + 1}',
                        style: const TextStyle(
                          color: deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (items.length > 1)
                        IconButton(
                          onPressed: () => removeItem(index),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: primaryPurple,
                          ),
                          tooltip: 'Remove item',
                        ),
                    ],
                  ),
                  TextFormField(
                    controller: item.productNameController,
                    decoration: inputDecoration(
                      'Product Name',
                      hint: 'e.g. Rice, Beans, Baby products',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter product name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: item.quantityController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,3}'),
                            ),
                          ],
                          decoration: inputDecoration(
                            'Quantity',
                            hint: 'e.g. 5',
                          ),
                          onChanged: (_) => refreshTotals(),
                          validator: (value) {
                            final quantity = double.tryParse(value ?? '');
                            if (quantity == null || quantity <= 0) {
                              return 'Enter valid quantity';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: item.unitPriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          decoration: inputDecoration(
                            'Unit Price (₦)',
                            hint: 'e.g. 80000',
                          ),
                          onChanged: (_) => refreshTotals(),
                          validator: (value) {
                            final price = double.tryParse(value ?? '');
                            if (price == null || price <= 0) {
                              return 'Enter valid price';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Item Total:',
                        style: TextStyle(
                          color: deepPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        money(item.total),
                        style: const TextStyle(
                          color: primaryPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: addItem,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Add Another Item'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryPurple,
                side: const BorderSide(color: primaryPurple),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPaymentSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Payment Information', Icons.account_balance_wallet),
          const SizedBox(height: 18),
          const Text(
            'Payment Method',
            style: TextStyle(
              color: deepPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: paymentMethod,
            decoration: inputDecoration('Select Payment Method'),
            dropdownColor: white,
            items: const [
              DropdownMenuItem(value: 'Cash', child: Text('Cash')),
              DropdownMenuItem(value: 'Transfer', child: Text('Transfer')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => paymentMethod = value);
              }
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Payment Status',
            style: TextStyle(
              color: deepPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: paymentStatus,
            decoration: inputDecoration('Select Payment Status'),
            dropdownColor: white,
            items: const [
              DropdownMenuItem(value: 'Paid', child: Text('Paid')),
              DropdownMenuItem(
                value: 'Partially Paid',
                child: Text('Partially Paid'),
              ),
              DropdownMenuItem(value: 'Credit', child: Text('Credit')),
            ],
            onChanged: changePaymentStatus,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: amountPaidController,
            enabled: paymentStatus == 'Partially Paid',
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d*\.?\d{0,2}'),
              ),
            ],
            decoration: inputDecoration(
              'Amount Paid (₦)',
              hint: 'Enter amount received',
              prefixIcon: const Icon(
                Icons.payments_outlined,
                color: primaryPurple,
              ),
            ).copyWith(
              helperText: paymentStatus == 'Paid'
                  ? 'Full payment is automatically calculated.'
                  : paymentStatus == 'Credit'
                      ? 'No payment received yet.'
                      : 'Enter the amount received from the customer.',
            ),
            onChanged: (_) => setState(() {}),
            validator: (value) {
              if (paymentStatus != 'Partially Paid') return null;

              final paid = double.tryParse(value ?? '');

              if (paid == null || paid <= 0) {
                return 'Enter the amount received';
              }

              if (paid >= grandTotal) {
                return 'For full payment, select Paid';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget buildSummarySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryPurple, deepPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'SALE SUMMARY',
            style: TextStyle(
              color: white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 18),
          summaryRow('Number of Items', '${items.length}'),
          summaryRow('Total Sales', money(grandTotal)),
          summaryRow('Amount Received', money(amountPaid)),
          const Divider(color: white),
          summaryRow(
            'Outstanding Balance',
            money(outstandingBalance),
            bold: true,
          ),
          const SizedBox(height: 8),
          Text(
            paymentStatus,
            style: const TextStyle(
              color: white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: white,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: white,
              fontWeight: FontWeight.bold,
              fontSize: bold ? 17 : 14,
            ),
          ),
        ],
      ),
    );
  }

  void saveSale() {
    if (!_formKey.currentState!.validate()) return;

    if (items.isEmpty || grandTotal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one valid item.')),
      );
      return;
    }

    final saleData = {
      'customer_name': customerNameController.text.trim(),
      'customer_phone': customerPhoneController.text.trim(),
      'items': items.map((item) {
        return {
          'product_name': item.productNameController.text.trim(),
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'total': item.total,
        };
      }).toList(),
      'total_amount': grandTotal,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'amount_paid': amountPaid,
      'outstanding_balance': outstandingBalance,
      'sold_at': DateTime.now().toIso8601String(),
    };

    Navigator.pop(context, saleData);
  }

  @override
  void dispose() {
    customerNameController.dispose();
    customerPhoneController.dispose();
    amountPaidController.dispose();

    for (final item in items) {
      item.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Record Sale',
          style: TextStyle(
            color: white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF7200F5),
                Color(0xFF4100B8),
                Color(0xFF18005A),
              ],
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            buildCustomerSection(),
            const SizedBox(height: 16),
            buildItemsSection(),
            const SizedBox(height: 16),
            buildPaymentSection(),
            const SizedBox(height: 16),
            buildSummarySection(),
            const SizedBox(height: 24),
            SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                onPressed: saveSale,
                icon: const Icon(Icons.save_outlined, color: white),
                label: const Text(
                  'Save Sale',
                  style: TextStyle(
                    color: white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class SaleItemInput {
  final productNameController = TextEditingController();
  final quantityController = TextEditingController();
  final unitPriceController = TextEditingController();

  double get quantity => double.tryParse(quantityController.text) ?? 0;

  double get unitPrice => double.tryParse(unitPriceController.text) ?? 0;

  double get total => quantity * unitPrice;

  void dispose() {
    productNameController.dispose();
    quantityController.dispose();
    unitPriceController.dispose();
  }
}
