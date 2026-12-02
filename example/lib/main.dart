import 'package:flutter_pcm_sound_plus/flutter_pcm_sound_plus.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const PcmSoundApp();
  }
}

class PcmSoundApp extends StatefulWidget {
  const PcmSoundApp({super.key});

  @override
  State<PcmSoundApp> createState() => _PcmSoundAppState();
}

class _PcmSoundAppState extends State<PcmSoundApp> with WidgetsBindingObserver {
  static const int sampleRate = 48000;
  bool _isPlaying = false;
  bool _isActive = true;
  int _remainingFrames = 0;
  MajorScale scale = MajorScale(sampleRate: sampleRate, noteDuration: 0.20);

  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // register observer

    FlutterPcmSound.setLogLevel(LogLevel.verbose).onError(_showError);
    FlutterPcmSound.setup(sampleRate: sampleRate, channelCount: 1).onError(_showError);
    FlutterPcmSound.setFeedThreshold(sampleRate ~/ 10).onError(_showError);
    FlutterPcmSound.setFeedCallback(_onFeed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // clean up
    FlutterPcmSound.release().onError(_showError);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _isActive = state == AppLifecycleState.resumed;
    });
  }

  bool _showError(Object? err, StackTrace st) {
    _scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(content: Text("feed failed: $err")));
    return true;
  }

  void _onFeed(int remainingFrames) async {
    setState(() {
      _remainingFrames = remainingFrames;
    });

    // Only feed if playing AND app is active
    if (_isPlaying && _isActive) {
      List<int> frames = scale.generate(periods: 20);
      await FlutterPcmSound.feed(PcmArrayInt16.fromList(frames)).onError(_showError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      home: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('Flutter PCM Sound')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  _isPlaying = true;
                  FlutterPcmSound.start();
                },
                child: const Text('Play'),
              ),
              ElevatedButton(
                onPressed: () {
                  _isPlaying = false;
                },
                child: const Text('Stop'),
              ),
              Text('$_remainingFrames Remaining Frames'),
            ],
          ),
        ),
      ),
    );
  }
}
