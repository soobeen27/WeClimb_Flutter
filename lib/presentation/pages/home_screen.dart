import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:weclimbRevive/core/core.dart';
import 'package:weclimbRevive/presentation/pages/home_page/home_page.dart';
import 'package:weclimbRevive/presentation/pages/profile_page/profile_page.dart';
import 'package:weclimbRevive/presentation/providers/home_screen_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(selectedIndexProvider);
    final List<Widget> pages = [const HomePage(), const ProfilePage()];

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('WeClimb Camera'),
      //   backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      // ),
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.search_outlined),
          //   activeIcon: Icon(Icons.search),
          //   label: 'Search',
          // ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.add_outlined),
          //   activeIcon: Icon(Icons.add),
          //   label: 'Add',
          // ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.notifications_outlined),
          //   activeIcon: Icon(Icons.notifications),
          //   label: 'Notifications',
          // ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: selectedIndex,
        selectedItemColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        onTap:
            (index) => ref.read(selectedIndexProvider.notifier).state = index,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        enableFeedback: false,
        backgroundColor: AppColors.systemBackground,
      ),
    );
  }
}
