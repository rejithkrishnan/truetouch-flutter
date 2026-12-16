import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/category.dart';
import '../../../data/models/content_item.dart';
import '../../board_book/providers/board_book_providers.dart';
import '../../sound_match/providers/sound_match_provider.dart';

class ContentManagerScreen extends ConsumerStatefulWidget {
  const ContentManagerScreen({super.key});

  @override
  ConsumerState<ContentManagerScreen> createState() => _ContentManagerScreenState();
}

class _ContentManagerScreenState extends ConsumerState<ContentManagerScreen> {
  String _selectedCategoryId = 'all';
  int? _selectedAgeFilter; // null means 'All'
  String? _approvalFilter; // null means 'All', 'approved', 'rejected'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsServiceProvider);
    final allCategoriesAsync = ref.watch(allBoardBookCategoriesProvider);
    final rejectedIds = settings.rejectedItemIds.toSet();
    final ageOverrides = settings.itemAgeOverrides;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Object & Image Manager',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontFamily: 'Quicksand',
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset All Customizations',
            icon: const Icon(Icons.restart_alt_rounded, color: Colors.redAccent),
            onPressed: () => _confirmResetAll(context, settings),
          ),
        ],
      ),
      body: allCategoriesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (err, _) => Center(
          child: Text('Error loading content: $err'),
        ),
        data: (categories) {
          // Flatten items with their category reference
          final List<({Category category, ContentItem item})> allEntries = [];
          for (final cat in categories) {
            for (final it in cat.items) {
              allEntries.add((category: cat, item: it));
            }
          }

          // Compute global counts
          final totalCount = allEntries.length;
          final rejectedCount = allEntries.where((e) => rejectedIds.contains(e.item.id)).length;
          final approvedCount = totalCount - rejectedCount;
          final editedCount = ageOverrides.length;

          // Apply filters
          final filteredEntries = allEntries.where((entry) {
            final cat = entry.category;
            final item = entry.item;
            final effectiveAge = ageOverrides[item.id] ?? item.minAge;
            final isRejected = rejectedIds.contains(item.id);

            // Category filter
            if (_selectedCategoryId != 'all' && cat.id != _selectedCategoryId) {
              return false;
            }

            // Age filter
            if (_selectedAgeFilter != null) {
              if (_selectedAgeFilter == 4) {
                if (effectiveAge < 4) return false;
              } else if (effectiveAge != _selectedAgeFilter) {
                return false;
              }
            }

            // Approval filter
            if (_approvalFilter == 'approved' && isRejected) return false;
            if (_approvalFilter == 'rejected' && !isRejected) return false;

            // Search query
            if (_searchQuery.isNotEmpty) {
              final query = _searchQuery.toLowerCase();
              if (!item.name.toLowerCase().contains(query) &&
                  !item.id.toLowerCase().contains(query) &&
                  !cat.name.toLowerCase().contains(query)) {
                return false;
              }
            }

            return true;
          }).toList();

          return Column(
            children: [
              // ── Quick Stats Strip ──
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    _buildStatPill('Total: $totalCount', Colors.blueGrey),
                    const SizedBox(width: 8),
                    _buildStatPill('Approved: $approvedCount', Colors.green),
                    const SizedBox(width: 8),
                    _buildStatPill('Rejected: $rejectedCount', Colors.redAccent),
                    const SizedBox(width: 8),
                    _buildStatPill('Edited: $editedCount', Colors.amber.shade800),
                  ],
                ),
              ),

              // ── Search & Filter Controls ──
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  children: [
                    // Search bar
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F1F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val.trim();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search items (e.g. sandwich, apple)...',
                          hintStyle: const TextStyle(fontSize: 14, color: Colors.black45),
                          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Colors.black45),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18, color: Colors.black45),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Filter chips row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // Category Dropdown
                          Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F1F5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategoryId,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                  fontFamily: 'Quicksand',
                                ),
                                icon: const Icon(Icons.arrow_drop_down_rounded, color: Colors.black54),
                                items: [
                                  const DropdownMenuItem(value: 'all', child: Text('All Categories')),
                                  ...categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _selectedCategoryId = val;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Approval Filters
                          _buildFilterChoiceChip('All', _approvalFilter == null, () {
                            setState(() => _approvalFilter = null);
                          }),
                          const SizedBox(width: 6),
                          _buildFilterChoiceChip('Approved', _approvalFilter == 'approved', () {
                            setState(() => _approvalFilter = _approvalFilter == 'approved' ? null : 'approved');
                          }, activeColor: Colors.green),
                          const SizedBox(width: 6),
                          _buildFilterChoiceChip('Rejected', _approvalFilter == 'rejected', () {
                            setState(() => _approvalFilter = _approvalFilter == 'rejected' ? null : 'rejected');
                          }, activeColor: Colors.redAccent),
                          const SizedBox(width: 12),

                          // Age Filters
                          const Text('Age:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                          const SizedBox(width: 6),
                          _buildFilterChoiceChip('1', _selectedAgeFilter == 1, () {
                            setState(() => _selectedAgeFilter = _selectedAgeFilter == 1 ? null : 1);
                          }),
                          const SizedBox(width: 4),
                          _buildFilterChoiceChip('2', _selectedAgeFilter == 2, () {
                            setState(() => _selectedAgeFilter = _selectedAgeFilter == 2 ? null : 2);
                          }),
                          const SizedBox(width: 4),
                          _buildFilterChoiceChip('3', _selectedAgeFilter == 3, () {
                            setState(() => _selectedAgeFilter = _selectedAgeFilter == 3 ? null : 3);
                          }),
                          const SizedBox(width: 4),
                          _buildFilterChoiceChip('4+', _selectedAgeFilter == 4, () {
                            setState(() => _selectedAgeFilter = _selectedAgeFilter == 4 ? null : 4);
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, thickness: 1, color: Color(0xFFE5E5EB)),

              // ── Result Count ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      'Showing ${filteredEntries.length} objects',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                    ),
                  ],
                ),
              ),

              // ── Item Cards List ──
              Expanded(
                child: filteredEntries.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 54, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                              'No objects match your filters',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                        itemCount: filteredEntries.length,
                        itemBuilder: (context, index) {
                          final entry = filteredEntries[index];
                          final cat = entry.category;
                          final item = entry.item;
                          final isRejected = rejectedIds.contains(item.id);
                          final effectiveAge = ageOverrides[item.id] ?? item.minAge;
                          final isAgeOverridden = ageOverrides.containsKey(item.id);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isRejected ? const Color(0xFFFFF1F1) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isRejected ? Colors.red.shade200 : const Color(0xFFECECF0),
                                width: isRejected ? 1.5 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Thumbnail
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    children: [
                                      Image.asset(
                                        item.imagePath,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 64,
                                          height: 64,
                                          color: Colors.grey.shade200,
                                          child: const Icon(Icons.broken_image_rounded, color: Colors.grey),
                                        ),
                                      ),
                                      if (isRejected)
                                        Container(
                                          width: 64,
                                          height: 64,
                                          color: Colors.black.withValues(alpha: 0.4),
                                          child: const Center(
                                            child: Icon(Icons.block_rounded, color: Colors.redAccent, size: 28),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Title and Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.name,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Quicksand',
                                                color: isRejected ? Colors.black45 : Colors.black87,
                                                decoration: isRejected ? TextDecoration.lineThrough : null,
                                              ),
                                            ),
                                          ),
                                          // Audio preview button
                                          IconButton(
                                            icon: const Icon(Icons.volume_up_rounded, size: 20),
                                            color: AppColors.nurseryPalette[2],
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () {
                                              ref.read(voiceEngineProvider).speak(item.name);
                                            },
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        cat.name,
                                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 8),

                                      // Age Selector Chips
                                      Row(
                                        children: [
                                          const Text(
                                            'Min Age: ',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54),
                                          ),
                                          ...[1, 2, 3, 4].map((age) {
                                            final isSelected = effectiveAge == age;
                                            return GestureDetector(
                                              onTap: () async {
                                                HapticFeedback.selectionClick();
                                                if (isSelected && isAgeOverridden) {
                                                  // Revert back to default
                                                  await settings.resetItemAge(item.id);
                                                } else {
                                                  await settings.setItemAge(item.id, age);
                                                }
                                                ref.invalidate(boardBookCategoriesProvider);
                                                ref.invalidate(allBoardBookCategoriesProvider);
                                                ref.invalidate(soundMatchProvider);
                                                if (mounted) setState(() {});
                                              },
                                              child: Container(
                                                margin: const EdgeInsets.only(right: 6),
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.nurseryPalette[0]
                                                      : const Color(0xFFECECF0),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? const Color(0xFFD4A300)
                                                        : Colors.transparent,
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Text(
                                                  age == 4 ? '4+' : '$age',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                                    color: isSelected ? const Color(0xFF5A3A00) : Colors.black54,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                          if (isAgeOverridden)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.amber.shade100,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'Edited',
                                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.brown),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Approve / Reject Button
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        HapticFeedback.mediumImpact();
                                        await settings.setItemRejected(item.id, !isRejected);
                                        ref.invalidate(boardBookCategoriesProvider);
                                        ref.invalidate(allBoardBookCategoriesProvider);
                                        ref.invalidate(soundMatchProvider);
                                        if (mounted) setState(() {});
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: isRejected ? Colors.red.shade50 : Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isRejected ? Colors.redAccent : Colors.green,
                                            width: 1.2,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              isRejected ? Icons.block_rounded : Icons.check_circle_rounded,
                                              size: 22,
                                              color: isRejected ? Colors.redAccent : Colors.green,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              isRejected ? 'REJECTED' : 'APPROVED',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: isRejected ? Colors.redAccent : Colors.green.shade800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildFilterChoiceChip(String label, bool isSelected, VoidCallback onTap, {Color? activeColor}) {
    final effectiveColor = activeColor ?? AppColors.nurseryPalette[0];
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? effectiveColor : const Color(0xFFF1F1F5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected
                ? (activeColor != null ? Colors.white : const Color(0xFF5A3A00))
                : Colors.black54,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmResetAll(BuildContext context, dynamic settings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Content Customizations?'),
        content: const Text(
          'This will restore all default age tags and re-approve any rejected images back to initial nursery standards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('RESET ALL'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await settings.resetAllItemCustomizations();
      ref.invalidate(boardBookCategoriesProvider);
      ref.invalidate(allBoardBookCategoriesProvider);
      ref.invalidate(soundMatchProvider);
      if (mounted) {
        setState(() {});
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('All item customizations have been reset to default.')),
          );
        }
      }
    }
  }
}
