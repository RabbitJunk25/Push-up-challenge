# Adds the PushupWidget extension and the sync plugin to the generated Capacitor iOS project.
require 'xcodeproj'
require 'fileutils'

native = File.expand_path('../ios-native', __dir__)
root = File.expand_path('../ios/App', __dir__)
proj = Xcodeproj::Project.open("#{root}/App.xcodeproj")
app = proj.targets.find { |t| t.name == 'App' } or abort 'no App target'
base = app.build_configurations.first.build_settings
bid = base['PRODUCT_BUNDLE_IDENTIFIER'] or abort 'no bundle id'
version = base['MARKETING_VERSION'] || '1.0'
build = base['CURRENT_PROJECT_VERSION'] || '1'

FileUtils.mkdir_p("#{root}/Shared")
FileUtils.mkdir_p("#{root}/PushupWidget")
FileUtils.cp("#{native}/PushupShared.swift", "#{root}/Shared/")
%w[PushupWidget.swift Info.plist PushupWidget.entitlements].each { |f| FileUtils.cp("#{native}/#{f}", "#{root}/PushupWidget/") }
%w[PushupSyncPlugin.swift ViewController.swift App.entitlements].each { |f| FileUtils.cp("#{native}/#{f}", "#{root}/App/") }

app_group = proj.main_group.find_subpath('App', false) || proj.main_group.new_group('App', 'App')
plugin_ref = app_group.new_file('PushupSyncPlugin.swift')
vc_ref = app_group.new_file('ViewController.swift')
app_group.new_file('App.entitlements')
shared_group = proj.main_group.new_group('Shared', 'Shared')
shared_ref = shared_group.new_file('PushupShared.swift')
widget_group = proj.main_group.new_group('PushupWidget', 'PushupWidget')
widget_ref = widget_group.new_file('PushupWidget.swift')
widget_group.new_file('Info.plist')
widget_group.new_file('PushupWidget.entitlements')

app.add_file_references([plugin_ref, vc_ref, shared_ref])
app.build_configurations.each { |c| c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'App/App.entitlements' }

wt = proj.new_target(:app_extension, 'PushupWidget', :ios, '17.0')
wt.add_file_references([widget_ref, shared_ref])
%w[WidgetKit SwiftUI AppIntents].each { |f| wt.add_system_framework(f) }
wt.build_configurations.each do |c|
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = "#{bid}.widget"
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = 'PushupWidget/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_ENTITLEMENTS'] = 'PushupWidget/PushupWidget.entitlements'
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  s['SKIP_INSTALL'] = 'YES'
  s['MARKETING_VERSION'] = version
  s['CURRENT_PROJECT_VERSION'] = build
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
end

app.add_dependency(wt)
embed = app.new_copy_files_build_phase('Embed Foundation Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
bf = embed.add_file_reference(wt.product_reference)
bf.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

proj.save
puts "Added PushupWidget (#{bid}.widget), plugin and entitlements"
