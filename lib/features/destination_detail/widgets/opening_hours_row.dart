import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/destination.dart';

class OpeningHoursRow extends StatelessWidget {
  const OpeningHoursRow({super.key, required this.hours});

  final OpeningHours hours;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              hours.day,
              style: const TextStyle(
                color: AppColors.blue,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            hours.time,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
