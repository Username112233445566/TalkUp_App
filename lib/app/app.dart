import 'package:flutter/material.dart';
import '../features/chats/presentation/chats_list_screen.dart';
import '../theme/app_theme.dart';

class TalkUpApp extends StatelessWidget {
  const TalkUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TalkUp',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.dark(),

      home: const ChatsListScreen(),
    );
  }
}