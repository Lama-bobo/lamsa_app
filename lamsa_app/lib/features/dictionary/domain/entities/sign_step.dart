import 'package:equatable/equatable.dart';

class SignStep extends Equatable {
  const SignStep({
    required this.order,
    required this.title,
    required this.description,
  });

  final int order;
  final String title;
  final String description;

  @override
  List<Object?> get props => [order, title, description];
}