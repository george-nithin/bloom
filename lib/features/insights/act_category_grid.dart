import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryGridScreen<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index, List<T> currentList) itemBuilder;
  final String Function(T item) searchMatcher;
  final bool isGrid;

  const CategoryGridScreen({
    Key? key,
    required this.title,
    required this.items,
    required this.itemBuilder,
    required this.searchMatcher,
    this.isGrid = true,
  }) : super(key: key);

  @override
  State<CategoryGridScreen<T>> createState() => _CategoryGridScreenState<T>();
}

class _CategoryGridScreenState<T> extends State<CategoryGridScreen<T>> {
  int _currentPage = 1;
  final int _itemsPerPage = 15;
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  List<T> get _filteredItems {
    if (_searchQuery.trim().isEmpty) return widget.items;
    final query = _searchQuery.toLowerCase();
    return widget.items.where((item) {
      return widget.searchMatcher(item).toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final int totalPages = (filtered.length / _itemsPerPage).ceil();
    final int startIndex = (_currentPage - 1) * _itemsPerPage;
    final int endIndex = (startIndex + _itemsPerPage > filtered.length)
        ? filtered.length
        : startIndex + _itemsPerPage;
    final int currentCount = (endIndex - startIndex).clamp(0, filtered.length);

    // Safety check if search shrinks pages below current page
    if (_currentPage > totalPages && totalPages > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _currentPage = 1;
        });
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: GoogleFonts.roboto(
            color: const Color(0xFF2D1B14),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: _buildSearchBar(),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      "No items found.",
                      style: GoogleFonts.roboto(
                        color: const Color(0xFFA89B94),
                        fontSize: 15,
                      ),
                    ),
                  )
                : widget.isGrid
                    ? GridView.builder(
                        padding: const EdgeInsets.all(16),
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: currentCount,
                        itemBuilder: (context, index) {
                          return widget.itemBuilder(context, filtered[startIndex + index], startIndex + index, filtered);
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: currentCount,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: widget.itemBuilder(context, filtered[startIndex + index], startIndex + index, filtered),
                          );
                        },
                      ),
          ),
          if (totalPages > 1) _buildPaginationControls(totalPages),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFFFE1E9), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFC5C82).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
            _currentPage = 1; // reset to first page on search
          });
        },
        style: GoogleFonts.roboto(
          fontSize: 14,
          color: const Color(0xFF2D1B14),
        ),
        decoration: InputDecoration(
          hintText: "Search in ${widget.title}...",
          hintStyle: GoogleFonts.roboto(
            fontSize: 14,
            color: const Color(0xFFA89B94),
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFC5C82), size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFFA89B94), size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = "";
                      _currentPage = 1;
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPaginationControls(int totalPages) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _currentPage > 1
                  ? () => setState(() => _currentPage--)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              label: Text(
                "Prev",
                style: GoogleFonts.roboto(fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFC5C82),
                disabledForegroundColor: Colors.grey,
              ),
            ),
            Text(
              "Page $_currentPage of $totalPages",
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D1B14),
              ),
            ),
            TextButton.icon(
              onPressed: _currentPage < totalPages
                  ? () => setState(() => _currentPage++)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
              label: Text(
                "Next",
                style: GoogleFonts.roboto(fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFC5C82),
                disabledForegroundColor: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
