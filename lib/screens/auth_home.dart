import 'package:flutter/material.dart';
import '../ads/ad_widgets.dart';
import '../auth/dashboard_parser.dart';
import '../auth/student_portal.dart';
import '../data/seed.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/loading.dart';
import '../widgets/user_avatar.dart';

/// Time-of-day greeting: night <5, morning <12, afternoon <17,
/// evening <21, else night.
String greetingForHour(int hour) {
  if (hour < 5 || hour >= 21) return 'Good night,';
  if (hour < 12) return 'Good morning,';
  if (hour < 17) return 'Good afternoon,';
  return 'Good evening,';
}

class LoginScreen extends StatefulWidget {
  /// Called with the typed university email. The app opens Microsoft
  /// sign-in with it as `login_hint`; the password is typed by the user on
  /// Microsoft's own page and never enters the app.
  final ValueChanged<String> onMicrosoftSignIn;
  final String? authError;
  /// True while the cold-start auto-login attempt runs: shows a short
  /// "Signing you in…" animation instead of the form.
  final bool restoring;
  /// Pre-fills the email field (used right after the first-run setup).
  final String initialEmail;
  const LoginScreen(
      {super.key,
      required this.onMicrosoftSignIn,
      this.authError,
      this.restoring = false,
      this.initialEmail = ''});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  String email = '';
  late final TextEditingController _emailController;
  bool get ok =>
      email.trim().toLowerCase().endsWith('@ucp.edu.pk');

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    email = widget.initialEmail;
    _emailController = TextEditingController(text: widget.initialEmail);
    if (widget.restoring) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(LoginScreen old) {
    super.didUpdateWidget(old);
    if (widget.restoring && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.restoring && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _emailController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final c = AppScope.colorsOf(context);
    final hero = AppScope.paletteOf(context).heroAsset;
    if (widget.restoring) return _restoringView(c, hero);
    return SingleChildScrollView(
      primary: false,
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.46,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset(hero, fit: BoxFit.cover, alignment: const Alignment(0.5, -0.4))),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [c.teal.withValues(alpha: 0.1), Colors.transparent, c.teal],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24, top: 48,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/logo/ucp_logo.png',
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            transform: Matrix4.translationValues(0, -24, 0),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            decoration: BoxDecoration(color: c.cream2, borderRadius: const BorderRadius.vertical(top: Radius.circular(32))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('UCP · The University of Central Punjab',
                    style: body(c, size: 12, weight: FontWeight.w700, color: c.teal)),
                const SizedBox(height: 6),
                Text('Hey, welcome back.', style: display(c, size: 36)),
                const SizedBox(height: 8),
                Text('Sign in with your @ucp.edu.pk email to see your semester.',
                    style: body(c, size: 14, color: c.tealInk.withValues(alpha: 0.6))),
                const SizedBox(height: 16),
                Text('UNIVERSITY EMAIL', style: body(c, size: 12, weight: FontWeight.w600, color: c.tealInk.withValues(alpha: 0.6))),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  onChanged: (v) => setState(() => email = v),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    hintText: 'you@ucp.edu.pk',
                    helperText: 'Use your email ending with @ucp.edu.pk',
                    filled: true, fillColor: c.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.dustSoft, width: 2)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.dustSoft, width: 2)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.teal, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  ),
                ),
                const SizedBox(height: 12),
                if (widget.authError != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.clay.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      widget.authError!,
                      style: body(
                        c,
                        size: 13,
                        weight: FontWeight.w600,
                        color: c.clay,
                      ),
                    ),
                  ),
                if (widget.authError != null) const SizedBox(height: 12),
                ClayButton(
                  label: 'Continue with Microsoft',
                  colors: c,
                  onPressed: ok
                      ? () => widget.onMicrosoftSignIn(email.trim())
                      : null,
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'You sign in on Microsoft — your password never enters this app.',
                    textAlign: TextAlign.center,
                    style: body(
                      c,
                      size: 12,
                      color: c.tealInk.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Short branded wait shown while the app tries the saved session
  /// (validate → silent renew): pulsing UCP badge, spinner, status text.
  Widget _restoringView(AppColors c, String hero) {
    return SingleChildScrollView(
      primary: false,
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.30,
            child: Stack(
              children: [
                Positioned.fill(
                    child: Image.asset(hero,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.5, -0.4))),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.teal.withValues(alpha: 0.1),
                          Colors.transparent,
                          c.teal
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            transform: Matrix4.translationValues(0, -24, 0),
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 64),
            decoration: BoxDecoration(
                color: c.cream2,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(32))),
            child: Column(
              children: [
                ScaleTransition(
                  scale: Tween(begin: 0.92, end: 1.06).animate(
                    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                  ),
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: c.clay,
                            offset: const Offset(0, 6),
                            blurRadius: 0),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo/ucp_logo.png',
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Signing you in…', style: display(c, size: 24)),
                const SizedBox(height: 8),
                Text('Checking your saved session securely.',
                    style: body(c,
                        size: 14,
                        color: c.tealInk.withValues(alpha: 0.6))),
                const SizedBox(height: 24),
                const ModernLoader(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One card in the home "Explore campus" grid — mirrors a hamburger entry.
class _ExploreTile {
  final String label;
  final String sub;
  final IconData icon;
  final VoidCallback? onTap;
  const _ExploreTile(this.label, this.sub, this.icon, this.onTap);
}

class HomeScreen extends StatefulWidget {  final ValueChanged<Course> onOpen;
  final VoidCallback toProfile;
  final VoidCallback onMenu;
  final VoidCallback onGpa;
  final ValueChanged<Course> onBoard;
  final VoidCallback? onAttend;
  final VoidCallback? onTimetable;
  /// Pull-to-refresh on Home: refetch every portal page (dashboard,
  /// timetable, attendance, invoices, results, datesheet) and repaint.
  /// Null (tests) = plain scroll, no refresh.
  final Future<void> Function()? onRefreshAll;  final VoidCallback? onTeachers;
  final VoidCallback? onMaterial;
  final VoidCallback? onFee;
  final VoidCallback? onResults;
  final VoidCallback? onCommunity;
  final VoidCallback? onWeb;
  /// Live portal data. Null while loading/failed → bundled sample content.
  final DashboardData? dashboard;
  /// Real weekly slots, used to enrich portal courses with rooms/times.
  final List<TimetableSlot> timetableSlots;
  /// Test seam: fixed clock for the schedule-driven UI (UP NEXT hero,
  /// Ongoing filter, today timeline, live badges). Null = wall clock.
  final DateTime Function()? nowOverride;
  const HomeScreen({super.key, required this.onOpen, required this.toProfile, required this.onMenu, required this.onGpa, required this.onBoard, this.dashboard, this.onAttend, this.onTimetable, this.onTeachers, this.onMaterial, this.onFee, this.onResults, this.onCommunity, this.onWeb, this.onRefreshAll, this.nowOverride, this.timetableSlots = const []});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String filter = 'All';

  /// Schedule-dependent UI reads this so tests can pin a fixed day/time
  /// (the wall clock made "next class"/"no classes today" assertions
  /// weekday-flaky).
  DateTime get _now => widget.nowOverride?.call() ?? DateTime.now();
  @override
  Widget build(BuildContext context) {
    final c = AppScope.colorsOf(context);
    final hero = AppScope.paletteOf(context).heroAsset;
    final live = widget.dashboard;
    // Real enrolled courses when the portal provided them; mock sample
    // content otherwise (offline, tests).
    final liveCourses =
        (live != null && live.courses.isNotEmpty) ? live.courses : null;
    Course mapCourse(PortalCourse pc, int i) =>
        portalCourseToCourse(pc, widget.timetableSlots, i);
    final baseCourses = liveCourses == null
        ? courses
        : [for (int i = 0; i < liveCourses.length; i++) mapCourse(liveCourses[i], i)];
    // Ongoing = courses with a class TODAY; Almost done = the complete
    // weekly subject list. Both come from the real timetable when loaded;
    // offline they fall back to the old progress split.
    List<Course> applyFilter() {
      if (filter == 'All') return baseCourses;
      final useSchedule =
          liveCourses != null && widget.timetableSlots.isNotEmpty;
      if (filter == 'Ongoing') {
        if (!useSchedule) {
          return baseCourses.where((x) => x.progress < 80).toList();
        }
        final today = coursesToday(
            liveCourses, widget.timetableSlots, _now);
        return [
          for (final pc in today) mapCourse(pc, liveCourses.indexOf(pc))
        ];
      }
      if (!useSchedule) {
        return baseCourses.where((x) => x.progress >= 80).toList();
      }
      final week = coursesThisWeek(liveCourses, widget.timetableSlots);
      return [for (final pc in week) mapCourse(pc, liveCourses.indexOf(pc))];
    }

    final list = applyFilter();
    final greeting = greetingForHour(_now.hour);
    // First two tiles mirror the portal stats (CGPA, Earned Cr). The third
    // tile is the credit-weighted overall attendance parsed from the real
    // enrolled course cards — the portal's own "Total Cr" stat sits at 0.0
    // and is useless, so it is never shown. Offline/tests fall back to the
    // matching sample tile.
    final hasCourses = live != null && live.courses.isNotEmpty;
    List<String>? attendStatTile() {
      if (live == null) return null;
      for (final s in live.stats) {
        if (s.label.toLowerCase().contains('attend')) {
          return [s.value, s.label];
        }
      }
      return null;
    }

    final attendTile = hasCourses
        ? [formatPercent(overallAttendance(live.courses)), 'Attend.']
        : attendStatTile();
    final liveTiles = live == null
        ? <List<String>>[]
        : [
            for (final s in live.stats.take(2)) [s.value, s.label],
            ?attendTile,
          ];
    const mockTiles = [
      ['3.62', 'GPA'],
      ['11', 'Credits'],
      ['94%', 'Attend.'],
    ];
    final statTiles = [
      ...liveTiles,
      ...mockTiles.sublist(0, 3 - liveTiles.length),
    ];
    final liveBadge = liveTiles.isNotEmpty;
    final nameParts =
        (live?.studentName ?? '').split(' ').where((w) => w.isNotEmpty).toList();
    final displayName = nameParts.isEmpty ? 'Ayaan' : nameParts.first;
    final refresh = widget.onRefreshAll;
    final page = UHead(
      height: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onMenu,
                child: Container(alignment: Alignment.center, width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.menu, color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(greeting, style: body(c, size: 14, color: Colors.white.withValues(alpha: 0.8))),
                    Row(children: [Flexible(child: Text('$displayName ', style: display(c, size: 28, color: Colors.white), overflow: TextOverflow.ellipsis)), const Text('👋', style: TextStyle(fontSize: 24))]),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.toProfile,
                child: Container(
                  width: 48, height: 48,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                  child: ClipOval(
                    child: SizedBox(
                      width: 44, height: 44,
                      child: PortalAvatar(
                        src: live?.studentImage,
                        radius: 22,
                        fallbackAsset: hero,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              for (int i = 0; i < 3; i++)
                Builder(builder: (_) {
                  final s = statTiles[i];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                      child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: s[1] == 'GPA'
                          ? widget.onGpa
                          : (s[1].toLowerCase().startsWith('attend')
                              ? widget.onAttend
                              : null),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: c.white, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s[0], style: display(c, size: 22)),
                            Row(children: [Text(s[1], style: body(c, size: 12, color: c.tealInk.withValues(alpha: 0.55))), if (s[1] == 'GPA') Icon(Icons.calculate_outlined, size: 12, color: c.teal)]),
                          ],
                        ),
                      ),
                    ),
                  ),
                  );
                }),
            ],
          ),
          const SizedBox(height: 20),
          Builder(builder: (_) {
            final now = _now;
            final upcoming = widget.timetableSlots.isEmpty
                ? const <TimetableSlot>[]
                : upcomingClasses(widget.timetableSlots, now, 3);
            final next = upcoming.isEmpty ? null : upcoming.first;
            final liveNow =
                next != null && isSlotLive(next, now);
            final then = upcoming.length > 1
                ? upcoming.sublist(1)
                : const <TimetableSlot>[];
            final upTitle = next?.subject ?? 'Data Structures';
            final upTime = next != null ? '${next.day} · ${next.start}' : '09:00';
            final upBits = [
              if ((next?.room ?? '').isNotEmpty) next!.room,
              if ((next?.teacher ?? '').isNotEmpty) next!.teacher,
            ];
            final upSub = upBits.isEmpty
                ? 'Block C · 204 — Dr. Amina Qureshi'
                : upBits.join(' — ');
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: c.teal, borderRadius: BorderRadius.circular(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${liveNow ? 'NOW' : 'UP NEXT'} · $upTime',
                      style: body(c,
                          size: 12,
                          weight: FontWeight.w600,
                          color: c.cream.withValues(alpha: 0.8))),
                  const SizedBox(height: 4),
                  Text(upTitle,
                      style: display(c, size: 24, color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2),
                  Text(upSub,
                      style: body(c,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.8))),
                  for (final s in then) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text('${s.day.substring(0, 3)} · ${s.start}',
                              style: body(c,
                                  size: 12,
                                  weight: FontWeight.w700,
                                  color: Colors.white)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(s.subject,
                                style: body(c,
                                    size: 12,
                                    color:
                                        Colors.white.withValues(alpha: 0.85)),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
          Builder(builder: (_) {
            final now = _now;
            // Real schedule loaded: full "today" timeline. Otherwise fall
            // back to the portal's own today line, if the dashboard has it.
            if (widget.timetableSlots.isEmpty) {
              if (live?.todayClasses == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: c.white,
                      borderRadius: BorderRadius.circular(24)),
                  child: Row(
                    children: [
                      Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                              color: c.board.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(14)),
                          child: Icon(Icons.today_outlined,
                              size: 22, color: c.tealInk)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Today',
                                style: body(c,
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: c.tealInk.withValues(alpha: 0.55))),
                            Text(live!.todayClasses!,
                                style: body(c,
                                    size: 15, weight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            final today = todaySlots(widget.timetableSlots, now);
            final liveCount =
                today.where((s) => isSlotLive(s, now)).length;
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: c.white,
                    borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Flexible + ellipsis: a long locale string or a
                        // narrow screen must never overflow the row.
                        Flexible(
                          child: Text("Today's classes",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: display(c, size: 20)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: liveCount > 0
                                  ? c.clay
                                  : c.teal.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12)),
                          child: Text(
                              liveCount > 0
                                  ? '• LIVE NOW'
                                  : '${today.length} today',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: liveCount > 0
                                      ? Colors.white
                                      : c.teal)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(formatDay(now),
                        style: body(c,
                            size: 13,
                            color: c.tealInk.withValues(alpha: 0.5))),
                    const SizedBox(height: 12),
                    if (today.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                            color:
                                c.teal.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          children: [
                            Text('🎉',
                                style: TextStyle(fontSize: 28)),
                            const SizedBox(height: 6),
                            Text('No classes today — enjoy the day off',
                                textAlign: TextAlign.center,
                                style: body(c,
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: c.tealInk
                                        .withValues(alpha: 0.6))),
                          ],
                        ),
                      ),
                    for (final s in today)
                      Builder(builder: (_) {
                        final live = isSlotLive(s, now);
                        final past = !live &&
                            s.end.compareTo(
                                    '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}') <=
                                0;
                        final card = Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: live
                                ? c.clay.withValues(alpha: 0.1)
                                : c.cream2,
                            borderRadius: BorderRadius.circular(16),
                            border: live
                                ? Border.all(color: c.clay, width: 1.5)
                                : null,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 52,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(s.start,
                                        style: body(c,
                                            size: 14,
                                            weight: FontWeight.w800)),
                                    Text(s.end,
                                        style: body(c,
                                            size: 11,
                                            color: c.tealInk.withValues(
                                                alpha: 0.5))),
                                  ],
                                ),
                              ),
                              Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: live
                                      ? c.clay
                                      : past
                                          ? c.tealInk.withValues(alpha: 0.25)
                                          : c.teal,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(s.subject,
                                        style: body(c,
                                            size: 14,
                                            weight: FontWeight.w700),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1),
                                    if (s.room.isNotEmpty ||
                                        s.teacher.isNotEmpty)
                                      Text(
                                          [
                                            if (s.room.isNotEmpty) s.room,
                                            if (s.teacher.isNotEmpty)
                                              s.teacher,
                                          ].join(' · '),
                                          style: body(c,
                                              size: 12,
                                              color: c.tealInk.withValues(
                                                  alpha: 0.55)),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: live
                                      ? c.clay
                                      : past
                                          ? c.tealInk
                                              .withValues(alpha: 0.12)
                                          : c.teal.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                    live
                                        ? 'NOW'
                                        : past
                                            ? 'Done'
                                            : s.start,
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: live
                                            ? Colors.white
                                            : past
                                                ? c.tealInk.withValues(
                                                    alpha: 0.55)
                                                : c.teal)),
                              ),
                            ],
                          ),
                        );
                        return past
                            ? Opacity(opacity: 0.6, child: card)
                            : card;
                      }),
                    if (widget.onTimetable != null) ...[
                      const SizedBox(height: 4),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onTimetable,
                        child: Container(
                          width: double.infinity,
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                              color:
                                  c.teal.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14)),
                          child: Text('See full week ›',
                              textAlign: TextAlign.center,
                              style: body(c,
                                  size: 14,
                                  weight: FontWeight.w800,
                                  color: c.teal)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My courses', style: display(c, size: 20)),
              Row(
                children: [
                  if (liveBadge)
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: c.teal, borderRadius: BorderRadius.circular(10)),
                      child: const Text('LIVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  Text('Fall 2026', style: body(c, size: 14, color: c.tealInk.withValues(alpha: 0.5))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in ['All', 'Ongoing', 'Almost done'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => filter = f),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: filter == f ? c.tealInk : c.dustSoft, borderRadius: BorderRadius.circular(20)),
                        child: Text(f, style: body(c, size: 14, weight: FontWeight.w600, color: filter == f ? c.cream : c.tealInk.withValues(alpha: 0.7))),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final course in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onOpen(course),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: toneBg(course.tone, c), borderRadius: BorderRadius.circular(24)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${course.code} · ${course.credits} cr'.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: toneFg(course.tone, c).withValues(alpha: 0.75))),
                                Text(course.title, style: display(c, size: 18, color: course.tone == CourseTone.board ? c.tealInk : Colors.white)),
                                Text(course.time, style: TextStyle(fontSize: 14, color: (course.tone == CourseTone.board ? c.tealInk : Colors.white).withValues(alpha: 0.8))),
                              ],
                            ),
                          ),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              ProgressRing(value: course.progress, color: course.tone == CourseTone.board ? c.tealInk : Colors.white),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onBoard(course),
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                      transform: Matrix4.translationValues(0, -14, 0),
                      decoration: BoxDecoration(
                        color: c.white,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(20),
                        ),
                        border: Border.all(
                          color: c.dustSoft.withValues(alpha: 0.6),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: c.tealInk.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            alignment: Alignment.center,
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: c.clay.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(Icons.emoji_events_outlined,
                                size: 18, color: c.clay),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Class leaderboard',
                                    style: body(c,
                                        size: 13.5,
                                        weight: FontWeight.w800)),
                                const SizedBox(height: 1),
                                Text('See where you rank',
                                    style: body(c,
                                        size: 11.5,
                                        color: c.tealInk
                                            .withValues(alpha: 0.55))),
                              ],
                            ),
                          ),
                          Container(
                            alignment: Alignment.center,
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: c.dustSoft.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.chevron_right,
                                size: 16, color: c.tealInk),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (list.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: c.white, borderRadius: BorderRadius.circular(20)),
              child: Text(
                filter == 'Ongoing'
                    ? 'No classes today — enjoy the day off 🎉'
                    : 'No subjects scheduled this week.',
                textAlign: TextAlign.center,
                style:
                    body(c, size: 14, color: c.tealInk.withValues(alpha: 0.55)),
              ),
            ),
          const SizedBox(height: 24),
          Text('Explore campus', style: display(c, size: 20)),
          const SizedBox(height: 4),
          Text('Every page from the menu, one tap away',
              style: body(c,
                  size: 13,
                  color: c.tealInk.withValues(alpha: 0.55))),
          const SizedBox(height: 12),
          Builder(builder: (_) {
            final tiles = [
              _ExploreTile('Teacher reviews', 'Rate & explore',
                  Icons.school_outlined, widget.onTeachers),
              _ExploreTile('Timetable', 'Weekly classes',
                  Icons.calendar_month_outlined, widget.onTimetable),
              _ExploreTile('Attendance', 'Daily record',
                  Icons.fact_check_outlined, widget.onAttend),
              _ExploreTile('Course material', 'Slides & papers',
                  Icons.book_outlined, widget.onMaterial),
              _ExploreTile('GPA calculator', 'Plan your grades',
                  Icons.calculate_outlined, widget.onGpa),
              _ExploreTile('Fee challan', 'Challans & dues',
                  Icons.receipt_outlined, widget.onFee),
              _ExploreTile('Results', 'Grades & PLO',
                  Icons.workspace_premium_outlined, widget.onResults),
              _ExploreTile('Community', 'Campus feed', Icons.forum_outlined,
                  widget.onCommunity),
              _ExploreTile('Web view', 'Horizon portal',
                  Icons.language_outlined, widget.onWeb),
              _ExploreTile('Profile & settings', 'Theme & account',
                  Icons.person_outline, widget.toProfile),
            ].where((t) => t.onTap != null).toList();
            if (tiles.isEmpty) return const SizedBox.shrink();
            const accents = [
              Color(0xFF0E7C6B),
              Color(0xFFD9734E),
              Color(0xFF1E3A4C),
              Color(0xFF0A5C50),
              Color(0xFF7C5CBF),
            ];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiles.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.12,
              ),
              itemBuilder: (_, i) {
                final t = tiles[i];
                final accent = accents[i % accents.length];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: t.onTap,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          alignment: Alignment.center,
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(t.icon,
                              size: 22, color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: body(c,
                              size: 14, weight: FontWeight.w800),
                        ),
                        Text(
                          t.sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: body(c,
                              size: 12,
                              color:
                                  c.tealInk.withValues(alpha: 0.55)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
          // Ads: native advanced card + adaptive banner at the end of
          // the Home feed (the native card ships its own Ad label +
          // AdChoices badge; no fill never leaves a grey box).
          if (AdsConfig.nativeOnHome) const AdNativeCard(),
          if (AdsConfig.bannerOnHome) const AdBanner(),
          const SizedBox(height: 96),
        ],
      ),
    );
    if (refresh == null) return page;
    return RefreshIndicator(
      color: c.teal,
      backgroundColor: c.white,
      onRefresh: refresh,
      child: page,
    );
  }
}

