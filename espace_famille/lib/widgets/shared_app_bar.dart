import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:flutter/material.dart';

class SharedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showProfileAction;
  final Color titleColor;
  final Widget? widgetTitle;

  const SharedAppBar({
    super.key,
    this.title = "",
    this.showProfileAction = true,
    required this.titleColor,
    this.widgetTitle,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: null,
      automaticallyImplyLeading: false,
      elevation: 0,
      title: Row(
        children: [
          const Expanded(child: SizedBox()),
          widgetTitle ?? _getTitle(),
          Expanded(
            child: Row(
              children: [
                const Expanded(child: SizedBox()),
                showProfileAction
                    ? GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const MemberProfileScreen()),
                          );
                        },
                        child: SizedBox(
                          height: 32,
                          width: 32,
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/cat_profile_img.jpg',
                              semanticLabel: 'Image du profil',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getTitle() {
    return Text(
      title,
      style: TextStyle(color: titleColor, fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
