import 'package:equatable/equatable.dart';

/// Master tipe barang / satuan pekerjaan borongan (`piece_rate_items`).
class PieceRateItem extends Equatable {
  final String id;
  final String code;
  final String name;
  final String description;
  final double rate;
  final String unit;
  final String? image;
  final bool isActive;

  const PieceRateItem({
    required this.id,
    required this.code,
    required this.name,
    this.description = '',
    required this.rate,
    this.unit = 'pcs',
    this.image,
    this.isActive = true,
  });

  PieceRateItem copyWith({
    String? id,
    String? code,
    String? name,
    String? description,
    double? rate,
    String? unit,
    String? image,
    bool? isActive,
  }) {
    return PieceRateItem(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      rate: rate ?? this.rate,
      unit: unit ?? this.unit,
      image: image ?? this.image,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    description,
    rate,
    unit,
    image,
    isActive,
  ];
}
