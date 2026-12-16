Pod::Spec.new do |s|
  s.name = 'MKTimer'
  s.version = '1.0.0'
  s.summary = '基于 DispatchSourceTimer 的主队列计时器。'
  s.homepage = 'https://github.com/Fushanshui-j/MKTimer'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKTimer.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKTimer/**/*.swift'
end
