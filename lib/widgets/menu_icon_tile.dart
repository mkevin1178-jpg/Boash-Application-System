import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Lingkaran ikon + label untuk grid menu.
///
/// Semua ikon memakai satu warna: [AppColors.iconNavy]. Badge opsional
/// hanya dipakai pada menu yang perlu perhatian (misalnya KRS tertutup).
class MenuIconTile extends StatefulWidget {
  const MenuIconTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.description,
    this.showBadge = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? description;
  final bool showBadge;

  @override
  State<MenuIconTile> createState() => _MenuIconTileState();
}

class _MenuIconTileState extends State<MenuIconTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: Semantics(
        button: true,
        label: widget.showBadge
            ? '${widget.description ?? widget.label}, perlu perhatian'
            : widget.description ?? widget.label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _pressed ? AppColors.iconNavy : AppColors.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      size: 26,
                      color: _pressed
                          ? AppColors.onPrimary
                          : AppColors.iconNavy,
                    ),
                  ),
                  if (widget.showBadge)
                    const Positioned(
                      right: 0,
                      top: 0,
                      child: _AttentionBadge(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.2,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge kecil "!" di pojok kanan atas lingkaran ikon.
class _AttentionBadge extends StatelessWidget {
  const _AttentionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.danger,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 1),
      ),
      child: const Center(
        child: Text(
          '!',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.onPrimary,
          ),
        ),
      ),
    );
  }
}