class DetailScreen extends StatelessWidget {
  final Course course;
  final VoidCallback back;
  /// Real weekly slots + whether this is a portal course (vs sample data).
  final List<TimetableSlot> slots;
  final bool isLive;
  const DetailScreen(
      {super.key,
      required this.course,
      required this.back,
      this.slots = const [],
      this.isLive = false});
  @override
  Widget build(BuildContext context) {
    final c = AppScope.colorsOf(context);
    final bg = toneBg(course.tone, c);
    final weekClasses =
        isLive ? slotsForCourse(course.title, slots) : <TimetableSlot>[];
    final infoTiles = isLive
        ? [
            ['Attendance', '${course.progress}%'],
            ['Credits', '${course.credits} cr'],
            ['Schedule', course.time],
            ['Room', course.room],
          ]
        : [
            ['Current grade', course.grade],
            ['Progress', '${course.progress}%'],
            ['Schedule', course.time],
            ['Room', course.room],
          ];
    return SingleChildScrollView(
      primary: false,
      child: Column(
        children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(onTap: back, child: Container(alignment: Alignment.center, width: 40, height: 40, decoration: BoxDecoration(color: toneFg(course.tone, c).withValues(alpha: 0.25), shape: BoxShape.circle), child: Icon(Icons.arrow_back, color: toneFg(course.tone, c)))),
              const SizedBox(height: 24),
              Text(course.code.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: toneFg(course.tone, c).withValues(alpha: 0.75))),
              Text(course.title, style: display(c, size: 36, color: course.tone == CourseTone.board ? c.tealInk : Colors.white)),
              const SizedBox(height: 8),
              Text(course.prof, style: TextStyle(color: (course.tone == CourseTone.board ? c.tealInk : Colors.white).withValues(alpha: 0.85))),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GridView.count(
                crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
                children: [
                  for (final kv in infoTiles)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: c.white, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(kv[0], style: body(c, size: 12, color: c.tealInk.withValues(alpha: 0.55))), const SizedBox(height: 4), Text(kv[1], style: display(c, size: 16), overflow: TextOverflow.ellipsis, maxLines: 2)],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(isLive ? 'This week' : 'Upcoming', style: display(c, size: 20)),
              const SizedBox(height: 12),
              if (isLive && weekClasses.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: c.white, borderRadius: BorderRadius.circular(16)),
                  child: Text('No classes scheduled this week.',
                      textAlign: TextAlign.center,
                      style: body(c, size: 14, color: c.tealInk.withValues(alpha: 0.55))),
                ),
              if (isLive)
                for (final s in weekClasses)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: c.white, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: s.isLab ? c.clay : c.teal)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text('${s.day} · ${s.start} – ${s.end}',
                                style: body(c,
                                    size: 15, weight: FontWeight.w600))),
                        Text(s.room,
                            style: body(c,
                                size: 13,
                                color: c.tealInk.withValues(alpha: 0.55))),
                      ],
                    ),
                  ),
              if (!isLive)
              for (final u in const [['Assignment 3', 'Due Oct 4', 0], ['Quiz · Week 6', 'Oct 8', 1], ['Midterm exam', 'Oct 21', 2]])
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: c.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: (u[2] as int) == 0 ? c.clay : (u[2] as int) == 1 ? c.teal : c.board)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(u[0] as String, style: body(c, size: 15, weight: FontWeight.w600))),
                      Text(u[1] as String, style: body(c, size: 14, color: c.tealInk.withValues(alpha: 0.55))),
                    ],
                  ),
                ),
              const SizedBox(height: 96),
            ],
          ),
        ),
      ],
      ),
    );
  }
}
