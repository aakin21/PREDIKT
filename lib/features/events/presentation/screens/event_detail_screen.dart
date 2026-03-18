import 'package:flutter/material.dart';

class EventDetailScreen extends StatelessWidget {
  final String id;

  const EventDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Event Detay')),
      body: Center(child: Text('TODO: Event $id')),
    );
  }
}
