Pod::Spec.new do |spec|
  spec.name             = 'AnuraHealthBridge'
  spec.version          = '1.0.0'
  spec.summary          = 'Anura / DeepAffex bridge for HealthGuardian'
  spec.homepage         = 'https://gitlab.yingzhongshare.com'
  spec.license          = { :type => 'Proprietary' }
  spec.author           = { 'HealthGuardian' => 'dev@local' }
  spec.platform         = :ios, '15.0'
  spec.source           = { :path => '.' }
  spec.swift_version    = '5.0'

  spec.vendored_frameworks = [
    'Frameworks/AnuraCore.xcframework',
    'Frameworks/libdfx.xcframework',
    'Frameworks/FaceMesh.xcframework'
  ]

  spec.source_files = 'Sources/**/*.{swift}'
  spec.dependency 'Starscream', '~> 4.0.8'
end
