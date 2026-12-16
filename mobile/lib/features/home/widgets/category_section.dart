import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/surplus_categories.dart';
import '../../../providers/food_provider.dart';
import '../../category/all_categories_page.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  /// Home hanya menampilkan 5 kategori.
  static const int _visibleCount = 5;

  @override
  Widget build(BuildContext context) {
    final selectedCategory =
        context.watch<FoodProvider>().selectedCategory;
    final categories =
        surplusCategories.take(_visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kategori Surplus',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  height: 24 / 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AllCategoriesPage(),
                    ),
                  );
                },
                child: Text(
                  'Lihat Semua',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Baris kategori: lebar tiap item merata & responsif.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < categories.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _CategoryItem(
                    category: categories[i],
                    isActive:
                        selectedCategory == categories[i].label,
                    onTap: () {
                      context.read<FoodProvider>().setCategory(
                            selectedCategory == categories[i].label
                                ? 'Semua'
                                : categories[i].label,
                          );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final SurplusCategory category;
  final bool isActive;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.category,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.primary;
    final idleColor = AppColors.primaryContainer;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 64,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primaryFixed
                    : AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive
                      ? AppColors.primaryContainer
                      : AppColors.outlineVariant
                          .withValues(alpha: 0.30),
                  width: isActive ? 1.5 : 1,
                ),
              ),
              child: Icon(
                category.icon,
                size: 30,
                color: isActive ? activeColor : idleColor,
              ),
            ),

            const SizedBox(height: 6),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                category.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight:
                      isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? activeColor : AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
