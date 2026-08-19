import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieChatView extends StatefulWidget {

  const BestieChatView({
    Key? key}) : super(key: key);

  @override
  State<BestieChatView> createState() => _BestieChatViewState();
}

class _BestieChatViewState extends State<BestieChatView> {
  final List<Map<String, dynamic>> _messages = [
    {"sender": "Nancy", "text": "Girls!! Found this skincare cream 😍", "isMe": false, "time": "12:30 PM", "product": "Centella Moisturizer"},
    {"sender": "Nithin", "text": "Wait, let's sync up for dinner. Where should we go?", "isMe": true, "time": "12:35 PM"},
    {
      "sender": "John",
      "isMe": false,
      "time": "12:38 PM",
      "poll": {
        "question": "Where should we go tonight?",
        "options": [
          {"text": "🌸 Aesthetic Cafe", "votes": 4, "votedBy": ["Nancy", "Ashley", "Sara", "Nithin"]},
          {"text": "🏖️ Sunny Beach", "votes": 1, "votedBy": ["John"]},
          {"text": "🛍️ Mall Foodcourt", "votes": 0, "votedBy": []}
        ]
      }
    }
  ];

  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Poll Form State
  bool _creatingPoll = false;
  final TextEditingController _pollQuestionController = TextEditingController();
  final List<TextEditingController> _pollOptionControllers = [
    TextEditingController(text: "🌸 Aesthetic Cafe"),
    TextEditingController(text: "🏖️ Sunny Beach"),
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    if (_creatingPoll) {
      return _buildPollCreationView();
    }

    return Column(
      children: [
        // Pinned messages bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFFFFE4EC).withOpacity(0.5),
          child: Row(
            children: const [
              Icon(Icons.pin_drop_rounded, size: 16, color: BloomColors.primary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Pinned: RSVP to Movie Night by Friday night!",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BloomColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // Chat messages list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, idx) {
              final msg = _messages[idx];
              if (msg.containsKey("poll")) {
                return _buildPollMessage(msg);
              }
              return _buildTextMessage(msg);
            },
          ),
        ),

        // Bottom input bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFF0E0DA)),
          ),
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.poll_rounded, color: BloomColors.primary),
                  onPressed: () => setState(() => _creatingPoll = true),
                ),
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: InputDecoration(
                      hintText: "Type message...",
                      filled: true,
                      fillColor: const Color(0xFFFFF0E6).withOpacity(0.3),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: BloomColors.primary),
                  onPressed: () {
                    final text = _msgController.text.trim();
                    if (text.isNotEmpty) {
                      setState(() {
                        _messages.add({"sender": "Nithin", "text": text, "isMe": true, "time": "Now"});
                        _msgController.clear();
                      });
                      Future.delayed(const Duration(milliseconds: 100), () {
                        _scrollController.animateTo(
                          _scrollController.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                        );
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextMessage(Map<String, dynamic> msg) {
    final isMe = msg["isMe"] == true;
    final alignment = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bg = isMe ? BloomColors.primary : const Color(0xFFFFF0E6);
    final textStyle = TextStyle(color: isMe ? Colors.white : const Color(0xFF2D1B14), fontSize: 14);

    return Column(
      crossAxisAlignment: alignment,
      children: [
        if (!isMe)
          Text(msg["sender"], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFA89B94))),
        Container(
          margin: const EdgeInsets.only(top: 4, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16).copyWith(
              topLeft: isMe ? const Radius.circular(16) : Radius.zero,
              topRight: isMe ? Radius.zero : const Radius.circular(16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(msg["text"], style: textStyle),
              if (msg.containsKey("product")) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(msg["product"], style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPollMessage(Map<String, dynamic> msg) {
    final poll = msg["poll"];
    final options = poll["options"] as List;
    final totalVotes = options.fold<int>(0, (sum, item) => sum + (item["votes"] as int));

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E0DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.poll_rounded, color: BloomColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(msg["sender"], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFA89B94))),
            ],
          ),
          const SizedBox(height: 8),
          Text(poll["question"], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
          const SizedBox(height: 12),

          ...options.map((opt) {
            final votes = opt["votes"] as int;
            final pct = totalVotes == 0 ? 0.0 : votes / totalVotes;
            final isVoted = opt["votedBy"].contains("Nithin");

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isVoted) {
                    opt["votedBy"].remove("Nithin");
                    opt["votes"]--;
                  } else {
                    opt["votedBy"].add("Nithin");
                    opt["votes"]++;
                  }
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isVoted ? const Color(0xFFFFE4EC) : const Color(0xFFFFF0E6).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isVoted ? BloomColors.primary : const Color(0xFFF0E0DA)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(opt["text"], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Row(
                      children: [
                        Text("$votes votes", style: const TextStyle(fontSize: 11, color: Color(0xFFA89B94))),
                        const SizedBox(width: 6),
                        Text("${(pct * 100).toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BloomColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildPollCreationView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _creatingPoll = false),
              ),
              const SizedBox(width: 8),
              const Text("Create Poll", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
            ],
          ),
          const SizedBox(height: 24),

          // Question
          const Text("Question", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14))),
          const SizedBox(height: 8),
          TextField(
            controller: _pollQuestionController,
            decoration: InputDecoration(
              hintText: "e.g. Where should we go tonight?",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),

          // Options
          const Text("Options", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14))),
          const SizedBox(height: 8),
          ..._pollOptionControllers.asMap().entries.map((entry) {
            final idx = entry.key;
            final ctrl = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: InputDecoration(
                        hintText: "Option ${idx + 1}",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  if (_pollOptionControllers.length > 2)
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _pollOptionControllers.removeAt(idx);
                        });
                      },
                    ),
                ],
              ),
            );
          }).toList(),
          const SizedBox(height: 10),

          TextButton.icon(
            onPressed: () {
              setState(() {
                _pollOptionControllers.add(TextEditingController());
              });
            },
            icon: const Icon(Icons.add, color: BloomColors.primary),
            label: const Text("Add Option", style: TextStyle(color: BloomColors.primary, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: () {
              final q = _pollQuestionController.text.trim();
              if (q.isNotEmpty) {
                final List<Map<String, dynamic>> options = _pollOptionControllers
                    .where((c) => c.text.trim().isNotEmpty)
                    .map((c) => {"text": c.text.trim(), "votes": 0, "votedBy": []})
                    .toList();
                setState(() {
                  _messages.add({
                    "sender": "Nithin",
                    "time": "Now",
                    "poll": {"question": q, "options": options}
                  });
                  _creatingPoll = false;
                  _pollQuestionController.clear();
                  _pollOptionControllers[0].text = "🌸 Aesthetic Cafe";
                  _pollOptionControllers[1].text = "🏖️ Sunny Beach";
                  while (_pollOptionControllers.length > 2) {
                    _pollOptionControllers.removeLast();
                  }
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: const Text("Create Poll", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
