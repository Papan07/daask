import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/weekly_timetable.dart';
import '../state/study_store.dart';
import '../theme/bandra_theme.dart';
import '../widgets/add_task_sheet.dart';
import 'calendar_screen.dart';
import 'progress_screen.dart';
import 'timetable_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final StudyStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  DateTime _selectedDate = normalizeDate(DateTime.now());

  Future<void> _openAddTaskSheet() async {
    final result = await showAddTaskSheet(
      context,
      initialDate: _selectedDate,
    );
    if (result == null) return;
    await widget.store.addCustomTask(
      result.startDate,
      endDate: result.endDate,
      title: result.title,
      subject: result.subject,
      durationMinutes: result.durationMinutes,
      category: result.category,
      subtitle: result.subtitle,
    );
    if (!mounted) return;
    final rangeDays = result.endDate.difference(result.startDate).inDays + 1;
    setState(() {
      _selectedDate = result.startDate;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          rangeDays == 1
              ? 'Added "${result.title}"'
              : 'Added "${result.title}" for $rangeDays days',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _jumpToDate(DateTime date) {
    setState(() {
      _selectedDate = normalizeDate(date);
      _selectedIndex = 0;
    });
  }

  String get _appBarTitle {
    switch (_selectedIndex) {
      case 0:
        return 'Daily Plan';
      case 1:
        return 'Study Calendar';
      case 2:
        return 'Weekly Timetable';
      default:
        return 'Progress';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final screens = [
          TodayScreen(
            store: widget.store,
            selectedDate: _selectedDate,
            onDateChanged: (d) =>
                setState(() => _selectedDate = normalizeDate(d)),
            onAddTaskPressed: _openAddTaskSheet,
          ),
          CalendarScreen(
            store: widget.store,
            selectedDate: _selectedDate,
            onDateChanged: (d) =>
                setState(() => _selectedDate = normalizeDate(d)),
            onAddTaskPressed: _openAddTaskSheet,
          ),
          TimetableScreen(
            store: widget.store,
            selectedDate: _selectedDate,
            onJumpToDate: _jumpToDate,
          ),
          ProgressScreen(
            store: widget.store,
            selectedDate: _selectedDate,
            onDateChanged: (d) =>
                setState(() => _selectedDate = normalizeDate(d)),
          ),
        ];

        final isWide = MediaQuery.of(context).size.width >= 760;
        final isDark = widget.store.isDarkMode;
        final overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarContrastEnforced: false,
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: Scaffold(
          appBar: AppBar(
            title: Text(
              _appBarTitle,
              style: bricolageStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
            actions: [
              // Light / Dark mode toggle
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Tooltip(
                  message: widget.store.isDarkMode
                      ? 'Switch to light mode'
                      : 'Switch to dark mode',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: widget.store.toggleDarkMode,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: bandraBox(
                        color: p.surface,
                        radius: 12,
                        borderWidth: 1.8,
                        shadowOffset: 2,
                        borderColor: p.border,
                        shadowColor: p.shadow,
                      ),
                      child: Icon(
                        widget.store.isDarkMode
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 20,
                        color: p.isDark
                            ? BandraColors.marigold
                            : BandraColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Tooltip(
                  message: 'Add task',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _openAddTaskSheet,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: bandraBox(
                        color: BandraColors.marigold,
                        radius: 12,
                        borderWidth: 1.8,
                        shadowOffset: 2,
                        borderColor: p.border,
                        shadowColor: p.shadow,
                      ),
                      child: const Icon(
                        Icons.add_task_rounded,
                        size: 20,
                        color: BandraColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: DottedPaperBackground(
            child: SafeArea(
              top: false,
              bottom: false,
              child: isWide
                  ? Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: p.chrome,
                            border: Border(
                              right: BorderSide(color: p.border, width: 2),
                            ),
                          ),
                          child: SafeArea(
                            top: false,
                            right: false,
                            child: NavigationRail(
                              selectedIndex: _selectedIndex,
                              labelType: NavigationRailLabelType.all,
                              onDestinationSelected: (index) =>
                                  setState(() => _selectedIndex = index),
                              destinations: const [
                                NavigationRailDestination(
                                  icon: Icon(Icons.today_outlined),
                                  selectedIcon: Icon(Icons.today_rounded),
                                  label: Text('Today'),
                                ),
                                NavigationRailDestination(
                                  icon: Icon(Icons.calendar_month_outlined),
                                  selectedIcon:
                                      Icon(Icons.calendar_month_rounded),
                                  label: Text('Calendar'),
                                ),
                                NavigationRailDestination(
                                  icon: Icon(Icons.table_chart_outlined),
                                  selectedIcon: Icon(Icons.table_chart_rounded),
                                  label: Text('Timetable'),
                                ),
                                NavigationRailDestination(
                                  icon: Icon(Icons.insights_outlined),
                                  selectedIcon: Icon(Icons.insights_rounded),
                                  label: Text('Progress'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(child: screens[_selectedIndex]),
                      ],
                    )
                  : screens[_selectedIndex],
            ),
          ),
          floatingActionButton: Container(
            decoration: bandraBox(
              color: BandraColors.marigold,
              radius: 999,
              borderWidth: 2,
              shadowOffset: 4,
              borderColor: p.border,
              shadowColor: p.shadow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: _openAddTaskSheet,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        color: BandraColors.ink,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Add task',
                        style: bricolageStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: BandraColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : Container(
                  decoration: BoxDecoration(
                    color: p.chrome,
                    border: Border(
                      top: BorderSide(color: p.border, width: 2),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _selectedIndex = index),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.today_outlined),
                        selectedIcon: Icon(Icons.today_rounded),
                        label: 'Today',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.calendar_month_outlined),
                        selectedIcon: Icon(Icons.calendar_month_rounded),
                        label: 'Calendar',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.table_chart_outlined),
                        selectedIcon: Icon(Icons.table_chart_rounded),
                        label: 'Timetable',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.insights_outlined),
                        selectedIcon: Icon(Icons.insights_rounded),
                        label: 'Progress',
                      ),
                    ],
                  ),
                ),
          ),
        );
      },
    );
  }
}
