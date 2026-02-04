import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service.dart';
import '../services/database_service.dart';

final servicesProvider = StateNotifierProvider<List<Service>>((ref) {
  return ServicesNotifier(ref);
});

class ServicesNotifier extends StateNotifier<List<Service>> {
  ServicesNotifier(this.ref) : super([]);

  final DatabaseService _databaseService = DatabaseService.instance;
  bool _isLoading = false;

  Future<void> loadServices() async {
    _isLoading = true;
    state = [];
    
    try {
      // Try to get from local database first
      final localServices = await _databaseService.getServices();
      if (localServices.isNotEmpty) {
        state = localServices;
        _isLoading = false;
        return;
      }
      
      // If no local services, try to sync from server
      // This would require API service implementation
      state = [];
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
    }
  }

  Future<void> syncServices(List<Service> services) async {
    try {
      await _databaseService.saveServices(services);
      state = services;
    } catch (e) {
      // Handle error
    }
  }

  bool get isLoading => _isLoading;
}