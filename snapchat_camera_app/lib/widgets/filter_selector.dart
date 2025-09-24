import 'package:flutter/material.dart';

class FilterSelector extends StatelessWidget {
  final String? selectedFilter;
  final Function(String?) onFilterSelected;

  const FilterSelector({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  static const List<Map<String, dynamic>> filters = [
    {'id': null, 'name': 'None', 'icon': Icons.face},
    {'id': 'dog_ears', 'name': 'Dog Ears', 'icon': Icons.pets},
    {'id': 'sunglasses', 'name': 'Sunglasses', 'icon': Icons.wb_sunny},
    {'id': 'mustache', 'name': 'Mustache', 'icon': Icons.face_2},
    {'id': 'crown', 'name': 'Crown', 'icon': Icons.star},
    {'id': 'heart_eyes', 'name': 'Heart Eyes', 'icon': Icons.favorite},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilter == filter['id'];
          
          return GestureDetector(
            onTap: () => onFilterSelected(filter['id']),
            child: Container(
              width: 70,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.yellow : Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(35),
                border: Border.all(
                  color: isSelected ? Colors.yellow : Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    filter['icon'],
                    color: isSelected ? Colors.black : Colors.white,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    filter['name'],
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}