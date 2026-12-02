Pod::Spec.new do |s|
  s.name             = 'MMkBaseSDK'
  s.version          = '1.0.0'
  s.summary          = 'Flutter plugin for iOS SDK integration'
  s.description      = <<-DESC
  A Flutter plugin that integrates GDManager and BDManager for iOS
                       DESC
  s.homepage         = 'https://github.com/your_org/MMkBaseSDK'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Name' => 'your_email@example.com' }
  s.source           = { :path => '.' }
  s.platform         = :ios, '14.0'
  
  # Swift 文件、Objective-C 文件和头文件
  s.source_files     = 'Classes/**/*.{swift,h}', 'Manager/**/*.{swift,m,h}', 'Helper/**/*.{swift}', 'Third/**/*.h'
  
  # GDManager.h 需要公开，以便 Swift 可以访问
  s.public_header_files = 'Manager/GDManager.h'
  
  # 其他头文件设为私有，避免模块化问题
  s.private_header_files = 'Third/**/*.h', 'Manager/TempraPockethandkerchiefOxygenation.h', 'Classes/**/*.h'
  
  s.static_framework = true
  
  # 确保需要 ARC
  s.requires_arc = true
  
  # 编译配置（不使用 bridging header）
  s.pod_target_xcconfig = {
    'OTHER_LDFLAGS' => '-ObjC',
    'DEFINES_MODULE' => 'YES',
    'HEADER_SEARCH_PATHS' => '$(inherited) ${PODS_TARGET_SRCROOT}/Classes ${PODS_TARGET_SRCROOT}/Manager ${PODS_TARGET_SRCROOT}/Third',
    'SWIFT_INCLUDE_PATHS' => '${PODS_TARGET_SRCROOT}/Third',
    'CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES' => 'YES',
    'USER_HEADER_SEARCH_PATHS' => '${PODS_TARGET_SRCROOT}/Classes ${PODS_TARGET_SRCROOT}/Manager',
    'CLANG_WARN_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULE' => 'NO'
  }
  
  # 依赖
  s.dependency 'Flutter'
  s.dependency 'BDASignalSDK'
  s.dependency 'CryptoSwift', '~> 1.6.0'
  
  # 静态库和 Framework
  s.vendored_libraries = 'Third/libGDTActionSDK.a'
  s.vendored_frameworks = 'Framework/du.xcframework'
end

