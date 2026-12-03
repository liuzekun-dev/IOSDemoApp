platform :ios, '12.0'
install! 'cocoapods', :warn_for_unused_master_specs_repo => false

source 'https://cdn.cocoapods.org/'

use_frameworks!

# 宿主侧通用依赖
def zekun_common
  pod 'Masonry', '~> 1.1.0'
  pod 'MJRefresh', '~> 3.7.5'
  pod 'MBProgressHUD', '~> 1.2.0'
  pod 'SDWebImage', '~> 5.12'
  pod 'Toast', '~> 4.0.0'
end

target 'ZekunDemo' do
  zekun_common

  pod 'AFNetworking', '~> 4.0'
  pod 'YTKNetwork', '~> 3.0'

  # 扫码能力：可选。若你的项目已有扫码方案，可移除并删除 IndexVC 中的 ScanKit 调用。
  pod 'ScanKitFrameWork'

  # 小程序运行时 SDK。把 SDK 产物放到工程根目录的 Vendor/ 下，
  # 目录结构见 docs/INTEGRATION.md「准备 SDK」一节。
  pod 'MacleKit', :path => 'Vendor/MacleKit'
end

# UI 测试 target 无额外依赖

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
      config.build_settings['ENABLE_BITCODE'] = 'NO'
      config.build_settings['COMPILER_INDEX_STORE_ENABLE'] = 'NO'
    end
  end
end
