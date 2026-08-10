import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/track_request_model.dart';
import '../../data/services/api_service.dart';

final apiServiceProvider = Provider((ref) => ApiService());

class TrackRequestNotifier
    extends StateNotifier<AsyncValue<TrackRequestModel?>> {
  final ApiService _apiService;

  TrackRequestNotifier(this._apiService) : super(const AsyncValue.data(null));

  Future<void> trackRequest(String trackingId) async {
    state = const AsyncValue.loading();
    try {
      final result = await _apiService.trackRequest(trackingId);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final trackRequestProvider =
    StateNotifierProvider<TrackRequestNotifier, AsyncValue<TrackRequestModel?>>(
      (ref) {
        return TrackRequestNotifier(ref.read(apiServiceProvider));
      },
    );
