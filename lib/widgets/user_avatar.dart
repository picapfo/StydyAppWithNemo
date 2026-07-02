import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/app_user.dart';
import '../theme/app_theme.dart';
import 'online_indicator.dart';

class UserAvatar extends StatelessWidget {
  final AppUser? user;
  final double size;
  final bool showOnline;
  final bool showRole;

  const UserAvatar({
    super.key,
    this.user,
    this.size = 44,
    this.showOnline = false,
    this.showRole = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _getGradient(),
            border: Border.all(
              color: _getBorderColor(),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: user?.avatarUrl != null
                ? CachedNetworkImage(
                    imageUrl: user!.avatarUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _buildInitials(),
                  )
                : _buildInitials(),
          ),
        ),
        if (showOnline && user != null)
          Positioned(
            bottom: 0,
            right: 0,
            child: OnlineIndicator(
              isOnline: user!.isOnline,
              size: size * 0.28,
            ),
          ),
        if (showRole && user?.role == 'teacher')
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppColors.amber,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 1.5),
              ),
              child: Text(
                '🎓',
                style: TextStyle(fontSize: size * 0.18),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInitials() {
    final name = user?.username ?? '?';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join()
        : '?';
    return Center(
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.35,
        ),
      ),
    );
  }

  LinearGradient _getGradient() {
    switch (user?.role) {
      case 'teacher':
        return AppColors.amberGradient;
      case 'curious':
        return AppColors.coralGradient;
      default:
        return AppColors.purpleGradient;
    }
  }

  Color _getBorderColor() {
    if (user?.isOnline == true) return AppColors.online;
    switch (user?.role) {
      case 'teacher':
        return AppColors.amber;
      default:
        return AppColors.purple;
    }
  }
}
