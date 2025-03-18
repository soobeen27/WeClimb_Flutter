#!/usr/bin/env ruby

require 'xcodeproj'

# Xcode 프로젝트 열기
project_path = 'Pods/Pods.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# 모든 타겟과 빌드 설정을 수정
project.targets.each do |target|
  target.build_configurations.each do |config|
    # Disable compiler index
    config.build_settings['COMPILER_INDEX_STORE_ENABLE'] = 'NO'
    
    # Remove optimization level setting that causes -G flag
    config.build_settings.delete('GCC_OPTIMIZATION_LEVEL')
    
    # Add additional flags to avoid warnings
    if config.build_settings['OTHER_CFLAGS'].nil?
      config.build_settings['OTHER_CFLAGS'] = ['$(inherited)']
    end
    
    unless config.build_settings['OTHER_CFLAGS'].include?('-Wno-comma')
      config.build_settings['OTHER_CFLAGS'] << '-Wno-comma'
    end
    
    unless config.build_settings['OTHER_CFLAGS'].include?('-Wno-shorten-64-to-32')
      config.build_settings['OTHER_CFLAGS'] << '-Wno-shorten-64-to-32'
    end
  end
end

# 변경사항 저장
project.save 