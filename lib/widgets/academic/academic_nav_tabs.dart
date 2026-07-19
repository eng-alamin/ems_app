import 'package:flutter/material.dart';
import '../../screens/admin/academic/class_screen.dart';
import '../../screens/admin/academic/section_screen.dart';
import '../../screens/admin/academic/subject_screen.dart';
import '../../screens/admin/academic/group_screen.dart';

/// Identifies which Academic sub-module tab is currently active, so the
/// nav bar can highlight it and skip re-navigating to the same screen.
enum AcademicTab { classes, sections, subjects, groups }

/// Horizontal quick-switch tab bar shown at the top of every Academic
/// structure screen (Class / Section / Subjects / Groups), mirroring the
/// web app's toolbar links. Tapping a tab replaces the current screen so
/// the back stack doesn't grow with every switch.
class AcademicNavTabs extends StatelessWidget {
  final AcademicTab current;

  const AcademicNavTabs({super.key, required this.current});

  void _go(BuildContext context, AcademicTab tab) {
    if (tab == current) return;

    late final Widget screen;
    switch (tab) {
      case AcademicTab.classes:
        screen = const ClassScreen();
        break;
      case AcademicTab.sections:
        screen = const SectionScreen();
        break;
      case AcademicTab.subjects:
        screen = const SubjectScreen();
        break;
      case AcademicTab.groups:
        screen = const GroupScreen();
        break;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget _tab(BuildContext context, AcademicTab tab, IconData icon, String label) {
    final isActive = tab == current;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: OutlinedButton.icon(
        onPressed: () => _go(context, tab),
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          backgroundColor: isActive ? scheme.inverseSurface : null,
          foregroundColor: isActive ? scheme.onInverseSurface : scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _tab(context, AcademicTab.classes, Icons.class_outlined, 'Class'),
          _tab(context, AcademicTab.sections, Icons.border_all, 'Section'),
          _tab(context, AcademicTab.subjects, Icons.subject_outlined, 'Subjects'),
          _tab(context, AcademicTab.groups, Icons.groups_outlined, 'Groups'),
        ],
      ),
    );
  }
}