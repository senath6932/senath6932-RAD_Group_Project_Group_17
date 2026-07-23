import 'package:flutter/material.dart';
import 'category_detail_page.dart';
import '../theme/app_colors.dart';
import '../utils/app_navigation.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';
import '../widgets/spendly_bottom_nav_bar.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  static const List<_CategoryDefinition> _categoryDefinitions =
      <_CategoryDefinition>[
        _CategoryDefinition(
          'Groceries',
          Icons.local_grocery_store_outlined,
          GroceriesCategoryPage.new,
        ),
        _CategoryDefinition(
          'Food & Dining',
          Icons.restaurant_outlined,
          FoodDiningCategoryPage.new,
        ),
        _CategoryDefinition(
          'Transportation',
          Icons.directions_bus_outlined,
          TransportationCategoryPage.new,
        ),
        _CategoryDefinition(
          'Shopping',
          Icons.shopping_bag_outlined,
          ShoppingCategoryPage.new,
        ),
        _CategoryDefinition(
          'Utilities',
          Icons.electrical_services_outlined,
          UtilitiesCategoryPage.new,
        ),
        _CategoryDefinition(
          'Entertainment',
          Icons.movie_creation_outlined,
          EntertainmentCategoryPage.new,
        ),
        _CategoryDefinition(
          'Healthcare',
          Icons.health_and_safety_outlined,
          HealthcareCategoryPage.new,
        ),
        _CategoryDefinition(
          'Education',
          Icons.menu_book_outlined,
          EducationCategoryPage.new,
        ),
        _CategoryDefinition(
          'Travel',
          Icons.luggage_outlined,
          TravelCategoryPage.new,
        ),
        _CategoryDefinition(
          'Other',
          Icons.category_outlined,
          OtherCategoryPage.new,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool compactScreen = screenWidth < 380;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      'Spendly',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Categories',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  child: GlassCard(
                    borderRadius: BorderRadius.circular(28),
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Choose a category',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Organize your receipts with quick category access.',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 22),
                        GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: compactScreen ? 10 : 14,
                          mainAxisSpacing: compactScreen ? 12 : 18,
                          childAspectRatio: compactScreen ? 0.78 : 0.86,
                          children: _categoryDefinitions.map((
                            _CategoryDefinition definition,
                          ) {
                            return _CategoryTile(
                              label: definition.name,
                              icon: definition.icon,
                              textColor: textColor,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => definition.builder(),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 1,
        onTap: (int index) =>
            handleBottomNavTap(context, index: index, currentIndex: 1),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool compactScreen = screenWidth < 380;

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        borderRadius: BorderRadius.circular(22),
        padding: EdgeInsets.symmetric(
          horizontal: compactScreen ? 8 : 10,
          vertical: compactScreen ? 10 : 12,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: compactScreen ? 28 : 32,
              color: AppColors.accentSoft,
            ),
            SizedBox(height: compactScreen ? 10 : 12),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: compactScreen ? 8.5 : 10.0,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryDefinition {
  const _CategoryDefinition(this.name, this.icon, this.builder);

  final String name;
  final IconData icon;
  final Widget Function() builder;
}
