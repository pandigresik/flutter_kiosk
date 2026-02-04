import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class ConsumerWidget<T> extends StatelessWidget {
  final WidgetRef ref;
  
  const ConsumerWidget({Key? key, required this.ref}) : super(key: key);
  
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return build(context, ref, child);
      },
    );
  }
}