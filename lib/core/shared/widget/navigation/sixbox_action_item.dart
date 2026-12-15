import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SixboxActionItem extends Equatable {
  final String id;
  final String label;
  final Widget? trailing;

  const SixboxActionItem({
    required this.id,
    required this.label,
    this.trailing,
  });

  @override
  List<Object?> get props => [id, label];
}
