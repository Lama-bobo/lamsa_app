import 'package:lamsa_app/features/live_translation/domain/entities/tracking_frame.dart';

abstract interface class HandTrackingRepository {
  /// بثّ مستمر لإطارات التتبع. الإلغاء يتم بإلغاء الاشتراك في الـ Stream.
  Stream<TrackingFrame> watchFrames();
}