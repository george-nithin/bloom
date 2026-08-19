import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieShoppingView extends StatefulWidget {

  const BestieShoppingView({
    Key? key}) : super(key: key);

  @override
  State<BestieShoppingView> createState() => _BestieShoppingViewState();
}

class _BestieShoppingViewState extends State<BestieShoppingView> {
  final List<Map<String, dynamic>> _items = [
    {"id": "1", "name": "Milk (2 Liters)", "assignedTo": "Nancy", "completed": false},
    {"id": "2", "name": "Flowers for Outing", "assignedTo": "Nithin", "completed": true},
    {"id": "3", "name": "Cake (Chocolate)", "assignedTo": "Ashley", "completed": false},
    {"id": "4", "name": "Gift for Birthday", "assignedTo": "Sara", "completed": false},
  ];

  final _itemController = TextEditingController();
  String _selectedAssignee = "Nithin";
  final List<String> _members = ["Nithin", "Nancy", "Ashley", "Sara", "John"];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            "SHARED SHOPPING LIST",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),

          // Add Item form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF0E0DA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _itemController,
                  decoration: const InputDecoration(
                    hintText: "Add item e.g. Milk...",
                    border: InputBorder.none,
                  ),
                ),
                const Divider(height: 20, color: Color(0xFFF0E0DA)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 18, color: Color(0xFFA89B94)),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _selectedAssignee,
                          underline: const SizedBox(),
                          items: _members.map((m) {
                            return DropdownMenuItem(value: m, child: Text("Assign: $m", style: const TextStyle(fontSize: 13, color: Color(0xFF2D1B14))));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedAssignee = val);
                          },
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final text = _itemController.text.trim();
                        if (text.isNotEmpty) {
                          setState(() {
                            _items.add({
                              "id": DateTime.now().millisecondsSinceEpoch.toString(),
                              "name": text,
                              "assignedTo": _selectedAssignee,
                              "completed": false});
                            _itemController.clear();
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BloomColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text("Add", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Items Roster
          const Text("Items Roster", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D1B14))),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            itemBuilder: (context, idx) {
              final item = _items[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        item["completed"] ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: item["completed"] ? const Color(0xFF6BCB9B) : Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          item["completed"] = !item["completed"];
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["name"],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              decoration: item["completed"] ? TextDecoration.lineThrough : null,
                              color: item["completed"] ? Colors.grey : const Color(0xFF2D1B14),
                            ),
                          ),
                          Text(
                            "Assigned to: ${item["assignedTo"]}",
                            style: const TextStyle(fontSize: 11, color: Color(0xFFA89B94)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 18),
                      onPressed: () {
                        setState(() {
                          _items.removeAt(idx);
                        });
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
