import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service.dart';
import '../services/database_service.dart';

final servicesProvider = AsyncNotifierProvider<ServicesNotifier, List<Service>>(() {
  return ServicesNotifier();
});

class ServicesNotifier extends AsyncNotifier<List<Service>> {
  final DatabaseService _databaseService = DatabaseService.instance;

  @override
  FutureOr<List<Service>> build() async {
    return await loadServices();
  }

  Future<List<Service>> loadServices() async {
    state = const AsyncValue.loading(); // Show loading state

    try {
      // Try to get from local database first
      final localServices = await _databaseService.getServices();
      if (localServices.isNotEmpty) {
        state = AsyncValue.data(localServices);
        return localServices;
      }

      // If no local services, try to sync from server
      // This would require API service implementation
      final emptyList = <Service>[];
      state = AsyncValue.data(emptyList);
      return emptyList;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> syncServices(List<Service> services) async {
    try {
      await _databaseService.saveServices(services);
      state = AsyncValue.data([...services]); // Using spread operator to create a new list
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  bool get isLoading => state.isLoading;
}