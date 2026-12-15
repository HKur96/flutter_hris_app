import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

import 'sixbox_action_item.dart';

class SixboxDropDownActionScreen extends StatelessWidget {
  final String title;
  final String? subtitle;

  // Submenu
  final String submenuTitle;
  final SixboxActionItem selectedSubmenu;
  final List<SixboxActionItem> submenus;
  final ValueChanged<SixboxActionItem> onSubmenuChanged;

  // Content
  final Widget body;

  // Additional configuration
  final Widget? floatingActionButton;
  final bool safeArea;

  const SixboxDropDownActionScreen({
    super.key,
    required this.title,
    required this.selectedSubmenu,
    required this.submenus,
    required this.onSubmenuChanged,
    required this.body,
    this.subtitle,
    this.submenuTitle = 'Pilih Menu',
    this.floatingActionButton,
    this.safeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: _buildMobileAppBar(context),
      body: _buildMobileBody(context),
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: true,
    );
  }

  // ============================================
  // MOBILE APP BAR
  // ============================================

  PreferredSizeWidget _buildMobileAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
        ],
      ),
      actions: [_buildMobileSubmenu(context)],
      bottom: PreferredSize(
        preferredSize: Size(double.infinity, 1),
        child: Container(height: 1, color: Colors.grey),
      ),
    );
  }

  Widget _buildMobileSubmenu(BuildContext context) {
    return Container(
      width: context.dw * 0.3,
      margin: EdgeInsets.only(top: 12, bottom: 12, right: 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.grey.shade100,
        boxShadow: [
          BoxShadow(
            blurRadius: 0.5,
            color: Colors.grey.shade400,
            offset: Offset(1, 1),
          ),
        ],
      ),
      child: _buildDropdown(context),
    );
  }

  // ============================================
  // SUBMENU DROPDOWN
  // ============================================

  Widget _buildDropdown(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SixboxActionItem>(
          value: selectedSubmenu,
          isExpanded: true,
          borderRadius: BorderRadius.circular(8),
          icon: const SizedBox.shrink(),
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          items: submenus.map((item) {
            return DropdownMenuItem<SixboxActionItem>(
              value: item,
              child: Row(
                children: [
                  Expanded(
                    child: Text(item.label, overflow: TextOverflow.ellipsis),
                  ),
                  Transform.translate(
                    offset: Offset(10, 0),
                    child: Icon(Icons.keyboard_arrow_down_outlined),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null && value != selectedSubmenu) {
              onSubmenuChanged(value);
            }
          },
        ),
      ),
    );
  }

  // ============================================
  // MOBILE BODY
  // ============================================

  Widget _buildMobileBody(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      child: safeArea ? SafeArea(top: false, child: body) : body,
    );
  }
}
