import 'package:flutter/material.dart';
import '../services/storage_service.dart'; 
import 'detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final StorageService _storageService = StorageService();
  List<dynamic> _favoriteList = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final data = await _storageService.getFavorites();
    setState(() {
      _favoriteList = data;
    });
  }

  Future<void> _removeFavorite(int index) async {
    final removedItem = _favoriteList[index];

    await _storageService.toggleFavorite(removedItem);

    setState(() {
      _favoriteList.removeAt(index);
    });

    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removedItem['title']} removed from favorites'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorite Page"), 
      ),
      body: _favoriteList.isEmpty
          ? const Center(child: Text('Belum ada artikel yang disukai'))
          : ListView.builder(
              itemCount: _favoriteList.length,
              itemBuilder: (context, index) {
                final article = _favoriteList[index];
                
                
                final String uniqueKey = article['id'].toString();

                return Dismissible(
                  key: Key(uniqueKey), 
                  direction: DismissDirection.endToStart, 
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    _removeFavorite(index);
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: Image.network(
                        article['image_url'] ?? '', 
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image),
                      ),
                      title: Text(
                        article['title'] ?? 'No Title',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(article['news_site'] ?? '-'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(article: article),
                          ),
                        ).then((_) {
                          _loadFavorites(); 
                        });
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}