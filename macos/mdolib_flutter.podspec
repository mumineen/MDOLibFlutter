Pod::Spec.new do |s|
  s.name             = 'mdolib_flutter'
  s.version          = '1.0.0'
  s.summary          = 'Flutter FFI wrapper for MDOLib salaat time calculations.'
  s.homepage         = 'http://mumineen.org'
  s.license          = { :type => 'Copyright', :text => 'Copyright 2024 Mumineen.org' }
  s.author           = { 'Mumineen.org' => 'help@mumineen.org' }
  s.source           = { :path => '.' }

  s.platform              = :osx, '10.14'
  s.vendored_frameworks   = '../ios/MDOLibFFI.xcframework'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
  }
end
