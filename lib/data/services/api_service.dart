import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/constants.dart';
import '../models/track_request_model.dart';

class ApiService {
  final _supabase = Supabase.instance.client;

  Future<List<dynamic>> getNews() async {
    try {
      final response = await _supabase
          .from('News')
          .select()
          .eq('published', true)
          .order('createdAt', ascending: false);
      return response;
    } catch (e) {
      print('Error fetching news from Supabase: $e');
      return [];
    }
  }

  Future<List<dynamic>> getAnnouncements() async {
    try {
      final response = await _supabase
          .from('Announcement')
          .select()
          .eq('active', true)
          .order('priority', ascending: false)
          .order('createdAt', ascending: false);
      return response;
    } catch (e) {
      print('Error fetching announcements from Supabase: $e');
      return [];
    }
  }

  Future<List<dynamic>> getEmergencyNumbers() async {
    try {
      final response = await _supabase
          .from('EmergencyNumber')
          .select()
          .order('order', ascending: true);
      return response;
    } catch (e) {
      print('Error fetching emergency numbers from Supabase: $e');
      return [];
    }
  }

  Future<String?> submitAidRequest(Map<String, dynamic> data) async {
    try {
      // Check for existing pending or processing requests for the same phone number
      // Exception: allow the developer's phone number to bypass this check for testing.
      if (!data['phone'].toString().contains('01069131699')) {
        final existingRequests = await _supabase
            .from('AidRequest')
            .select('id')
            .eq('phone', data['phone'])
            .inFilter('status', ['pending', 'processing']);

        if (existingRequests.isNotEmpty) {
          return 'عذراً، لديك طلب قيد المراجعة حالياً. يرجى الانتظار حتى يتم الرد عليه قبل تقديم طلب جديد.';
        }
      }

      await _supabase.from('AidRequest').insert(data);

      // Trigger n8n webhook for WhatsApp notifications
      try {
        final requestId = data['transactionId'] ?? '';
        await http.post(
          Uri.parse('https://admin.yemcoeg.online/webhook/new-aid-request'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'phone': data['phone'],
            'name': data['fullName'],
            'requestId': requestId,
          }),
        );
      } catch (e) {
        print('Error triggering n8n webhook: $e');
      }

      return null; // success
    } catch (e) {
      print('Error submitting aid request to Supabase: $e');
      return e.toString();
    }
  }

  Future<void> registerDeviceToken(String token) async {
    try {
      await _supabase.from('DeviceToken').upsert({
        'token': token,
        'deviceOs': 'android',
      }, onConflict: 'token');
    } catch (e) {
      print('Error registering device token in Supabase: $e');
    }
  }

  Future<String?> uploadImage(Uint8List imageBytes, String fileName) async {
    try {
      final String path = 'aid_requests_images/$fileName';

      await _supabase.storage
          .from('aid_requests')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      // Return public URL
      final publicUrl = _supabase.storage
          .from('aid_requests')
          .getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('Error uploading image to Supabase: $e');
      return null;
    }
  }

  Future<TrackRequestModel?> trackRequest(String trackingId) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}/public/track'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'trackingId': trackingId}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return TrackRequestModel.fromJson(data['request']);
      } else {
        throw Exception(data['error'] ?? 'حدث خطأ غير معروف');
      }
    } catch (e) {
      throw Exception('فشل الاتصال بالخادم: $e');
    }
  }
}
