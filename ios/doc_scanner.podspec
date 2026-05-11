#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint doc_scanner.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'doc_scanner'
  s.version          = '0.0.1'
  s.summary          = 'A Flutter plugin for document scanning.'
  s.description      = <<-DESC
A Flutter plugin for document scanning with camera access and permission handling.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  # Camera permission description
  s.info_plist = {
    'NSCameraUsageDescription' => 'Camera access is required to scan documents.',
    'NSPhotoLibraryUsageDescription' => 'Photo library access is required to save scanned documents.',
    'NSPhotoLibraryAddUsageDescription' => 'Photo library access is required to save scanned documents.'
  }

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 
    'DEFINES_MODULE' => 'YES', 
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'GENERATE_INFOPLIST_FILE' => 'YES'
  }
  s.swift_version = '5.0'
  
  # Remove resource_bundles to avoid duplicate Info.plist files
  # The permissions are now handled by s.info_plist
end
