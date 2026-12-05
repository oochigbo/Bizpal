
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'business_profile_page.dart';
import 'dashboard_page.dart';

class AfterSignupChoicePage extends StatefulWidget {
  const AfterSignupChoicePage({super.key});

  @override
  State<AfterSignupChoicePage> createState() =>
      _AfterSignupChoicePageState();
}

class _AfterSignupChoicePageState
    extends State<AfterSignupChoicePage> {
  bool _loading = false;

  final supabase = Supabase.instance.client;

  // CONTINUE AS NORMAL USER
  Future<void> _continueAsUser() async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      // Save the user's account preference
      await supabase.auth.updateUser(
        UserAttributes(
          data: {
            'account_type': 'user',
          },
        ),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardPage(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // CREATE BUSINESS
  void _createBusiness() {
    if (_loading) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BusinessProfilePage(),
      ),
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

              // BIZPAL LOGO
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,

                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: const Center(
                      child: Text(
                        'B',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  const Text(
                    'Bizpal',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // WELCOME MESSAGE
              const Text(
                'Welcome to',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Text(
                'Bizpal 🎉',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7C3AED),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'What do you want to do?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              // OPTION 1: NORMAL USER
              GestureDetector(
                onTap: _loading ? null : _continueAsUser,

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF7C3AED),
                      width: 2,
                    ),
                  ),

                  child: Row(
                    children: [

                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xFFEDE9FE),
                        child: Text(
                          '👤',
                          style: TextStyle(fontSize: 26),
                        ),
                      ),

                      const SizedBox(width: 15),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              'Continue As User',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'I want to use Bizpal to buy, browse and manage.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_loading)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF7C3AED),
                          ),
                        )
                      else
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Color(0xFF7C3AED),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // OPTION 2: BUSINESS OWNER
              GestureDetector(
                onTap: _loading ? null : _createBusiness,

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: Row(
                    children: [

                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xFFFFF7ED),
                        child: Text(
                          '🏪',
                          style: TextStyle(fontSize: 26),
                        ),
                      ),

                      const SizedBox(width: 15),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              'Create My Business',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'I want to sell, own a shop, school, POS or pharmacy.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              const Center(
                child: Text(
                  'You can change this later in Settings.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
