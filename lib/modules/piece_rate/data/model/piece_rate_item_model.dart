import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';

class PieceRateItemModel extends PieceRateItem {
  const PieceRateItemModel({
    required super.id,
    required super.code,
    required super.name,
    super.description = '',
    required super.rate,
    super.unit = 'pcs',
    super.image,
    super.isActive = true,
  });

  factory PieceRateItemModel.fromJson(Map<String, dynamic> json) {
    final rawRate = json['rate'];
    final rawActive = json['is_active'];
    return PieceRateItemModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      rate: rawRate is num
          ? rawRate.toDouble()
          : double.tryParse('${rawRate ?? ''}') ?? 0,
      unit: json['unit']?.toString() ?? 'pcs',
      image: json['image']?.toString(),
      isActive:
          rawActive == true ||
          rawActive == 1 ||
          rawActive == '1' ||
          rawActive == 'true',
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code.trim(),
    'name': name.trim(),
    'description': description.trim(),
    'rate': rate,
    'unit': unit.trim().isEmpty ? 'pcs' : unit.trim(),
    'image': image?.trim().isNotEmpty == true ? image!.trim() : null,
    'is_active': isActive,
  };
}
