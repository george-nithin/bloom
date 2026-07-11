import os

code = """import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/bloom_state.dart';
import '../models/pregnancy_models.dart';
import 'pregnancy_session_details_screen.dart';

class AllPregnancySessionsScreen extends StatefulWidget {
  final BloomState state;
  const AllPregnancySessionsScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<AllPregnancySessionsScreen> createState() => _AllPregnancySessionsScreenState();
}

class _AllPregnancySessionsScreenState extends State<AllPregnancySessionsScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    // Get unique categories
    final Set<String> categoriesSet = {'All', 'Saved'};
    for (var session in widget.state.pregnancySessions) {
      if (session.category != null && session.category!.isNotEmpty) {
        categoriesSet.add(session.category!);
      }
    }
    final categories = categoriesSet.toList();

    // Filter sessions
    List<PregnancySession> filteredSessions = widget.state.pregnancySessions.where((session) {
      // 1. Search filter
      final matchesSearch = session.title.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                            (session.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      if (!matchesSearch) return false;

      // 2. Category filter
      if (_selectedCategory == 'Saved') {
        return widget.state.savedSessionIds.contains(session.id);
      } else if (_selectedCategory != 'All') {
        return session.category == _selectedCategory;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0E6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Pregnancy Knowledge",
          style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search topics...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          
          // Categories
          Container(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedCategory = cat);
                    },
                    selectedColor: const Color(0xFFFF7E98),
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 10),

          // List
          Expanded(
            child: filteredSessions.isEmpty
                ? Center(
                    child: Text(
                      "No topics found.",
                      style: GoogleFonts.outfit(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: filteredSessions.length,
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
                      final isSaved = widget.state.savedSessionIds.contains(session.id);
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFB07FD4).withOpacity(0.2),
                            child: const Icon(Icons.book, color: Color(0xFFB07FD4)),
                          ),
                          title: Text(
                            session.title, 
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)
                          ),
                          subtitle: session.category != null 
                              ? Text(session.category!, style: GoogleFonts.outfit(color: Colors.grey[600]))
                              : null,
                          trailing: IconButton(
                            icon: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: isSaved ? const Color(0xFFFF7E98) : Colors.grey,
                            ),
                            onPressed: () {
                              widget.state.toggleSaveSession(session.id);
                              // Local state update not strictly necessary if state triggers rebuild,
                              // but good for immediate UI feedback if Provider/Consumer isn't rebuilding this widget directly.
                              setState(() {}); 
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PregnancySessionDetailsScreen(
                                  state: widget.state,
                                  session: session,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
"""

with open("lib/screens/all_pregnancy_sessions_screen.dart", "w") as f:
    f.write(code)

print("Screen created successfully.")
