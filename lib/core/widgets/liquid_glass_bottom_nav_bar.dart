import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trust_tracker_flutter/generated/app_localizations.dart';

/// Design tokens for the flat bottom navigation bar.
class _NavBarThemeTokens {
  final Color backgroundColor;
  final Color borderColor;
  final Color selectedColor;
  final Color unselectedIconColor;
  final Color unselectedLabelColor;

  const _NavBarThemeTokens({
    required this.backgroundColor,
    required this.borderColor,
    required this.selectedColor,
    required this.unselectedIconColor,
    required this.unselectedLabelColor,
  });

  factory _NavBarThemeTokens.resolve(BuildContext context, ColorScheme cs) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = _resolveSelectedColor(cs.primary, isDark);

    return _NavBarThemeTokens(
      backgroundColor: cs.surface,
      borderColor: isDark
          ? cs.outlineVariant.withValues(alpha: 0.28)
          : cs.outlineVariant.withValues(alpha: 0.45),
      selectedColor: selectedColor,
      unselectedIconColor: isDark
          ? const Color(0xFFA3A3A3)
          : const Color(0xFF667085),
      unselectedLabelColor: isDark
          ? const Color(0xFFB0B0B0)
          : const Color(0xFF667085),
    );
  }

  static Color _resolveSelectedColor(Color primary, bool isDark) {
    if (isDark) {
      return primary;
    }
    // In light mode, yellow/amber accents need deeper contrast against white surfaces
    final hsv = HSVColor.fromColor(primary);
    if (hsv.hue >= 30 && hsv.hue <= 55 && hsv.value > 0.65) {
      return const Color(0xFFB45309); // Deep amber for WCAG readability
    }
    return primary;
  }
}

/// Flat bottom navigation bar with a 1px top hairline border, no active
/// pill/indicator box, and filled+accent active icons vs outlined muted
/// inactive icons.
class LiquidGlassBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTap;
  final ColorScheme cs;
  final AppLocalizations l10n;
  final VoidCallback? onAddTap;

  const LiquidGlassBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.cs,
    required this.l10n,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = _NavBarThemeTokens.resolve(context, cs);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    final items = <_NavItemData>[
      _NavItemData(
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: l10n.home,
      ),
      _NavItemData(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: l10n.activity,
      ),
      const _NavItemData(
        icon: Icons.handshake_outlined,
        activeIcon: Icons.handshake_rounded,
        label: 'Debt / Lent',
      ),
      const _NavItemData(
        icon: Icons.repeat_outlined,
        activeIcon: Icons.repeat_rounded,
        label: 'Subs',
      ),
      _NavItemData(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
        label: l10n.settings,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: tokens.backgroundColor,
        border: Border(
          top: BorderSide(
            color: tokens.borderColor,
            width: 1.0,
          ),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: _FlatNavItem(
                  item: items[i],
                  isSelected: selectedIndex == i,
                  selectedColor: tokens.selectedColor,
                  unselectedIconColor: tokens.unselectedIconColor,
                  unselectedLabelColor: tokens.unselectedLabelColor,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap(i);
                  },
                ),
              ),
            if (onAddTap != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    onAddTap!();
                  },
                  icon: Icon(
                    Icons.add_circle_rounded,
                    color: tokens.selectedColor,
                    size: 28,
                  ),
                  tooltip: 'Add',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _FlatNavItem extends StatelessWidget {
  final _NavItemData item;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedIconColor;
  final Color unselectedLabelColor;
  final VoidCallback onTap;

  const _FlatNavItem({
    required this.item,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedIconColor,
    required this.unselectedLabelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? selectedColor : unselectedIconColor;
    final labelColor = isSelected ? selectedColor : unselectedLabelColor;

    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? item.activeIcon : item.icon,
            size: 22,
            color: color,
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: labelColor,
              letterSpacing: isSelected ? 0.1 : 0.0,
            ),
          ),
        ],
      ),
    );
  }
}
