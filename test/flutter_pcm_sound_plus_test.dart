import 'package:flutter/services.dart';
import 'package:flutter_pcm_sound_plus/flutter_pcm_sound_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('flutter_pcm_sound_plus/methods');
  final List<MethodCall> log = <MethodCall>[];

  setUp(() {
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          log.add(methodCall);
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    FlutterPcmSound.setFeedCallback(null);
  });

  test('PcmArrayInt16 stores and mutates 16-bit samples', () {
    final PcmArrayInt16 zeros = PcmArrayInt16.zeros(count: 3);
    expect(zeros.count, 3);
    expect(zeros[0], 0);

    zeros[1] = -1234;
    expect(zeros[1], -1234);

    final PcmArrayInt16 fromList = PcmArrayInt16.fromList(<int>[100, -200, 32767]);
    expect(fromList.count, 3);
    expect(fromList[0], 100);
    expect(fromList[1], -200);
    expect(fromList[2], 32767);

    expect(PcmArrayInt16.empty().count, 0);
  });

  test('MajorScale generates non-empty PCM frames and resets', () {
    final MajorScale scale = MajorScale(sampleRate: 48000, noteDuration: 0.2);
    final List<int> frames = scale.generate(periods: 2);
    expect(frames, isNotEmpty);
    scale.reset();
    expect(scale.noteIdx, 0);
  });

  test('FlutterPcmSound invokes expected platform channel methods', () async {
    await FlutterPcmSound.setLogLevel(LogLevel.none);
    await FlutterPcmSound.setup(sampleRate: 48000, channelCount: 1);
    await FlutterPcmSound.setFeedThreshold(4000);
    await FlutterPcmSound.feed(PcmArrayInt16.fromList(<int>[1, 2]));
    await FlutterPcmSound.release();

    expect(log.map((MethodCall call) => call.method), <String>[
      'setLogLevel',
      'setup',
      'setFeedThreshold',
      'feed',
      'release',
    ]);
  });

  test('FlutterPcmSound.start invokes feed callback when needed', () async {
    int? callbackFrames;
    FlutterPcmSound.setFeedCallback((int remainingFrames) {
      callbackFrames = remainingFrames;
    });

    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeMethodCall(
            const MethodCall('OnFeedSamples', <String, Object>{
              'remaining_frames': 0,
            }),
          ),
          (_) {},
        );
    expect(callbackFrames, 0);

    callbackFrames = null;
    expect(FlutterPcmSound.start(), isTrue);
    expect(callbackFrames, 0);

    await FlutterPcmSound.feed(PcmArrayInt16.fromList(<int>[10, 20]));
    expect(FlutterPcmSound.start(), isFalse);
  });
}
