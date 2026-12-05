
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final ImagePicker _picker = ImagePicker();

  XFile? selectedImage;
  Uint8List? imageBytes;

  String? existingImagePath;
  String? existingImageUrl;

  bool isSaving = false;
  bool isLoading = true;

  String selectedType = 'Sales';
  String selectedCountry = 'Nigeria';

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
  void initState() {
    super.initState();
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

  // LOAD EXISTING PROFILE

  Future<void> loadExistingProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() => isLoading = false);
      }
      return;
    }

    try {
      final data = await _supabase
          .from('businesses')
          .select()
          .eq('owner_id', user.id)
          .maybeSingle();

      if (data != null) {
        _nameController.text = data['owner_name'] ?? '';
        _shopController.text = data['name'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _stateController.text = data['state'] ?? '';
        _lgaController.text = data['lga'] ?? '';
        _addressController.text = data['address'] ?? '';

        if (types.contains(data['type'])) {
          selectedType = data['type'];
        }

        if ([
          'Nigeria',
          'Ghana',
          'Cameroon',
          'Kenya',
        ].contains(data['country'])) {
          selectedCountry = data['country'];
        }

        existingImagePath = data['image_path'];

        if (existingImagePath != null &&
            existingImagePath!.isNotEmpty) {
          existingImageUrl = await _supabase.storage
              .from('business-photos')
              .createSignedUrl(existingImagePath!, 3600);
        }
      }
    } catch (error) {
      showMessage('Could not load profile: $error');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // PICK BUSINESS PHOTO

  Future<void> pickBusinessImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImage = image;
        imageBytes = bytes;
      });
    } catch (error) {
      showMessage('Could not select image: $error');
    }
  }

  // UPLOAD PHOTO

  Future<String?> uploadBusinessImage(String userId) async {
    if (selectedImage == null || imageBytes == null) {
      return existingImagePath;
    }

    final extension = selectedImage!.name.contains('.')
        ? selectedImage!.name.split('.').last.toLowerCase()
        : 'jpg';

    final filePath =
        '$userId/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _supabase.storage
        .from('business-photos')
        .uploadBinary(
          filePath,
          imageBytes!,
          fileOptions: FileOptions(
            contentType:
                selectedImage!.mimeType ?? 'image/jpeg',
          ),
        );

    return filePath;
  }

  // SAVE PROFILE

  Future<void> saveProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      showMessage('Please log in first.');
      return;
    }

    if (_nameController.text.trim().isEmpty ||
        _shopController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      showMessage(
        'Please enter your name, shop name and phone number.',
      );
      return;
    }

    setState(() => isSaving = true);

    String? newlyUploadedPath;

    try {
      final existing = await _supabase
          .from('businesses')
          .select('id, image_path')
          .eq('owner_id', user.id)
          .maybeSingle();

      final oldImagePath =
          existing?['image_path'] as String?;

      if (selectedImage != null) {
        newlyUploadedPath =
            await uploadBusinessImage(user.id);
      }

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
        'image_path': newlyUploadedPath ?? oldImagePath,
      };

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

      // Delete old photo after successful profile update.

      if (newlyUploadedPath != null &&
          oldImagePath != null &&
          oldImagePath != newlyUploadedPath) {
        try {
          await _supabase.storage
              .from('business-photos')
              .remove([oldImagePath]);
        } catch (_) {}
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Business profile saved successfully!',
          ),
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
      if (newlyUploadedPath != null) {
        try {
          await _supabase.storage
              .from('business-photos')
              .remove([newlyUploadedPath]);
        } catch (_) {}
      }

      showMessage('Could not save profile: $error');

    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // SHOW MESSAGE

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // BUSINESS PHOTO DISPLAY

  Widget buildPhotoCard() {
    Widget photo;

    if (imageBytes != null) {
      photo = Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        width: 64,
        height: 64,
      );
    } else if (existingImageUrl != null) {
      photo = Image.network(
        existingImageUrl!,
        fit: BoxFit.cover,
        width: 64,
        height: 64,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Text('🏪', style: TextStyle(fontSize: 28)),
          );
        },
      );
    } else {
      photo = const Center(
        child: Text('🏪', style: TextStyle(fontSize: 28)),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 64,
              height: 64,
              color: const Color(0xFFEDE9FE),
              child: photo,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Business Photo / Logo',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Upload or change your shop picture',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: isSaving ? null : pickBusinessImage,
            icon: const Icon(
              Icons.add_a_photo,
              color: Color(0xFF7C3AED),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF7C3AED),
          ),
        ),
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

              buildPhotoCard(),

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
                            decoration:
                                _inputDecoration('STATE'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _lgaController,
                      decoration:
                          _inputDecoration('LOCAL GOVERNMENT'),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _addressController,
                      decoration:
                          _inputDecoration('SHOP ADDRESS'),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration:
                          _inputDecoration('PHONE NUMBER'),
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
