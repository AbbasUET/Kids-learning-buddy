import 'package:flutter/material.dart';

import '../models/number_item.dart';

const _ink = Color(0xFF26324A);
const _colors = <Color>[
  Color(0xFFFFF0BF),
  Color(0xFFE3F8EE),
  Color(0xFFFFE8E0),
  Color(0xFFE7ECFF),
  Color(0xFFFFE8F2),
];

class NumberGrid extends StatelessWidget {
  const NumberGrid({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<NumberItem> items;
  final int selectedValue;
  final ValueChanged<NumberItem> onSelected;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: items.length,
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 72,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1,
    ),
    itemBuilder: (context, index) {
      final item = items[index];
      final selected = item.value == selectedValue;
      return Semantics(
        button: true,
        selected: selected,
        label: '${item.value}, ${item.word}',
        child: AnimatedScale(
          scale: selected ? 1.08 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: Material(
            color: selected ? const Color(0xFFFFCC50) : _colors[index % 5],
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: () => onSelected(item),
              borderRadius: BorderRadius.circular(15),
              child: Center(
                child: Text(
                  '${item.value}',
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
