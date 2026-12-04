import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

/// Centralized `AppColors.primaryYellow` AppBar widget that can be toggled
/// on or off with [showAppBar] (`true` / `false`).
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showAppBar;
  final String? title;
  final Widget? titleWidget;
  final bool showBrandIcon;
  final bool showBackButton;
  final bool centerTitle;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    this.showAppBar = true,
    this.title,
    this.titleWidget,
    this.showBrandIcon = false,
    this.showBackButton = false,
    this.centerTitle = false,
    this.leading,
    this.actions,
    this.bottom,
  });

  @override
  Size get preferredSize {
    if (!showAppBar) {
      return Size.zero;
    }
    final bottomHeight = bottom?.preferredSize.height ?? 0.0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }

  @override
  Widget build(BuildContext context) {
    if (!showAppBar) {
      return AppSizes.shrink;
    }

    Widget? resolvedLeading = leading;
    if (resolvedLeading == null && showBackButton) {
      resolvedLeading = IconButton(
        tooltip: 'Back',
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Get.back<void>();
          }
        },
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
      );
    }

    Widget? resolvedTitle = titleWidget;
    if (resolvedTitle == null && title != null) {
      resolvedTitle = showBrandIcon
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSizes.size10),
                  ),
                  child: const Icon(
                    Icons.camera_enhance_rounded,
                    color: AppColors.textPrimary,
                    size: 19,
                  ),
                ),
                AppSizes.widthSpace10,
                Flexible(
                  child: Text(
                    title!,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Text(
              title!,
              overflow: TextOverflow.ellipsis,
            );
    }

    return AppBar(
      automaticallyImplyLeading: showBackButton,
      leading: resolvedLeading,
      centerTitle: centerTitle,
      title: resolvedTitle,
      actions: actions,
      bottom: bottom,
    );
  }
}

/// Centralized Scaffold wrapper allowing any screen to enable or disable the
/// primary-yellow [CustomAppBar] via a simple boolean `showAppBar: true / false`
/// while preserving the global `AppColors.white` screen background.
class AppScaffold extends StatelessWidget {
  final bool showAppBar;
  final String? title;
  final Widget? titleWidget;
  final bool showBrandIcon;
  final bool showBackButton;
  final bool centerTitle;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? appBarBottom;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool? resizeToAvoidBottomInset;

  const AppScaffold({
    super.key,
    this.showAppBar = true,
    this.title,
    this.titleWidget,
    this.showBrandIcon = false,
    this.showBackButton = false,
    this.centerTitle = false,
    this.leading,
    this.actions,
    this.appBarBottom,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset,
  });

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: showAppBar
          ? CustomAppBar(
              title: title,
              titleWidget: titleWidget,
              showBrandIcon: showBrandIcon,
              showBackButton: showBackButton,
              centerTitle: centerTitle,
              leading: leading,
              actions: actions,
              bottom: appBarBottom,
            )
          : null,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );

    if (showAppBar) {
      return scaffold;
    }

    // Ensure dark status-bar icons on AppBar-less white screens (e.g. Login / Splash)
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: scaffold,
    );
  }
}
