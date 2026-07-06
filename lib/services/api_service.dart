import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl;
  ApiService({required this.baseUrl});

  Future<http.Response> get(String path) async {
    final url = Uri.parse('$baseUrl$path');
    return http.get(url);
  }
}
