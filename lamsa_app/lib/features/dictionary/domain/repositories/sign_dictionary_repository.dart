import 'package:lamsa_app/features/dictionary/domain/entities/sign.dart';

abstract interface class SignDictionaryRepository {
  Future<List<Sign>> fetchSigns();
}