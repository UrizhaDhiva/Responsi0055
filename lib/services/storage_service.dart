import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  
  static const String _key = 'favorite_news';

  
  Future<List<dynamic>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedList = prefs.getStringList(_key) ?? [];
    
    return savedList.map((item) => jsonDecode(item)).toList();
  }

  Future<bool> isFavorite(Map<String, dynamic> article) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedList = prefs.getStringList(_key) ?? [];
    
  
    int currentId = article['id'];

    for (var itemString in savedList) {
       Map<String, dynamic> item = jsonDecode(itemString);
       
       if (item['id'] == currentId) {
         return true; 
       }
    }
    return false; 
  }

  Future<void> toggleFavorite(Map<String, dynamic> article) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_key) ?? [];
    
    int currentId = article['id'];
    int indexFound = -1;

    
    for (int i = 0; i < savedList.length; i++) {
       Map<String, dynamic> item = jsonDecode(savedList[i]);
       if (item['id'] == currentId) {
         indexFound = i; 
         break;
       }
    }

    if (indexFound != -1) {
      
      savedList.removeAt(indexFound);
    } else {
      
      savedList.add(jsonEncode(article));
    }
    await prefs.setStringList(_key, savedList);
  }
}