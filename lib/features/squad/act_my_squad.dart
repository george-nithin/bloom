import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import 'bestie_circle_screen.dart';

class MySquadScreen extends StatelessWidget {
  final BloomState state;

  const MySquadScreen({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BestieCircleScreen(state: state);
  }
}
