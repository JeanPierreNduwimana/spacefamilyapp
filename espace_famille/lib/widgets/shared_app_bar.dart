import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:flutter/material.dart';

class SharedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Member? currentMember;
  final bool? connectionState;
  final bool showProfileAction;
  final Color? titleColor;
  final Widget? widgetTitle;
  final Color? backgroundColor;
  final bool showLeading;
  final List<Widget>? extraActions;

  const SharedAppBar({
    super.key,
    this.title,
    this.currentMember,
    this.connectionState,
    this.showProfileAction = true,
    this.titleColor,
    this.widgetTitle,
    this.backgroundColor,
    this.showLeading = false,
    this.extraActions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: showLeading,
      foregroundColor: Colors.white,
      elevation: 2,
      title: _getTitle(),
      centerTitle: true,
      actionsPadding: EdgeInsets.only(right: 12),
      actions: _buildActions(),
      backgroundColor: backgroundColor,
    );
  }

  List<Widget>? _buildActions() {
    final actions = <Widget>[];

    if (extraActions != null) {
      actions.addAll(extraActions!);
    }

    if (showProfileAction) {
      actions.add(
        Builder(
          builder: (context) {
            if (currentMember != null || connectionState != null) {
              return ClickableImageDisplay(
                imageUrl: currentMember!.profileImgUrl,
                connectionState: connectionState!,
                size: 32,
                ovalShaped: true,
                withBorder: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MemberProfileScreen()),
                ),
              );
            }

            return SizedBox.shrink();
          },
        ),
      );
    }

    if (actions.isEmpty) return null;

    return actions;
  }

  Widget _getTitle() {
    if (widgetTitle != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 12.0),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [widgetTitle!]),
      );
    }

    return Text(
      title ?? '',
      style: TextStyle(color: titleColor, fontSize: 20, fontWeight: FontWeight.w600),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
