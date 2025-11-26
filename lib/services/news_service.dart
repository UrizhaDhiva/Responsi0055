import 'dart:convert';
import 'package:http/http.dart' as http; 

class NewsService {
  
  final String _baseUrl = 'https://api.spaceflightnewsapi.net/v4/';

  
  
  Future<List<dynamic>> fetchNewsData(String category) async {
    try {
      
      
      final response = await http.get(Uri.parse('$_baseUrl$category/'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data['results']; 
      } else {
        throw Exception('Gagal mengambil data dari server');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }
}