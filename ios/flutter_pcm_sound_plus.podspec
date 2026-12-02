#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_pcm_sound_plus.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_pcm_sound_plus'
  s.version          = '0.0.1'
  s.summary          = 'Flutter plugin for PCM sound'
  s.description      = 'Flutter plugin for PCM sound'
  s.homepage         = 'https://github.com/dharmesh304/flutter_pcm_sound'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Chip Weinberger' => 'weinbergerc@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'flutter_pcm_sound_plus/Sources/flutter_pcm_sound_plus/**/*.{h,m}'
  s.public_header_files = 'flutter_pcm_sound_plus/Sources/flutter_pcm_sound_plus/include/**/*.h'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.framework = 'CoreAudio'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
