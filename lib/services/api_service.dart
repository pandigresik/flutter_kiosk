import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/service.dart';
import '../models/queue.dart';
import 'database_service.dart';

class ApiService {
  static String baseUrl = 'http://localhost:8080'; // Ganti dengan URL server Anda
  
  static Future<void> updateBaseUrl() async {
    final dbService = DatabaseService.instance;
    final serverUrl = await dbService.getSetting('server_url');
    if (serverUrl != null) {
      baseUrl = serverUrl;
    }
  }
  
  static Future<void> updateBaseUrlWithUrl(String url) async {
    final dbService = DatabaseService.instance;
    await dbService.saveSetting('server_url', url);
    baseUrl = url;
  }
  
  static Future<List<Service>> getServices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/services'));
      
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Service.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load services: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error connecting to server: $e');
    }
  }
  
  static Future<Queue> createQueue(int serviceId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/queue'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'service_id': serviceId,
        }),
      );
      
      if (response.statusCode == 201) {
        return Queue.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create queue: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating queue: $e');
    }
  }
  
  static Future<String> generateQRCode(int queueId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/qrcode/$queueId'));
      
      if (response.statusCode == 200) {
        // Return base64 encoded image
        return base64.encode(response.bodyBytes);
      } else {
        throw Exception('Failed to generate QR code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error generating QR code: $e');
    }
  }
  
  static Future<bool> syncServices() async {
    try {
      await updateBaseUrl();
      
      final response = await http.get(Uri.parse('$baseUrl/api/services'));
      
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        List<Service> services = data.map((json) => Service.fromJson(json)).toList();
        
        // Save to local database
        final dbService = DatabaseService.instance;
        await dbService.saveServices(services);
        await dbService.updateLastSyncTime();
        
        return true;
      } else {
        throw Exception('Failed to sync services: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error syncing services: $e');
    }
  }
  
  static Future<bool> testConnection() async {
    try {
      await updateBaseUrl();
      
      final response = await http.get(Uri.parse('$baseUrl/api/health'));
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}