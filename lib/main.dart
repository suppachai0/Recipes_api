import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(RecipeApp());
}

class RecipeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'สูตรอาหารจาก DummyJSON',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: RecipeListPage(),
    );
  }
}

class RecipeListPage extends StatefulWidget {
  @override
  _RecipeListPageState createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  List recipes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRecipes();
  }

  Future<void> fetchRecipes() async {
    final url = Uri.parse('https://dummyjson.com/recipes?limit=10');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        recipes = data['recipes'];
        isLoading = false;
      });
    } else {
      throw Exception('โหลดข้อมูลไม่สำเร็จ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('🍽️ สูตรอาหาร')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    leading: Image.network(
                      recipe['image'],
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                    title: Text(recipe['name']),
                    subtitle: Text('ประเภท: ${recipe['cuisine']}'),
                    onTap: () {
                      // เพิ่มได้: แสดงรายละเอียดเพิ่มเติม
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(recipe['name']),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ความยาก: ${recipe['difficulty']}'),
                              Text('แคลอรี่: ${recipe['caloriesPerServing']}'),
                              Text(
                                'เวลาเตรียม: ${recipe['prepTimeMinutes']} นาที',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
