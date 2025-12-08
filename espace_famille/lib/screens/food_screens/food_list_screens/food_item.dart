import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:flutter/material.dart';

class FoodItem extends StatefulWidget {
  final FoodsContext foodsContext;
  final Food food;
  final void Function() onTap;
  final void Function() onLongPress;
  const FoodItem({
    super.key,
    required this.foodsContext,
    required this.food,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<FoodItem> createState() => _FoodItemState();
}

class _FoodItemState extends State<FoodItem> {
  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        color: widget.food.isPurchased
            ? (isDarkMode ? Colors.black : Colors.grey.withOpacity(0.1))
            : (isDarkMode ? Colors.grey.withOpacity(0.1) : Colors.white),
        elevation: widget.food.isPurchased ? 0 : 1,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClickableImageDisplay(
                imageUrl: widget.food.imgUrl,
                onImageSave: (foodImageFile) => FoodService().updateFoodImage(
                  food: widget.food,
                  foodImageFile: foodImageFile,
                  foodsContext: widget.foodsContext,
                ),
                connectionState: widget.foodsContext.connectionCheck,
              ),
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
                    Row(
                      children: [
                        ImageDisplay(imageUrl: widget.food.ownerImgUrl, size: 20, ovalShaped: true),
                        const SizedBox(width: 8),
                        Text(Helpers().displayTimeDuration(widget.food.dateAdded)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    await FoodService().setPurchasedFood(food: widget.food, foodsContext: widget.foodsContext);
                  },

                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: widget.food.isPurchased ? Colors.green.shade600 : Colors.red.withOpacity(0.6),
                      shape: BoxShape.circle,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
