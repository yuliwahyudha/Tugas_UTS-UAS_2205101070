import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const SmartTimeApp());
}

class SmartTimeApp extends StatelessWidget {
  const SmartTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartTime',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.dark,
          primary: Colors.cyanAccent,
          secondary: Colors.purpleAccent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
          foregroundColor: Colors.white,
        ),
      ),
      home: const MainPage(),
    );
  }
}

/* ===================== MAIN PAGE ===================== */

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  final pages = const [
    ClockPage(),
    StopwatchPage(),
    TimerPage(),
    AlarmPage(),
    TemperaturePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: pages[_index],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: [
              Colors.cyan.withOpacity(0.2),
              Colors.purple.withOpacity(0.2),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.black.withOpacity(0.3),
            selectedItemColor: Colors.cyanAccent,
            unselectedItemColor: Colors.white.withOpacity(0.5),
            selectedFontSize: 12,
            unselectedFontSize: 10,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'Jam'),
              BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Stopwatch'),
              BottomNavigationBarItem(icon: Icon(Icons.hourglass_bottom), label: 'Timer'),
              BottomNavigationBarItem(icon: Icon(Icons.alarm), label: 'Alarm'),
              BottomNavigationBarItem(icon: Icon(Icons.thermostat), label: 'Suhu'),
            ],
          ),
        ),
      ),
    );
  }
}

/* ===================== WIDGET CARD ===================== */

Widget glassCard({required Widget child, List<Color>? gradientColors, double? padding}) {
  return Container(
    padding: EdgeInsets.all(padding ?? 24),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradientColors ?? [
          Colors.cyan.withOpacity(0.3),
          Colors.purple.withOpacity(0.3),
          Colors.blue.withOpacity(0.3),
        ],
      ),
      border: Border.all(
        color: Colors.white.withOpacity(0.2),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.cyanAccent.withOpacity(0.3),
          blurRadius: 25,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: Colors.purpleAccent.withOpacity(0.2),
          blurRadius: 25,
          offset: const Offset(0, -10),
        )
      ],
    ),
    child: child,
  );
}

/* ===================== JAM ===================== */

class ClockPage extends StatefulWidget {
  const ClockPage({super.key});

  @override
  State<ClockPage> createState() => _ClockPageState();
}

class _ClockPageState extends State<ClockPage> {
  late Timer timer;
  DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => now = DateTime.now());
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final time = '${two(now.hour)}:${two(now.minute)}';
    final date = '${now.day}/${now.month}/${now.year}';
    final weekday = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'][now.weekday - 1];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Jam'),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Analog Clock
            Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A1A1A),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 60,
                    spreadRadius: 20,
                  ),
                ],
              ),
              child: CustomPaint(
                painter: AnalogClockPainter(now),
              ),
            ),
            const SizedBox(height: 24),
            // Current Time Info
            Text(
              'Waktu Indonesia Barat | $weekday, ${now.day} Jan',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 32),
            // World Clocks List
            _buildWorldClock('Jakarta', 'Hari ini', time),
            _buildWorldClock('London', 'Hari ini, -7 jam', _calculateTime(-7)),
            _buildWorldClock('Sydney', 'Hari ini, +4 jam', _calculateTime(4)),
          ],
        ),
      ),
    );
  }

  String _calculateTime(int hourDiff) {
    final adjustedTime = now.add(Duration(hours: hourDiff));
    return '${two(adjustedTime.hour)}:${two(adjustedTime.minute)}';
  }

  Widget _buildWorldClock(String city, String subtitle, String time) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                city,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w300,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }
}

/* ===================== ANALOG CLOCK PAINTER ===================== */

class AnalogClockPainter extends CustomPainter {
  final DateTime dateTime;

  AnalogClockPainter(this.dateTime);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final center = Offset(centerX, centerY);
    final radius = min(centerX, centerY);

