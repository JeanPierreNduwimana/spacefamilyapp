import 'package:flutter/material.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';

class RatingStarsWidget extends StatelessWidget {
  final double numberOfStarsToShow;
  final bool showNumberOfStarsLabel;
  const RatingStarsWidget(
      {super.key,
      required this.numberOfStarsToShow,
      required this.showNumberOfStarsLabel});

  @override
  Widget build(BuildContext context) {
    return RatingStars(
      value: numberOfStarsToShow,
      starBuilder: (index, color) => Icon(
        Icons.star,
        color:
            index < numberOfStarsToShow ? Colors.yellow.shade700 : Colors.grey,
      ),
      starCount: 5,
      starSize: 20,
      valueLabelColor: const Color(0xff9b9b9b),
      valueLabelTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w400,
          fontStyle: FontStyle.normal,
          fontSize: 12.0),
      valueLabelRadius: 10,
      maxValue: 5,
      starSpacing: 2,
      maxValueVisibility: true,
      valueLabelVisibility: showNumberOfStarsLabel,
      animationDuration: const Duration(milliseconds: 1000),
      valueLabelPadding: const EdgeInsets.symmetric(vertical: 1, horizontal: 8),
      valueLabelMargin: const EdgeInsets.only(right: 8),
      starOffColor: const Color(0xffe7e8ea),
      starColor: Colors.yellow,
    );
  }
}
