
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Change this import to your actual dashboard file.
import 'dashboard_page.dart';

class BusinessProfilePage extends StatefulWidget {
  const BusinessProfilePage({super.key});

  @override
  State<BusinessProfilePage> createState() =>
      _BusinessProfilePageState();
}

class _BusinessProfilePageState
    extends State<BusinessProfilePage> {

  final _nameController = TextEditingController();
  final _shopController = TextEditingController();
  final _stateController = TextEditingController();
  final _lgaController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  final _supabase = Supabase.instance.client;

  String selectedType = 'Sales';
  String selectedCountry = 'Nigeria';

  bool isSaving = false;

  final List<String> types = [
    'Sales',
    'School',
    'POS',
    'Pharmacy',
  ];

  final Map<String, String> typeIcons = {
    'Sales': '🛒',
    'School': '🎓',
    'POS': '🧾',
    'Pharmacy': '💊',
  };

  @override
  void dispose() {
    _nameController.dispose();
    _shopController.dispose();
    _stateController.dispose();
    _lgaController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      showMessage('Please log in first.');
      return;
    }

    if (_nameController.text.trim().isEmpty ||
        _shopController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      showMessage('Please fill in your name, shop name and phone number.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final profileData = {
        'owner_id': user.id,
        'owner_name': _nameController.text.trim(),
        'name': _shopController.text.trim(),
        'type': selectedType,
        'phone': _phoneController.text.trim(),
        'country': selectedCountry,
        'state': _stateController.text.trim(),
        'lga': _lgaController.text.trim(),
        'address': _addressController.text.trim(),
      };

      final existing = await _supabase
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .maybeSingle();

      if (existing != null) {
        await _supabase
            .from('businesses')
            .update(profileData)
            .eq('owner_id', user.id);
      } else {
        await _supabase
            .from('businesses')
            .insert(profileData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Business profile saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardPage(),
        ),
      );

    } catch (error) {
      showMessage('Could not save profile: $error');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EFFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'B',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Bizpal',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Step 1 of 2',
                      style: TextStyle(
                        color: Color(0xFF7C3AED),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'Create Your',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Text(
                'Business Profile',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Make your shop look professional',
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFEDE9FE),
                      child: Text(
                        '🏪',
                        style: TextStyle(fontSize: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shop Logo',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Logo upload coming soon',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _buildField(
                      'YOUR NAME',
                      'Enter your full name',
                      _nameController,
                    ),

                    _buildField(
                      'SHOP NAME',
                      'Enter your business name',
                      _shopController,
                    ),

                    const Text(
                      'BUSINESS TYPE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      children: types.map((type) {
                        final isSelected =
                            selectedType == type;

                        return ChoiceChip(
                          label: Text(
                            '${typeIcons[type]} $type',
                          ),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              selectedType = type;
                            });
                          },
                          selectedColor:
                              const Color(0xFF7C3AED),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedCountry,
                            decoration:
                                _inputDecoration('COUNTRY'),
                            items: [
                              'Nigeria',
                              'Ghana',
                              'Cameroon',
                              'Kenya',
                            ].map((e) {
                              return DropdownMenuItem(
                                value: e,
                                child: Text(e),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() {
                                  selectedCountry = v;
                                });
                              }
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: TextField(
                            controller: _stateController,
                            decoration: _inputDecoration(
                              'STATE',
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _lgaController,
                      decoration: _inputDecoration(
                        'LOCAL GOVERNMENT',
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _addressController,
                      decoration: _inputDecoration(
                        'SHOP ADDRESS',
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        'PHONE NUMBER',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: isSaving ? null : saveProfile,
                  child: isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Save Profile → Go To Dashboard',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  'Your business information is safe with Bizpal',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: _inputDecoration(hint),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF9F7FF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFEDE9FE),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFEDE9FE),
        ),
      ),
    );
  }
}
