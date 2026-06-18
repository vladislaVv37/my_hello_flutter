import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class CalendarEvent {
  final String id;
  final String summary;
  final DateTime start;
  final DateTime end;

  CalendarEvent({
    required this.id,
    required this.summary,
    required this.start,
    required this.end,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] ?? '',
      summary: json['summary'] ?? 'Без назви',
      start: DateTime.parse(
          json['start']['dateTime'] ?? json['start']['date']),
      end: DateTime.parse(
          json['end']['dateTime'] ?? json['end']['date']),
    );
  }
}

class CalendarService {
  String? _accessToken;

  void setAccessToken(String token) {
    _accessToken = token;
  }

  bool get isAuthorized => _accessToken != null;

  Future<List<CalendarEvent>> getEvents() async {
    if (_accessToken == null) return [];

    final now = DateTime.now();
    final timeMin = now.toIso8601String();
    final timeMax = now.add(const Duration(days: 30)).toIso8601String();

    final url = Uri.parse(
      'https://www.googleapis.com/calendar/v3/calendars/primary/events'
      '?timeMin=$timeMin&timeMax=$timeMax&orderBy=startTime&singleEvents=true',
    );

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $_accessToken',
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['items'] as List<dynamic>? ?? [];
      return items.map((e) => CalendarEvent.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> addTaskToCalendar(Task task) async {
    if (_accessToken == null) return false;

    final startTime = task.deadline ?? DateTime.now().add(const Duration(hours: 1));
    final endTime = startTime.add(const Duration(hours: 1));

    final url = Uri.parse(
      'https://www.googleapis.com/calendar/v3/calendars/primary/events',
    );

    final body = jsonEncode({
      'summary': task.title,
      'description': task.description,
      'start': {'dateTime': startTime.toIso8601String()},
      'end': {'dateTime': endTime.toIso8601String()},
    });

    final response = await http.post(url,
      headers: {
        'Authorization': 'Bearer $_accessToken',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<bool> deleteEvent(String eventId) async {
    if (_accessToken == null) return false;

    final url = Uri.parse(
      'https://www.googleapis.com/calendar/v3/calendars/primary/events/$eventId',
    );

    final response = await http.delete(url, headers: {
      'Authorization': 'Bearer $_accessToken',
    });

    return response.statusCode == 204;
  }
}
