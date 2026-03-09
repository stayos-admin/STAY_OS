import 'package:flutter/material.dart';
import 'select_branch_screen.dart';

class PyqNavShell extends StatelessWidget {
  const PyqNavShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const Navigator(
      onGenerateRoute: _onGenerate,
    );
  }

  static Route _onGenerate(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => const SelectBranchScreen(),
    );
  }
}
