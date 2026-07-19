import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../screens/login_screen.dart';

import '../../screens/admin/dashboard.dart';
import '../../screens/admin/inventory/unit_screen.dart';
import '../../screens/admin/inventory/category_screen.dart';
import '../../screens/admin/inventory/product_screen.dart';
import '../../screens/admin/inventory/store_screen.dart';
import '../../screens/admin/inventory/supplier_screen.dart';
import '../../screens/admin/inventory/purchase_list_screen.dart';
import '../../screens/admin/inventory/sale_list_screen.dart';

import '../../screens/admin/employee/employee_list_screen.dart';
import '../../screens/admin/employee/department_screen.dart';
import '../../screens/admin/employee/designation_screen.dart';

import '../../screens/admin/academic/session_screen.dart';
import '../../screens/admin/academic/group_screen.dart';
import '../../screens/admin/academic/subject_screen.dart';
import '../../screens/admin/academic/section_screen.dart';
import '../../screens/admin/academic/class_screen.dart';
import '../../screens/admin/academic/class_assign_screen.dart';
import '../../screens/admin/academic/class_schedule_list_screen.dart';
import '../../screens/admin/academic/class_schedule_create_screen.dart';
import '../../screens/admin/academic/teacher_schedule_screen.dart';

import '../../screens/admin/parent/parent_list_screen.dart';
import '../../screens/admin/parent/parent_form_screen.dart';

import '../../../screens/admin/student/student_list_screen.dart';
import '../../../screens/admin/homework/homework_list_screen.dart';
import '../../../screens/admin/event/event_list_screen.dart';

class AdminDrawer extends StatelessWidget {
  final String currentRoute;

  const AdminDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school,
                    color: Color(0xFF1565C0),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                // Fixed: Flexible + ellipsis so long text never overflows
                // the header Row on narrow drawer widths.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'EMS',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Admin Panel',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildTile(
                  context,
                  icon: Icons.badge,
                  label: 'Dashboard',
                  route: 'admin/dashboard',
                  screen: const Dashboard(),
                ),
                _buildExpansionGroup(
                  context,
                  icon: Icons.inventory_2,
                  label: 'Inventory',
                  children: [
                    _buildTile(
                      context,
                      icon: Icons.shopping_bag,
                      label: 'Products',
                      route: 'admin/inventory/products',
                      screen: const ProductScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.store,
                      label: 'Stores',
                      route: 'admin/inventory/stores',
                      screen: const StoreScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.local_shipping,
                      label: 'Suppliers',
                      route: 'admin/inventory/suppliers',
                      screen: const SupplierScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.shopping_cart,
                      label: 'Purchase List',
                      route: 'admin/inventory/purchase_list',
                      screen: const PurchaseListScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.point_of_sale,
                      label: 'Sale List',
                      route: 'admin/inventory/sale_list',
                      screen: const SaleListScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.straighten,
                      label: 'Units',
                      route: 'admin/inventory/units',
                      screen: const UnitScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.category,
                      label: 'Categories',
                      route: 'admin/inventory/categories',
                      screen: const CategoryScreen(),
                    ),
                  ],
                ),
                _buildExpansionGroup(
                  context,
                  icon: Icons.people,
                  label: 'Employees',
                  children: [
                    _buildTile(
                      context,
                      icon: Icons.badge,
                      label: 'Employee List',
                      route: 'admin/employee_list',
                      screen: EmployeeListScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.account_tree,
                      label: 'Departments',
                      route: 'admin/employee/departments',
                      screen: const DepartmentScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.work,
                      label: 'Designations',
                      route: 'admin/employee/designations',
                      screen: DesignationScreen(),
                    ),
                  ],
                ),
                _buildExpansionGroup(
                  context,
                  icon: Icons.people,
                  label: 'Academic',
                  children: [
                    _buildTile(
                      context,
                      icon: Icons.badge,
                      label: 'Sessions',
                      route: 'admin/academic/sessions',
                      screen: SessionScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.badge,
                      label: 'Class Setup',
                      route: 'admin/academic/classes',
                      screen: const ClassScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.badge,
                      label: 'Class Assign',
                      route: 'admin/academic/class-assigns',
                      screen: const ClassAssignScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.badge,
                      label: 'Class Schedules',
                      route: 'admin/academic/class-schedules',
                      screen: const ClassScheduleListScreen(),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.badge,
                      label: 'Teacher Schedule',
                      route: 'admin/academic/teacher-schedules',
                      screen: const TeacherScheduleScreen(),
                    ),
                  ],
                ),
                _buildTile(
                  context,
                  icon: Icons.badge,
                  label: 'Parents',
                  route: 'admin/parents',
                  screen: const ParentListScreen(),
                ),
                _buildTile(
                  context,
                  icon: Icons.badge,
                  label: 'Students',
                  route: 'admin/students',
                  screen: const StudentListScreen(),
                ),
                _buildTile(
                  context,
                  icon: Icons.badge,
                  label: 'Homeworks',
                  route: 'admin/homeworks',
                  screen: const HomeworkListScreen(),
                ),
                _buildTile(
                  context,
                  icon: Icons.badge,
                  label: 'Events',
                  route: 'admin/events',
                  screen: const EventListScreen(),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Logout',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildExpansionGroup(
    BuildContext context, {
    required IconData icon,
    required String label,
    required List<Widget> children,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.grey[700]),
        title: Text(
          label,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        childrenPadding: const EdgeInsets.only(left: 8),
        children: children,
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
    required Widget? screen,
  }) {
    final bool isActive = currentRoute == route;

    return ListTile(
      leading: Icon(icon, color: isActive ? Colors.blue : Colors.grey[700]),
      title: Text(
        label,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        style: TextStyle(
          color: isActive ? Colors.blue : Colors.black87,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isActive,
      selectedTileColor: Colors.blue.withOpacity(0.08),
      onTap: () {
        Navigator.pop(context); // drawer বন্ধ করো

        if (isActive) return; // একই page হলে কিছু করার দরকার নেই

        if (screen == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label module এখনো বানানো হয়নি')),
          );
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
    );
  }
}