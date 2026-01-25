import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:http/http.dart' as http;
import '../models/task_exam.dart';

class GoogleCalendarService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '298188276637-1mhhj0408co7vn8km657sm39aji7uvhd.apps.googleusercontent.com',
    scopes: [gcal.CalendarApi.calendarReadonlyScope],
  );

  Future<GoogleSignInAccount?> signIn() async {
    return _googleSignIn.signIn();
  }

  Future<GoogleSignInAccount?> signInSilently() async {
    return _googleSignIn.signInSilently();
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  Future<List<TaskExam>> fetchEvents(DateTime start, DateTime end) async {
    final account = await _googleSignIn.signInSilently();
    if (account == null) return [];
    final headers = await account.authHeaders;
    final client = _GoogleAuthClient(headers);
    final api = gcal.CalendarApi(client);

    final calendars = await api.calendarList.list();
    final List<TaskExam> eventsOut = [];

    for (final entry in calendars.items ?? []) {
      final calId = entry.id;
      if (calId == null) continue;
      final events = await api.events.list(
        calId,
        timeMin: start.toUtc(),
        timeMax: end.toUtc(),
        singleEvents: true,
        orderBy: 'startTime',
      );
      for (final e in events.items ?? []) {
        final startDt = e.start?.dateTime ?? e.start?.date;
        if (startDt == null) continue;
        final title = e.summary ?? '(Sin título)';
        eventsOut.add(TaskExam(
          id: 'google_${e.id ?? title}_${startDt.millisecondsSinceEpoch}',
          title: title,
          description: e.description ?? '',
          dateTime: startDt.toLocal(),
          isExam: true,
          courseId: null,
        ));
      }
    }

    return eventsOut;
  }
}

class _GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();
  _GoogleAuthClient(this._headers);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}
