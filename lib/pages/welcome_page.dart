import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  int _step = 0;

  final _steps = const [
    _PermStep(
      icon: Icons.mic,
      title: '语音录入',
      desc: '允许麦克风，随时语音记录灵感',
      permission: '麦克风权限',
    ),
    _PermStep(
      icon: Icons.alarm,
      title: '智能提醒',
      desc: '允许闹钟权限，帮你定时执行任务',
      permission: '精确闹钟权限',
    ),
    _PermStep(
      icon: Icons.picture_in_picture,
      title: '悬浮助理',
      desc: '允许悬浮窗，随时唤起小田助理',
      permission: '悬浮窗权限',
    ),
    _PermStep(
      icon: Icons.notifications,
      title: '消息通知',
      desc: '任务提醒、执行结果及时推送',
      permission: '通知权限',
    ),
  ];

  Future<void> _requestPermission() async {
    switch (_step) {
      case 0:
        await Permission.microphone.request();
        break;
      case 1:
        await Permission.scheduleExactAlarm.request();
        break;
      case 2:
        await Permission.systemAlertWindow.request();
        break;
      case 3:
        await Permission.notification.request();
        break;
    }
    setState(() => _step++);
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('first_launch_done', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _step == _steps.length - 1;
    final isDone = _step >= _steps.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF10B981), Color(0xFFF0FDF4)],
            stops: [0.0, 0.45],
          ),
        ),
        child: SafeArea(
          child: isDone
              ? _DoneView(onEnter: _finish)
              : Column(
                  children: [
                    const SizedBox(height: 48),
                    const _Logo(),
                    const SizedBox(height: 48),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _PermCard(step: _steps[_step]),
                      ),
                    ),
                    _StepDots(total: _steps.length, current: _step),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _requestPermission,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            isLast ? '完成授权，开始使用' : '授权 ${_steps[_step].permission}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _finish,
                      child: const Text('暂时跳过',
                          style: TextStyle(color: Color(0xFF64748B))),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(0.3),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.assistant, color: Color(0xFF10B981), size: 44),
        ),
        const SizedBox(height: 16),
        const Text('小田助理',
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 6),
        const Text('说出来就能记住，说完了还能帮你做',
            style: TextStyle(fontSize: 14, color: Colors.white70)),
      ],
    );
  }
}

class _PermStep {
  final IconData icon;
  final String title;
  final String desc;
  final String permission;
  const _PermStep({
    required this.icon,
    required this.title,
    required this.desc,
    required this.permission,
  });
}

class _PermCard extends StatelessWidget {
  final _PermStep step;
  const _PermCard({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(step.icon, color: const Color(0xFF10B981), size: 36),
          ),
          const SizedBox(height: 20),
          Text(step.title,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B))),
          const SizedBox(height: 10),
          Text(step.desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15, color: Color(0xFF64748B), height: 1.6)),
        ],
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  final int total;
  final int current;
  const _StepDots({required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        total,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == current ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == current ? const Color(0xFF10B981) : const Color(0xFFD1FAE5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  final VoidCallback onEnter;
  const _DoneView({required this.onEnter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 80),
          const SizedBox(height: 20),
          const Text('一切就绪！',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B))),
          const SizedBox(height: 10),
          const Text('小田助理已准备好为你服务',
              style: TextStyle(fontSize: 15, color: Color(0xFF64748B))),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: onEnter,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('进入小田助理',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
