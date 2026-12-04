import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  String userName = "Alex Morgan";
  double totalBalance = 250000;
  double todaySales = 45200;
  int totalSalesCount = 12;
  int totalCustomers = 8;

  final supabase = Supabase.instance.client;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();

  List<Map<String, dynamic>> salesList = [
    {"amount": 45200, "customer": "Today Sales", "time": "Today"},
  ];

  List<Map<String, dynamic>> chats = [
    {"name": "Amara Okafor", "msg": "Payment confirmed, thank you!", "time": "10:24", "letter": "A", "color": Colors.blue, "badge": "2", "online": true},
    {"name": "Chinedu Eze", "msg": "Please send my invoice...", "time": "09:12", "letter": "C", "color": Colors.pink, "badge": "", "online": false},
    {"name": "Fatima Bello", "msg": "When will my record arrive?", "time": "Yesterday", "letter": "F", "color": Colors.green, "badge": "1", "online": false},
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        userName = user.email?.split('@')[0] ?? "Alex Morgan";
        if (userName.isNotEmpty) userName = userName[0].toUpperCase() + userName.substring(1);
      });
    }
  }

  String get greeting {
    final hr = DateTime.now().hour;
    if (hr < 12) return "Good Morning 👋";
    if (hr < 17) return "Good Afternoon 👋";
    return "Good Evening 👋";
  }

  void _showRecordSaleDialog() {
    _amountController.clear();
    _customerController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Record Sale", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Amount e.g 5000", prefixText: "₦ ", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customerController,
              decoration: InputDecoration(labelText: "Customer name", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
            onPressed: () {
              final amt = double.tryParse(_amountController.text) ?? 0;
              if (amt <= 0) return;
              setState(() {
                totalBalance += amt;
                todaySales += amt;
                totalSalesCount++;
                salesList.insert(0, {"amount": amt, "customer": _customerController.text.isEmpty ? "Customer" : _customerController.text, "time": "Just now"});
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sale Recorded ✅")));
            },
            child: const Text("Save Sale Record", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: IndexedStack(
        index: _currentIndex,
        children: [_buildHomePage(), _buildSalesPage(), _buildSettingsPage(), _buildProfilePage()],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15)]),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
            BottomNavigationBarItem(icon: Icon(Icons.attach_money_rounded), label: 'Sales'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Settings'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  // ===== HOME - LIKE PICTURE =====
  Widget _buildHomePage() {
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 50),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(greeting, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              Row(children: [
                const Text("Hi, ", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED))),
              ]),
            ]),
            CircleAvatar(radius: 24, backgroundColor: const Color(0xFF2563EB), child: Text(userName.isNotEmpty ? userName[0].toUpperCase() : "A", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
          ]),
        ),
        const SizedBox(height: 16),
        // GRADIENT CARD
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFDB2777)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("Total Sales Balance", style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            Text("₦${totalBalance.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Row(children: [_miniStat("Sales Today", "₦${todaySales.toStringAsFixed(0)}"), const SizedBox(width: 10), _miniStat("Sales", "$totalSalesCount"), const SizedBox(width: 10), _miniStat("Customers", "$totalCustomers")]),
          ]),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            _quickAction("➕", "Record Sale", _showRecordSaleDialog),
            _quickAction("🧾", "Invoice", () => setState(() => _currentIndex = 1)),
            _quickAction("📊", "Report", () => setState(() => _currentIndex = 1)),
            _quickAction("👥", "Customers", () => setState(() => _currentIndex = 0)),
          ]),
        ),
        const SizedBox(height: 18),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Recent Chats", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text("See all", style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w600))])),
        const SizedBox(height: 8),
        ...chats.map((c) => _chatTile(c)).toList(),
      ]),
    );
  }

  Widget _miniStat(String label, String value) {
    return Expanded(child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)), Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15))]))); 
  }

  Widget _quickAction(String emoji, String label, VoidCallback onTap) {
    return Expanded(child: GestureDetector(onTap: onTap, child: Container(margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(children: [Text(emoji, style: const TextStyle(fontSize: 22)), const SizedBox(height: 4), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))]))));
  }

  Widget _chatTile(Map<String, dynamic> c) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        Stack(children: [
          CircleAvatar(radius: 26, backgroundColor: c['color'], child: Text(c['letter'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          if (c['online'] == true) Positioned(bottom: 0, right: 0, child: Container(width: 12, height: 12, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), Text(c['msg'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 13))])),
        Column(children: [Text(c['time'], style: const TextStyle(color: Colors.grey, fontSize: 11)), if ((c['badge'] as String).isNotEmpty) Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF2563EB), borderRadius: BorderRadius.circular(20)), child: Text(c['badge'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))]),
      ]),
    );
  }

  Widget _buildSalesPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 40),
        const Text("💰 Record Sales", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text("Total: ₦${totalBalance.toStringAsFixed(0)} • Sales Recorded: $totalSalesCount", style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), onPressed: _showRecordSaleDialog, child: const Text("+ Record New Sale", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)))),
        const SizedBox(height: 16),
        ...salesList.map((s) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s['customer'], style: const TextStyle(fontWeight: FontWeight.bold)), Text(s['time'], style: const TextStyle(color: Colors.grey, fontSize: 12))]), Text("₦${s['amount']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB), fontSize: 16))]))).toList(),
      ]),
    );
  }

  Widget _buildSettingsPage() {
    return SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 40),
      const Text("⚙️ Settings", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [const TextField(decoration: InputDecoration(labelText: "Business Name", border: OutlineInputBorder())), const SizedBox(height: 12), const TextField(decoration: InputDecoration(labelText: "Phone +234...", border: OutlineInputBorder())), const SizedBox(height: 12), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Settings saved ✅"))), child: const Text("Save Settings")))])),
    ]));
  }

  Widget _buildProfilePage() {
    return SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
      const SizedBox(height: 40),
      CircleAvatar(radius: 40, backgroundColor: const Color(0xFF2563EB), child: Text(userName.isNotEmpty ? userName[0].toUpperCase() : "A", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold))),
      const SizedBox(height: 12),
      Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text(supabase.auth.currentUser?.email ?? "", style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () async => await supabase.auth.signOut(), child: const Text("Logout", style: TextStyle(color: Colors.white)))),
    ]));
  }
}
