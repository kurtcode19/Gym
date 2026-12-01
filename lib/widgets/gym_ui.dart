import 'package:flutter/material.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';

/// Clean hairline-bordered surface container without generic SaaS drop shadows.
class GymCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final bool elevated;

  const GymCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = AppRadius.lg,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppColors.borderSubtle,
        width: 1,
      ),
      boxShadow: elevated ? AppShadows.card : null,
    );

    if (onTap == null) {
      return Container(
        padding: padding,
        decoration: decoration,
        child: child,
      );
    }

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Consistent section header in sentence case with optional trailing action or meta text.
class GymSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const GymSectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: AppTheme.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.obsidian,
            letterSpacing: -0.3,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Compact semantic status pill (Active, Expired, Pending, Walk-In, etc.).
class GymStatusBadge extends StatelessWidget {
  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  const GymStatusBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
  });

  factory GymStatusBadge.forStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'member':
      case 'paid':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.positive,
          background: AppColors.positiveSoft,
        );
      case 'expired':
      case 'unpaid':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.danger,
          background: AppColors.dangerSoft,
        );
      case 'pending':
      case 'walk-in':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.warning,
          background: AppColors.warningSoft,
        );
      default:
        return GymStatusBadge(
          label: status,
          foreground: AppColors.slate,
          background: AppColors.surfaceMuted,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTheme.bodyStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sleek horizontal progress meter for membership time remaining or PT session usage.
class GymProgressBar extends StatelessWidget {
  final double progress;
  final Color color;
  final double height;

  const GymProgressBar({
    super.key,
    required this.progress,
    this.color = AppColors.accent,
    this.height = 5,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        width: double.infinity,
        color: AppColors.surfaceMuted,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: clamped,
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean search field with optional trailing filter button.
class GymSearchBar extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final Widget? trailing;

  const GymSearchBar({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.controller,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: AppTheme.bodyStyle(fontSize: 14, color: AppColors.obsidian),
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: const Padding(
                padding: EdgeInsets.all(13),
                child: GymIcon(GymIconName.search, size: 18, color: AppColors.slate),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              filled: true,
              fillColor: AppColors.canvas,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide:
                    const BorderSide(color: AppColors.accent, width: 1.5),
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 10),
          trailing!,
        ],
      ],
    );
  }
}

/// Initials avatar for members and trainers.
class GymAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? backgroundColor;
  final Color? textColor;

  const GymAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.backgroundColor,
    this.textColor,
  });

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.accentSoft,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(
        _initials,
        style: AppTheme.displayStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: textColor ?? AppColors.accent,
        ),
      ),
    );
  }
}

/// Actionable empty state that invites the user to act in plain language.
class GymEmptyState extends StatelessWidget {
  final IconData? icon;
  final GymIconName? gymIcon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GymEmptyState({
    super.key,
    this.icon,
    this.gymIcon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (gymIcon != null)
              GymIcon(gymIcon!, size: 32, color: AppColors.slateLight)
            else if (icon != null)
              Icon(icon, size: 32, color: AppColors.slateLight),
            const SizedBox(height: 14),
            Text(
              title,
              style: AppTheme.displayStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.obsidian,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: AppTheme.bodyStyle(
                fontSize: 13.5,
                color: AppColors.slate,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Clean grouped form section used across all add/edit screens.
class GymFormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const GymFormSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.displayStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.obsidian,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 10),
        GymCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}
