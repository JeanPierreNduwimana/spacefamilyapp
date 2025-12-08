import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/screens/food_screens/food_detail_dialog.dart';
import 'package:espace_famille/screens/food_screens/food_list_screens/food_item.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/material.dart';

class DismissibleFoodItem extends StatefulWidget {
  final Food food;
  final FoodsContext foodsContext;
  final void Function() onLongPress;
  const DismissibleFoodItem({super.key, required this.food, required this.foodsContext, required this.onLongPress});

  @override
  State<DismissibleFoodItem> createState() => _DismissibleFoodItemState();
}

class _DismissibleFoodItemState extends State<DismissibleFoodItem> {
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(widget.food.name),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 18),
        color: Colors.greenAccent,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 10.0),
        child: const Icon(Icons.bookmark, color: Colors.white, size: 36),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(vertical: 18),
        color: Colors.red.withOpacity(0.6),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // slide to the right -> adds food to savedFoods
          await FoodService().addToSavedFoodList(food: widget.food, foodsContext: widget.foodsContext, context: context);

          return false;
        } else if (direction == DismissDirection.endToStart) {
          // Slide to the left -> deletes food
          bool? result = await MessageDisplay.showYesOrNoDialog(context, 'Supprimer cette aliment');
          if (result != null && result) {
            return true;
          }
        }
        return null;
      },
      onDismissed: (direction) async {
        await FoodService().deleteFood(food: widget.food, foodsContext: widget.foodsContext);
      },
      child: FoodItem(
        foodsContext: widget.foodsContext,
        food: widget.food,
        onTap: () => FoodDetailDialog(food: widget.food, foodsContext: widget.foodsContext).show(),
        onLongPress: widget.onLongPress,
      ),
    );
  }
}
