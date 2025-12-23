import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:flutter/material.dart';

class FlyerFoodsList extends StatefulWidget {
  const FlyerFoodsList({super.key});

  @override
  State<FlyerFoodsList> createState() => _FlyerFoodsListState();
}

class _FlyerFoodsListState extends State<FlyerFoodsList> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SharedAppBar(title: "Rabais en circulaire"),
      body: Center(child: Text("Flyer Foods List Page")),
    );
  }
}
