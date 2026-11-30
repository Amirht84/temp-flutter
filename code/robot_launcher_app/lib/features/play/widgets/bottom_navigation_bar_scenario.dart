import 'package:flutter/material.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';

// class BottomNavigationBarScenario extends StatelessWidget {
//   const BottomNavigationBarScenario({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//   });

//   final int currentIndex;
//   final ValueChanged<int> onTap;

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//       child: NavigationBar(
//         backgroundColor: Palet.secondBackground,
//         selectedIndex: currentIndex,
//         indicatorColor: Palet.pressed,
//         onDestinationSelected: onTap,
//         destinations: const [
//           NavigationDestination(icon: Icon(Icons.play_arrow), label: 'PLAY'),
//         ],
//       ),
//     );
//   }
// }


// class BottomScenarioButton extends StatelessWidget {
//   const BottomScenarioButton({
//     super.key,
//     required this.onPressed,
//   });

//   final VoidCallback onPressed;

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.vertical(
//         top: Radius.circular(24),
//       ),
//       child: Container(
//         color: Palet.secondBackground,
//         padding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 12,
//         ),
//         child: SafeArea(
//           top: false,
//           child: SizedBox(
//             width: double.infinity,
//             height: 56,
//             child: FilledButton.icon(
//               onPressed: onPressed,
//               icon: const Icon(Icons.play_arrow),
//               label: const Text('PLAY'),
//               style: FilledButton.styleFrom(
//                 backgroundColor: Palet.pressed,
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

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