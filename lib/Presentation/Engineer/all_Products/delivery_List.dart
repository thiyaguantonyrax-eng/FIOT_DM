import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Delivery_List_Table extends ConsumerStatefulWidget {
  const Delivery_List_Table({super.key});

  @override
  ConsumerState<Delivery_List_Table> createState() => _Delivery_List_TableState();
}

class _Delivery_List_TableState extends ConsumerState<Delivery_List_Table> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(child: Text("FUTURE IMPLEMENT",style: TextStyle(color: Colors.blueGrey,fontSize: 18,fontWeight: FontWeight.bold)))
      ],
    );
  }
}