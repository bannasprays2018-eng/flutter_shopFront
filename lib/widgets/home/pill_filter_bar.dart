import 'package:flutter/material.dart';

class PillFilterOption {
  final String key;
  final String label;

  const PillFilterOption({required this.key, required this.label});
}

class PillFilterBar extends StatelessWidget {
  final List<PillFilterOption> options;
  final String selectedKey;
  final ValueChanged<String> onSelected;
  final Color activeColor;
  final Color activeTextColor;

  const PillFilterBar({
    super.key,
    required this.options,
    required this.selectedKey,
    required this.onSelected,
    this.activeColor = Colors.white,
    this.activeTextColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    // Matches banna-sprays mobile pills: compact rounded-lg h-7 pills,
    // white active fill with black bold text (or custom accent), dark border otherwise.
    return SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, idx) {
          final opt = options[idx];
          final isSelected = opt.key == selectedKey;

          return InkWell(
            onTap: () => onSelected(opt.key),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? activeColor : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? activeColor : Colors.white.withValues(alpha: 0.20),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  opt.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? activeTextColor : const Color(0xFFD4D4D4),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
