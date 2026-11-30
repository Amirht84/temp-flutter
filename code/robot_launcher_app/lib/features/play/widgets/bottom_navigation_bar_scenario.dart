import 'package:flutter/material.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';

class BottomScenarioButton extends StatelessWidget {
  const BottomScenarioButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(24),
      ),
      child: Container(
        color: Palet.secondBackground,
        child: SafeArea(
          top: false,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: 80,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.file_copy,
                    size: 28,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SAVE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}