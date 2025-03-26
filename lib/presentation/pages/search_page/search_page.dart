import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/search_result_item.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<SearchResultItem> _searchResultItems = [
    SearchResultItem(
      name: 'name',
      address: 'address',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
    ),
    SearchResultItem(
      name: 'name',
      address: 'address',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
    ),
    SearchResultItem(
      name: 'name',
      address: 'address',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
    ),
    SearchResultItem(
      name: 'name',
      address: 'address',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/weclimbrevive.firebasestorage.app/o/climbingGymProfileImage%2Fdaeguclimb.jpg?alt=media&token=af5b3aaa-713f-4a21-9d4e-3e7007647538',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: EdgeInsets.only(left: 4.0, right: 16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: '검색어를 입력해 주세요.',
              hintStyle: TextStyle(color: Colors.grey[500]),
              prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
              suffixIcon: IconButton(
                icon: Icon(Icons.close, color: Colors.grey[500]),
                onPressed: () => _searchController.clear(),
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 12.0,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.black),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.black),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.black),
              ),
            ),
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: _searchResultItems.length,
        itemBuilder: (context, index) {
          return _searchResultItems[index];
        },
      ),
    );
  }
}
