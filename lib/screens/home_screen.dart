import 'package:flutter/material.dart';
import '../services/news_service.dart'; 
import 'detail_screen.dart';
import 'favorite_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username; 

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  
  List<dynamic> _artikelList = [];
  bool _isLoading = true;
  
  
  String _currentCategory = 'articles'; 

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true; 
    });

    try {
      
      final data = await NewsService().fetchNewsData(_currentCategory);
      
      setState(() {
        _artikelList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error: $e");
    }
  }

  
  void _changeCategory(String category) {
    setState(() {
      _currentCategory = category;
    });
    _fetchData(); 
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    Widget homeContent = Column(
      children: [
        
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildCategoryButton('articles', 'Articles'),
              _buildCategoryButton('blogs', 'Blogs'),
              _buildCategoryButton('reports', 'Reports'),
            ],
          ),
        ),

      
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _artikelList.length,
                  itemBuilder: (context, index) {
                    final item = _artikelList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        
                        leading: SizedBox(
                          width: 80,
                          height: 80,
                          child: Image.network(
                            item['image_url'] ?? '', 
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, _) => const Icon(Icons.broken_image),
                          ),
                        ),
                        
                        title: Text(
                          item['title'] ?? 'No Title',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        
                        subtitle: Text(item['news_site'] ?? '-'),
                        
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite_border),
                          onPressed: () {
                             
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(article: item),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );

    final List<Widget> pages = [
      homeContent,         
      const FavoriteScreen(), 
    ];

    return Scaffold(
      appBar: AppBar(
        
        title: Text('Selamat datang, ${widget.username}'), 
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.purple,
        onTap: _onItemTapped,
      ),
    );
  }

  
  Widget _buildCategoryButton(String key, String label) {
    bool isSelected = _currentCategory == key;
    return ElevatedButton(
      onPressed: () => _changeCategory(key),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.purple : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
      ),
      child: Text(label),
    );
  }
}