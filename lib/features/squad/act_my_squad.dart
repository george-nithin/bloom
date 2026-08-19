import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import 'bestie_circle_screen.dart';
import 'package:provider/provider.dart';

class MySquadScreen extends StatelessWidget {

  const MySquadScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return BestieCircleScreen();
  }
}
