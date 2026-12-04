import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_screen.dart';

class BusinessProfilePage extends StatefulWidget {
  const BusinessProfilePage({super.key});

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  final _supabase = Supabase.instance.client;

  final _nameController = TextEditingController();
  final _shopController = TextEditingController();
  final _stateController = TextEditingController();
  final _lgaController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  static const String websiteUrl =
      'https://tubular-toffee-ecdd46.netlify.app';

  final List<String> types = ['Sales', 'School', 'POS', 'Pharmacy'];

  final Map<String, String> typeIcons = {
    'Sales': '🛒',
    'School': '🎓',
    'POS': '🧾',
    'Pharmacy': '💊',
  };

  String selectedType = 'Sales';
  String selectedCountry = 'Nigeria';

  bool isSaving = false;
  bool isLoading = true;

  String? businessLink;
  String? savedSlug;
  String liveSlugPreview = '';

  @override
  void initState() {
    super.initState();
    _shopController.addListener(_updateSlugPreview);
    loadExistingProfile();
  }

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

  void _updateSlugPreview() {
    if (!mounted) return;
    // If user never change shop name, keep real saved slug
    // If user change am, show new preview
    setState(() {
      liveSlugPreview = generateSlug(_shopController.text);
    });
  }

  String generateSlug(String shopName) {
    String slug = shopName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.isEmpty) slug = 'my-shop';
    return slug;
  }

  Future<void> loadExistingProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => isLoading = false);
      return;
    }
    try {
      final data = await _supabase
          .from('businesses')
          .select()
          .eq('owner_id', user.id)
          .maybeSingle();

      if (data != null && mounted) {
        setState(() {
          _nameController.text = data['owner_name'] ?? '';
          _shopController.text = data['name'] ?? '';
          _stateController.text = data['state'] ?? '';
          _lgaController.text = data['lga'] ?? '';
          _addressController.text = data['address'] ?? '';
          _phoneController.text = data['phone'] ?? '';

          final savedType = data['type'] as String?;
          selectedType = types.contains(savedType) ? savedType! : 'Sales';

          final savedCountry = data['country'] as String?;
          const countries = ['Nigeria', 'Ghana', 'Cameroon', 'Kenya'];
          selectedCountry =
              countries.contains(savedCountry) ? savedCountry! : 'Nigeria';

          // CORRECTED: Use real saved slug, not regenerated one
          if (data['slug'] != null) {
            savedSlug = data['slug'] as String;
            businessLink = '$websiteUrl/$savedSlug';
            liveSlugPreview = savedSlug!;
          } else {
            liveSlugPreview = generateSlug(_shopController.text);
          }
        });
      }
    } catch (error) {
      showMessage('Could not load business profile: $error');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<String> makeUniqueSlug(String baseSlug, String userId) async {
    String slug = baseSlug;
    int count = 1;
    while (true) {
      final existing = await _supabase
          .from('businesses')
          .select('id')
          .eq('slug', slug)
          .neq('owner_id', userId)
          .maybeSingle();
      if (existing == null) return slug;
      slug = '$baseSlug-$count';
      count++;
    }
  }

  Future<void> saveProfile() async {
    if (isSaving) return;
    final user = _supabase.auth.currentUser;
    if (user == null) {
      showMessage('Please log in first.');
      return;
    }

    final ownerName = _nameController.text.trim();
    final shopName = _shopController.text.trim();
    final phone = _phoneController.text.trim();

    if (ownerName.isEmpty || shopName.isEmpty || phone.isEmpty) {
      showMessage('Please enter your name, shop name and phone number.');
      return;
    }
    if (phone.length < 10) {
      showMessage('Please enter a valid phone number.');
      return;
    }

    setState(() => isSaving = true);
    try {
      final existing = await _supabase
          .from('businesses')
          .select('id, slug, name')
          .eq('owner_id', user.id)
          .maybeSingle();

      final baseSlug = generateSlug(shopName);
      String finalSlug;

      if (existing != null &&
          existing['name'] == shopName &&
          existing['slug'] != null) {
        finalSlug = existing['slug'] as String;
      } else {
        finalSlug = await makeUniqueSlug(baseSlug, user.id);
      }

      final profileData = {
        'owner_id': user.id,
        'owner_name': ownerName,
        'name': shopName,
        'slug': finalSlug,
        'type': selectedType,
        'phone': phone,
        'country': selectedCountry,
        'state': _stateController.text.trim(),
        'lga': _lgaController.text.trim(),
        'address': _addressController.text.trim(),
      };

      if (existing != null) {
        await _supabase
            .from('businesses')
            .update(profileData)
            .eq('owner_id', user.id);
      } else {
        await _supabase.from('businesses').insert(profileData);
      }

      if (!mounted) return;
      setState(() {
        savedSlug = finalSlug;
        businessLink = '$websiteUrl/$finalSlug';
        liveSlugPreview = finalSlug;
      });
      showMessage('Business profile saved successfully!');
    } on PostgrestException catch (error) {
      if (error.code == '23505') {
        showMessage('That shop link is already in use. Please try saving again.');
      } else {
        showMessage('Database error: ${error.message}');
      }
    } catch (error) {
      showMessage('Could not save profile: $error');
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Future<void> copyBusinessLink() async {
    if (businessLink == null) return;
    await Clipboard.setData(ClipboardData(text: businessLink!));
    showMessage('Business link copied. You can share it!');
  }

  // CORRECTED: Now e dey pass link to Dashboard
  void goToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(
          businessLink: businessLink,
          businessSlug: savedSlug,
        ),
      ),
    );
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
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
                      child: Text('B',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Bizpal',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const Spacer(),
                  const Text('Business Setup',
                      style: TextStyle(
                          color: Color(0xFF7C3AED),
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Create Your',
                  style:
                      TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text('Business Profile',
                  style:
                      TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text('Make your business look professional.',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFEDE9FE),
                      child: Text('🏪', style: TextStyle(fontSize: 22)),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shop Logo',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('Logo upload coming soon',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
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
                    _buildField('YOUR NAME', 'Enter your full name',
                        _nameController),
                    _buildField('SHOP NAME', 'Enter your business name',
                        _shopController),
                    if (_shopController.text.trim().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EFFC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Text('🔗 '),
                            Expanded(
                              child: Text(
                                '$websiteUrl/$liveSlugPreview',
                                style: const TextStyle(
                                    color: Color(0xFF7C3AED),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Text('BUSINESS TYPE',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: types.map((type) {
                        final selected = selectedType == type;
                        return ChoiceChip(
                          label: Text('${typeIcons[type]} $type'),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => selectedType = type),
                          selectedColor: const Color(0xFF7C3AED),
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedCountry,
                            decoration: _inputDecoration('COUNTRY'),
                            items: const [
                              'Nigeria',
                              'Ghana',
                              'Cameroon',
                              'Kenya',
                            ].map((country) {
                              return DropdownMenuItem(
                                value: country,
                                child: Text(country),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => selectedCountry = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _stateController,
                            decoration: _inputDecoration('STATE'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _lgaController,
                      decoration: _inputDecoration('LOCAL GOVERNMENT'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressController,
                      decoration: _inputDecoration('SHOP ADDRESS'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('PHONE NUMBER'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (businessLink != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('✅ Your Shop Link is Ready!',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                      const SizedBox(height: 8),
                      SelectableText(businessLink!,
                          style: const TextStyle(
                              color: Color(0xFF7C3AED),
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: copyBusinessLink,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor:
                                    const Color(0xFF7C3AED),
                              ),
                              child: const Text('Copy Link'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: goToDashboard,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF7C3AED),
                              ),
                              child: const Text('Go To Dashboard',
                                  style:
                                      TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white)
                      : Text(
                          businessLink == null
                              ? 'Save Profile - Get My Link'
                              : 'Update Profile',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              const Center(
                child: Text(
                    'Your business information is safe with Bizpal.',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
      String label, String hint, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey)),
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
        borderSide: const BorderSide(color: Color(0xFFEDE9FE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEDE9FE)),
      ),
    );
  }
}