    // Draw hour numbers
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    for (int i = 1; i <= 12; i++) {
      final angle = (i * 30 - 90) * pi / 180;
      final x = centerX + (radius - 50) * cos(angle);
      final y = centerY + (radius - 50) * sin(angle);

      textPainter.text = TextSpan(
        text: '$i',
        style: TextStyle(
          color: Colors.white.withOpacity(0.9),
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // Draw minute markers
    for (int i = 0; i < 60; i++) {
      if (i % 5 != 0) {
        final angle = (i * 6 - 90) * pi / 180;
        final x1 = centerX + (radius - 20) * cos(angle);
        final y1 = centerY + (radius - 20) * sin(angle);
        final x2 = centerX + (radius - 25) * cos(angle);
        final y2 = centerY + (radius - 25) * sin(angle);

        final markerPaint = Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..strokeWidth = 1;

        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), markerPaint);
      }
    }

    // Draw center dot
    final centerDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 10, centerDotPaint);

    // Hour hand
    final hourAngle = ((dateTime.hour % 12) + dateTime.minute / 60) * 30 - 90;
    final hourX = centerX + (radius - 100) * cos(hourAngle * pi / 180);
    final hourY = centerY + (radius - 100) * sin(hourAngle * pi / 180);
    final hourPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(hourX, hourY), hourPaint);

    // Minute hand
    final minuteAngle = (dateTime.minute + dateTime.second / 60) * 6 - 90;
    final minuteX = centerX + (radius - 60) * cos(minuteAngle * pi / 180);
    final minuteY = centerY + (radius - 60) * sin(minuteAngle * pi / 180);
    final minutePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(minuteX, minuteY), minutePaint);

    // Second hand
    final secondAngle = dateTime.second * 6 - 90;
    final secondX = centerX + (radius - 50) * cos(secondAngle * pi / 180);
    final secondY = centerY + (radius - 50) * sin(secondAngle * pi / 180);
    final secondPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(secondX, secondY), secondPaint);

    // Second hand circle
    canvas.drawCircle(center, 6, Paint()..color = Colors.blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/* ===================== STOPWATCH ===================== */

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({super.key});

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  final Stopwatch sw = Stopwatch();
  Timer? timer;

  String format(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
      '${d.inSeconds.remainder(60).toString().padLeft(2, '0')}.'
      '${(d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0')}';

  void start() {
    sw.start();
    timer ??= Timer.periodic(const Duration(milliseconds: 30), (_) => setState(() {}));
  }

  void stop() {
    sw.stop();
    timer?.cancel();
    timer = null;
    setState(() {});
  }

  void reset() {
    sw.reset();
    setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = sw.elapsed.inMinutes.remainder(60);
    final seconds = sw.elapsed.inSeconds.remainder(60);
    final centiseconds = (sw.elapsed.inMilliseconds.remainder(1000) ~/ 10);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Stopwatch'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Center(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1A1A1A),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.4),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Analog clock face
                    CustomPaint(
                      size: const Size(340, 340),
                      painter: StopwatchClockPainter(sw.elapsed),
                    ),
                    // Digital display in center
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${minutes.toString().padLeft(2, '0')}.',
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.blue,
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                seconds.toString().padLeft(2, '0'),
                                style: const TextStyle(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.blue,
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                ',${centiseconds.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.blue,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 100),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    if (sw.isRunning) {
                      stop();
                    } else {
                      start();
                    }
                  },
                  borderRadius: BorderRadius.circular(40),
                  child: Icon(
                    sw.isRunning ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ===================== STOPWATCH CLOCK PAINTER ===================== */

class StopwatchClockPainter extends CustomPainter {
  final Duration elapsed;

  StopwatchClockPainter(this.elapsed);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final center = Offset(centerX, centerY);
    final radius = min(centerX, centerY);

    // Draw 5-second interval numbers
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    for (int i = 0; i < 12; i++) {
      final number = i == 0 ? 60 : i * 5;
      final angle = (i * 30 - 90) * pi / 180;
      final x = centerX + (radius - 50) * cos(angle);
      final y = centerY + (radius - 50) * sin(angle);

      textPainter.text = TextSpan(
        text: '$number',
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 18,
          fontWeight: FontWeight.w400,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // Draw minute markers
    for (int i = 0; i < 60; i++) {
      if (i % 5 != 0) {
        final angle = (i * 6 - 90) * pi / 180;
        final x1 = centerX + (radius - 25) * cos(angle);
        final y1 = centerY + (radius - 25) * sin(angle);
        final x2 = centerX + (radius - 30) * cos(angle);
        final y2 = centerY + (radius - 30) * sin(angle);

        final markerPaint = Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..strokeWidth = 1;

        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), markerPaint);
      }
    }

    // Draw second hand (blue)
    final totalSeconds = elapsed.inSeconds + elapsed.inMilliseconds.remainder(1000) / 1000;
    final secondAngle = (totalSeconds * 6 - 90) * pi / 180;
    final secondX = centerX + (radius - 60) * cos(secondAngle);
    final secondY = centerY + (radius - 60) * sin(secondAngle);
    
    final secondPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(secondX, secondY), secondPaint);

    // Draw center circle
    canvas.drawCircle(center, 8, Paint()..color = Colors.blue);
    canvas.drawCircle(center, 5, Paint()..color = Colors.white);

    // Draw centisecond gauge (small circle at bottom)
    final gaugeCenter = Offset(centerX, centerY + 70);
    final gaugeRadius = 30.0;
    
    // Draw gauge circle background
    canvas.drawCircle(
      gaugeCenter,
      gaugeRadius,
      Paint()
        ..color = Colors.white.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Draw gauge numbers
    for (int i = 0; i < 4; i++) {
      final number = i * 10;
      final angle = (i * 90 - 90) * pi / 180;
      final x = gaugeCenter.dx + (gaugeRadius - 10) * cos(angle);
      final y = gaugeCenter.dy + (gaugeRadius - 10) * sin(angle);

      textPainter.text = TextSpan(
        text: '$number',
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 10,
          fontWeight: FontWeight.w400,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // Draw centisecond hand
    final centiseconds = elapsed.inMilliseconds.remainder(1000) / 10;
    final centiAngle = (centiseconds * 3.6 - 90) * pi / 180;
    final centiX = gaugeCenter.dx + (gaugeRadius - 15) * cos(centiAngle);
    final centiY = gaugeCenter.dy + (gaugeRadius - 15) * sin(centiAngle);
    
    canvas.drawLine(
      gaugeCenter,
      Offset(centiX, centiY),
      Paint()
        ..color = Colors.white.withOpacity(0.7)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(gaugeCenter, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/* ===================== TIMER ===================== */

class TimerPage extends StatefulWidget {
  const TimerPage({super.key});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  int seconds = 60;
  Timer? timer;

  void start() {
    timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (seconds > 0) {
        setState(() => seconds--);
      } else {
        timer?.cancel();
        timer = null;
      }
    });
  }

  void reset() {
    timer?.cancel();
    timer = null;
    setState(() => seconds = 60);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = seconds / 60;
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Timer'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Center(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1A1A1A),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.4),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Circular progress
                    Center(
                      child: SizedBox(
                        width: 280,
                        height: 280,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            timer != null ? Colors.orange : Colors.blue,
                          ),
                        ),
                      ),
                    ),
                    // Digital display
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w300,
                              color: timer != null ? Colors.orange : Colors.blue,
                              letterSpacing: -2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 100),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[800],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: reset,
                      borderRadius: BorderRadius.circular(35),
                      child: const Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        if (timer != null) {
                          timer?.cancel();
                          timer = null;
                          setState(() {});
                        } else {
                          start();
                        }
                      },
                      borderRadius: BorderRadius.circular(40),
                      child: Icon(
                        timer != null ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ===================== ALARM ===================== */

class AlarmPage extends StatefulWidget {
  const AlarmPage({super.key});

  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage> {
  List<AlarmItem> alarms = [
    AlarmItem(time: '07.00', days: 'Sen hingga Jum', label: 'Bangun', isActive: true),
    AlarmItem(time: '08.00', days: 'Mgg Sab', label: 'Bangun', isActive: true),
  ];

  @override
  Widget build(BuildContext context) {
    final hasActiveAlarms = alarms.any((alarm) => alarm.isActive);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alarm',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasActiveAlarms ? 'Ada alarm aktif' : 'Semua alarm dimatikan',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Alarm List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: alarms.length,
                itemBuilder: (context, index) {
                  return _buildAlarmCard(alarms[index], index);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () async {
            // Show time picker first
            final pickedTime = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            
            // Only add alarm if user picked a time
            if (pickedTime != null) {
              setState(() {
                alarms.add(AlarmItem(
                  time: '${pickedTime.hour.toString().padLeft(2, '0')}.${pickedTime.minute.toString().padLeft(2, '0')}',
                  days: 'Setiap hari',
                  label: 'Bangun',
                  isActive: true,
                ));
              });
            }
          },
          backgroundColor: Colors.blue,
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
      ),
    );
  }

  Widget _buildAlarmCard(AlarmItem alarm, int index) {
    return Dismissible(
      key: Key(alarm.time + index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white, size: 32),
      ),
      onDismissed: (direction) {
        setState(() {
          alarms.removeAt(index);
        });
      },
      child: InkWell(
        onTap: () async {
          final pickedTime = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(
              hour: int.parse(alarm.time.split('.')[0]),
              minute: int.parse(alarm.time.split('.')[1]),
            ),
          );
          if (pickedTime != null) {
            setState(() {
              alarms[index].time = '${pickedTime.hour.toString().padLeft(2, '0')}.${pickedTime.minute.toString().padLeft(2, '0')}';
            });
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alarm.time,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                        color: alarm.isActive ? Colors.white : Colors.grey[700],
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${alarm.days} | ${alarm.label}',
                      style: TextStyle(
                        fontSize: 13,
                        color: alarm.isActive ? Colors.grey[500] : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: alarm.isActive,
                onChanged: (value) {
                  setState(() {
                    alarms[index].isActive = value;
                  });
                },
                activeColor: Colors.white,
                activeTrackColor: Colors.white.withOpacity(0.5),
                inactiveThumbColor: Colors.grey[700],
                inactiveTrackColor: Colors.grey[800],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AlarmItem {
  String time;
  String days;
  String label;
  bool isActive;

  AlarmItem({
    required this.time,
    required this.days,
    required this.label,
    required this.isActive,
  });
}

/* ===================== SUHU ===================== */

class TemperaturePage extends StatefulWidget {
  const TemperaturePage({super.key});

  @override
  State<TemperaturePage> createState() => _TemperaturePageState();
}

class _TemperaturePageState extends State<TemperaturePage> {
  double temp = 28;

  @override
  Widget build(BuildContext context) {
    final tempColor = temp < 20
        ? Colors.blue
        : temp < 30
            ? Colors.green
            : temp < 35
                ? Colors.orange
                : Colors.red;

    final tempStatus = temp < 20
        ? '❄️ Dingin'
        : temp < 30
            ? '🌤️ Nyaman'
            : temp < 35
                ? '🌞 Hangat'
                : '🔥 Panas';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Suhu'),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Temperature Gauge
            Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A1A1A),
                boxShadow: [
                  BoxShadow(
                    color: tempColor.withOpacity(0.4),
                    blurRadius: 60,
                    spreadRadius: 20,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Circular Progress
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(
                      value: (temp + 10) / 60,
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(tempColor),
                    ),
                  ),
                  // Temperature Display
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.thermostat,
                        size: 48,
                        color: tempColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${temp.toStringAsFixed(1)}°',
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                          color: tempColor,
                          letterSpacing: -2,
                        ),
                      ),
                      Text(
                        'Celsius',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Status Label
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                tempStatus,
                style: TextStyle(
                  fontSize: 18,
                  color: tempColor,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
