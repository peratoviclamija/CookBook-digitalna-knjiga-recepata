import 'package:flutter/material.dart';
import '../widgets/placeholder_screen.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'Sedmični planer', icon: Icons.calendar_month);
}