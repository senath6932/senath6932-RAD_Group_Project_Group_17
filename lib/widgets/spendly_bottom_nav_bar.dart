import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SpendlyBottomNavBar extends StatelessWidget {
  const SpendlyBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItemData> _items = <_NavItemData>[
    _NavItemData(icon: Icons.home_rounded, label: 'Home'),
    _NavItemData(icon: Icons.category_rounded, label: 'Category'),
    _NavItemData(icon: Icons.upload_file_rounded, label: 'Upload'),
    _NavItemData(icon: Icons.analytics_rounded, label: 'Analytics'),
    _NavItemData(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double navHeight = screenWidth < 360 ? 102 : 108;
    final double uploadSize = screenWidth < 360 ? 48 : 54;
    final double iconSize = screenWidth < 360 ? 20 : 22;
    final double labelSize = screenWidth < 360 ? 9 : 10;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: navHeight,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: List<Widget>.generate(_items.length, (int index) {
                final _NavItemData item = _items[index];
                final bool isUpload = index == 2;
                final bool isSelected = index == selectedIndex;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onTap(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: isUpload ? uploadSize : 40,
                          height: isUpload ? uploadSize : 40,
                          decoration: BoxDecoration(
                            color: isUpload
                                ? AppColors.accentStrong
                                : isSelected
                                    ? Colors.white.withValues(alpha: 0.14)
                                    : Colors.transparent,
                            shape: BoxShape.circle,
                            boxShadow: isUpload
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: AppColors.accentStrong.withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            item.icon,
                            color: isUpload
                                ? Colors.white
                                : isSelected
                                    ? AppColors.accent
                                    : Colors.white70,
                            size: isUpload ? iconSize + 4 : iconSize,
                          ),
                        ),
                        SizedBox(height: screenWidth < 360 ? 4 : 6),
                        SizedBox(
                          height: labelSize + 4,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected ? AppColors.accentSoft : Colors.white70,
                              fontSize: labelSize,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              height: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}
