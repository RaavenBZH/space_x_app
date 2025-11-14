import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:space_x_app/models/launch.dart';

class LaunchService {
  static const String _baseUrl = 'https://api.spacexdata.com/v4/launches';

  Future<List<Launch>> fetchLaunches() async {
    final url = Uri.parse(_baseUrl);
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final List<dynamic> data = json.decode(res.body);
      final launches = data.map((e) => Launch.fromJson(e)).toList();
      // Tri du plus récent au plus ancien
      launches.sort((a, b) => b.dateUtc.compareTo(a.dateUtc));
      return launches;
    } else {
      throw Exception('Erreur HTTP ${res.statusCode}');
    }
  }
}