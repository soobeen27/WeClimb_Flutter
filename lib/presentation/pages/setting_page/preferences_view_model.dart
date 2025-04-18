import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'preferences_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PreferencesViewModel extends Notifier<void> {
  late final Ref _ref;

  @override
  void build() {
    _ref = ref;
  }

  Future<void> signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }
}

final preferencesViewModelProvider =
    NotifierProvider<PreferencesViewModel, void>(() => PreferencesViewModel());

class PreferencesPage extends ConsumerWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preferences'),
      ),
      body: ListView(
        children: [
          _buildListTile(context, '로그아웃', onTap: () {
            ref.read(preferencesViewModelProvider.notifier).signOut(context);
          }),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(title),
      onTap: onTap,
    );
  }
}