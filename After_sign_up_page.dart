import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'business_profile_page.dart';
import 'dashboard_page.dart';

class AfterSignupChoicePage extends StatefulWidget {
  const AfterSignupChoicePage({super.key});

  @override
  State<AfterSignupChoicePage> createState() => _AfterSignupChoicePageState();
}

class _AfterSignupChoicePageState extends State<AfterSignupChoicePage> {
  bool _loading = false;

  Future<void> _continueAsUser() async {
    setState(() => _loading = true);
    final user = Supabase.instance.client.auth.currentUser;
    // Save say this person na USER, not business owner yet
    // We fit use this later to know wetin to show for Dashboard
    if (user != null) {
      try {
        await Supabase.instance.client.from('businesses').select().eq('owner_id', user.id).maybeSingle();
        // If e no get business, e be user. No need to create anything.
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  }

  void _createBusiness() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BusinessProfilePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EFFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Logo
              Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(child: Text('B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 8),
                  const Text('Bizpal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 32),

              const Text('Welcome to', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text('Bizpal 🎉', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('What do you want to do?', style: TextStyle(color: Colors.grey, fontSize: 16)),
              const SizedBox(height: 24),

              // OPTION 1 - CONTINUE AS USER
              GestureDetector(
                onTap: _loading ? null : _continueAsUser,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF7C3AED), width: 2)),
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 28, backgroundColor: Color(0xFFEDE9FE), child: Text('👤', style: TextStyle(fontSize: 26))),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Continue As User', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                            SizedBox(height: 4),
                            Text('I just want to use Bizpal to buy, browse and manage', style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF7C3AED)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // OPTION 2 - CREATE BUSINESS
              GestureDetector(
                onTap: _createBusiness,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 28, backgroundColor: Color(0xFFFFF7ED), child: Text('🏪', style: TextStyle(fontSize: 26))),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Create My Business', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                            SizedBox(height: 4),
                            Text('I want to sell, own a shop, school, POS or pharmacy', style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              const Center(
                child: Text('You fit change this later for Settings', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
