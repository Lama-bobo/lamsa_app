import 'package:equatable/equatable.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign_category.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign_step.dart';

class Sign extends Equatable {
  const Sign({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.typeTag,
    required this.steps,
    required this.videoUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final SignCategory category;
  final String typeTag;
  final List<SignStep> steps;
  final String videoUrl;

  @override
  List<Object?> get props =>
      [id, title, subtitle, category, typeTag, steps, videoUrl];
}