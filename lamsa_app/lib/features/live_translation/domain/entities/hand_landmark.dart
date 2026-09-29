import 'package:equatable/equatable.dart';

/// نقطة مفصلية واحدة لليد بإحداثيات مُطبَّعة (0.0 – 1.0) نسبةً لأبعاد الشاشة.
class HandLandmark extends Equatable {
  const HandLandmark({
    required this.x,
    required this.y,
    this.z = 0,
  });

  final double x;
  final double y;
  final double z;

  @override
  List<Object?> get props => [x, y, z];
}