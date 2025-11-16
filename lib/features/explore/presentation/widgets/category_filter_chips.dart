import 'package:flutter/material.dart';

import 'package:benin_tour/core/config/app_config.dart';

class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: AppConfig.placeCategories.map((category) {
          final isSelected = category == selectedCategory;
          return Padding(
            // évite que les chips se collent visuellement
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    _iconForCategory(category),
                    size: 18,
                    color: isSelected ? AppConfig.primaryColor : Colors.black54,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(category, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              selected: isSelected,
              backgroundColor: Colors.white.withValues(alpha: 0.7),
              selectedColor: AppConfig.primaryColor.withValues(alpha: 0.15),
              showCheckmark: false,
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? AppConfig.primaryColor : Colors.black87,
              ),
              side: isSelected
                  ? BorderSide.none
                  : BorderSide(color: Colors.black12.withValues(alpha: 0.4)),
              onSelected: (_) => onCategorySelected(category),
            ),
          );
        }).toList(),
      ),
    );
  }
}

IconData _iconForCategory(String category) {
  switch (category.toLowerCase().trim()) {
    case 'monument':
      return Icons.account_balance;
    case 'musée':
    case 'musee':
      return Icons.museum;
    case 'site naturel':
      return Icons.park_rounded;
    case 'culture':
      return Icons.theater_comedy;
    case 'patrimoine':
      return Icons.auto_awesome;
    case 'autre':
      return Icons.layers;
    default:
      return Icons.map_rounded;
  }
}
