import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:flutter/material.dart';

class SelectableFoodItem extends StatefulWidget {
  final Food food;
  final List<Food> selectedFoodList;
  final ValueChanged<bool?> onChangeSelect;
  const SelectableFoodItem({super.key, required this.food, required this.selectedFoodList, required this.onChangeSelect});

  @override
  State<SelectableFoodItem> createState() => _SelectableFoodItemState();
}

class _SelectableFoodItemState extends State<SelectableFoodItem> {
  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    bool isFoodCardSelected = widget.selectedFoodList.contains(widget.food);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      color: widget.food.isPurchased
          ? (isDarkMode ? Colors.black : Colors.redAccent.withOpacity(0.06))
          : (isDarkMode ? Colors.grey.withOpacity(0.08) : Colors.white),
      elevation: widget.food.isPurchased ? 0 : 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: Colors.redAccent.withOpacity(0.18),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Checkbox(
              side: const BorderSide(color: Colors.redAccent, width: 2),
              activeColor: Colors.redAccent,
              checkColor: Colors.white, // color of the check mark
              value: isFoodCardSelected,
              onChanged: widget.onChangeSelect,
            ),
            ImageDisplay(imageUrl: widget.food.imgUrl),
            SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.food.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        ImageDisplay(imageUrl: widget.food.imgUrl, size: 20, ovalShaped: true),
                        const SizedBox(width: 8),
                        Text(
                          Helpers().displayTimeDuration(widget.food.dateAdded),
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.food.isPurchased
                        ? [Colors.green.shade400, Colors.green.shade600]
                        : [Colors.redAccent.shade100, Colors.red.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(widget.food.isPurchased ? 0.0 : 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: widget.food.isPurchased
                    ? Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(Icons.check_sharp, color: Colors.white),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            widget.food.quantity == 0 ? '-' : widget.food.quantity.toString(),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            S.of(context).labelQuantityShorted,
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
