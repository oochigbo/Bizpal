import 'package:flutter/material.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});
  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  String search = "";

  List<Map<String, dynamic>> allChats = [
    {"name": "Amara Okafor", "msg": "Payment confirmed, thank you! ✅", "time": "10:24", "letter": "A", "color": Colors.blue, "unread": 2, "online": true},
    {"name": "Chinedu Eze", "msg": "Please send my invoice...", "time": "09:12", "letter": "C", "color": Colors.pink, "unread": 0, "online": false},
    {"name": "Fatima Bello", "msg": "I go pay tomorrow morning", "time": "Yesterday", "letter": "F", "color": Colors.green, "unread": 1, "online": true},
    {"name": "Mama Nkechi Shop", "msg": "You don record my sale?", "time": "Yesterday", "letter": "M", "color": Colors.orange, "unread": 0, "online": false},
    {"name": "Tunde Bakare", "msg": "Thanks boss 🙏", "time": "Mon", "letter": "T", "color": Colors.purple, "unread": 0, "online": false},
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = allChats.where((c) => c['name'].toString().toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      // TOP BAR LIKE WHATSAPP
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        elevation: 0,
        title: const Text("BizPal Chats", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.camera_alt, color: Colors.white)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.white)),
        ],
      ),
      body: Column(
        children: [
          // SEARCH BOX LIKE WHATSAPP
          Container(
            color: const Color(0xFF075E54),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
              child: TextField(
                onChanged: (v) => setState(() => search = v),
                decoration: const InputDecoration(
                  hintText: "Search or start new chat",
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          // FILTER TABS LIKE WHATSAPP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(children: [
              _filterChip("All", true),
              _filterChip("Unread", false),
              _filterChip("Customers", false),
            ]),
          ),
          const Divider(height: 1),
          // CHAT LIST LIKE WHATSAPP
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text("No chats found.\nTap + to start new chat", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final c = filtered[i];
                      return ListTile(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatDetailPage(name: c['name'], color: c['color'], letter: c['letter'], online: c['online']))),
                        leading: Stack(children: [
                          CircleAvatar(radius: 26, backgroundColor: c['color'], child: Text(c['letter'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                          if (c['online'] == true) Positioned(bottom: 0, right: 0, child: Container(width: 13, height: 13, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
                        ]),
                        title: Text(c['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(c['msg'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey)),
                        trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(c['time'], style: TextStyle(color: c['unread'] > 0 ? Colors.green : Colors.grey, fontSize: 12)),
                          if (c['unread'] > 0) Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: Text("${c['unread']}", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                        ]),
                      );
                    },
                  ),
          ),
        ],
      ),
      // NEW CHAT BUTTON LIKE WHATSAPP
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF25D366),
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pick customer to chat"))),
        child: const Icon(Icons.chat, color: Colors.white),
      ),
    );
  }

  Widget _filterChip(String label, bool active) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: active ? const Color(0xFFE7F8EC) : Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: active ? Colors.green : Colors.grey.shade700, fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }
}

// ===== CHAT DETAIL - INSIDE CHAT LIKE WHATSAPP =====
class ChatDetailPage extends StatefulWidget {
  final String name; final Color color; final String letter; final bool online;
  const ChatDetailPage({super.key, required this.name, required this.color, required this.letter, required this.online});
  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _msgController = TextEditingController();
  List<Map<String, dynamic>> messages = [
    {"text": "Hello, good morning!", "me": false, "time": "10:20"},
    {"text": "Good morning, you don pay?", "me": true, "time": "10:22"},
    {"text": "Yes, I don send am ✅", "me": false, "time": "10:24"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        title: Row(children: [
          CircleAvatar(backgroundColor: widget.color, child: Text(widget.letter, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(widget.online ? "Online" : "Last seen today", style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ]),
        ]),
        actions: const [Icon(Icons.videocam, color: Colors.white), SizedBox(width: 12), Icon(Icons.call, color: Colors.white), SizedBox(width: 12), Icon(Icons.more_vert, color: Colors.white), SizedBox(width: 6)],
      ),
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFFECE5DD)),
        child: Column(children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (ctx, i) {
                final m = messages[i];
                final isMe = m['me'] == true;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(color: isMe ? const Color(0xFFDCF8C6) : Colors.white, borderRadius: BorderRadius.circular(10)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(m['text'], style: const TextStyle(fontSize: 15)),
                      Text(m['time'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ]),
                  ),
                );
              },
            ),
          ),
          // MESSAGE INPUT BOX LIKE WHATSAPP
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(25)),
                  child: Row(children: [
                    const Icon(Icons.emoji_emotions_outlined, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _msgController, decoration: const InputDecoration(hintText: "Message", border: InputBorder.none))),
                    const Icon(Icons.attach_file, color: Colors.grey),
                    const SizedBox(width: 8),
                    const Icon(Icons.camera_alt, color: Colors.grey),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: const Color(0xFF25D366),
                child: IconButton(
                  onPressed: () {
                    if (_msgController.text.trim().isEmpty) return;
                    setState(() {
                      messages.add({"text": _msgController.text, "me": true, "time": "Now"});
                      _msgController.clear();
                    });
                  },
                  icon: const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
