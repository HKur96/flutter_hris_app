import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';

/// Pembungkus DataTable dengan sudut melengkung (`borderRadius`) & horizontal scroll penuh lebar.
class AppDataTable extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;

  const AppDataTable({super.key, required this.columns, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        // border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  AppColors.surfaceContainerLow,
                ),
                headingRowHeight: 44,
                dataRowMinHeight: 56,
                dataRowMaxHeight: 68,
                horizontalMargin: AppSpacing.gutterLg,
                columnSpacing: AppSpacing.gutterLg,
                dividerThickness: 1,
                columns: columns,
                rows: rows,
              ),
            ),
          );
        },
      ),
    );
  }
}
