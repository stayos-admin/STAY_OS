import 'package:flutter/material.dart';
import 'select_branch_screen.dart';

class PyqNavigator extends StatelessWidget {
  const PyqNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => const SelectBranchScreen(),
        );
      },
    );
  }
}
