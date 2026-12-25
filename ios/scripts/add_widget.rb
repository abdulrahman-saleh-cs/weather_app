# Adds the DaycastWidget extension to Runner.xcodeproj. Runs on the CI runner.
require 'xcodeproj'
require 'fileutils'

ios = File.expand_path('..', __dir__)
project = Xcodeproj::Project.open(File.join(ios, 'Runner.xcodeproj'))
runner = project.targets.find { |t| t.name == 'Runner' }

runner.build_configurations.each do |c|
  c.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.abdulrahman.daycast'
  c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
  c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
end
project.build_configurations.each do |c|
  c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
end

if project.targets.none? { |t| t.name == 'DaycastWidget' }
  FileUtils.cp(File.join(ios, '..', 'xcode', 'DaycastWidget.swift'),
               File.join(ios, 'DaycastWidget', 'DaycastWidget.swift'))

  widget = project.new_target(:app_extension, 'DaycastWidget', :ios, '17.0')
  group = project.main_group.new_group('DaycastWidget', 'DaycastWidget')
  widget.add_file_references([group.new_reference('DaycastWidget.swift')])

  # Gives the widget the same version numbers as the app.
  flutter = project.files.find { |f| f.path.to_s.end_with?('Generated.xcconfig') } ||
            project.main_group.new_reference('Flutter/Generated.xcconfig')

  widget.build_configurations.each do |c|
    c.base_configuration_reference = flutter
    c.build_settings.merge!(
      'PRODUCT_NAME' => '$(TARGET_NAME)',
      'PRODUCT_BUNDLE_IDENTIFIER' => 'com.abdulrahman.daycast.DaycastWidget',
      'INFOPLIST_FILE' => 'DaycastWidget/Info.plist',
      'CODE_SIGN_ENTITLEMENTS' => 'DaycastWidget/DaycastWidget.entitlements',
      'IPHONEOS_DEPLOYMENT_TARGET' => '17.0',
      'SWIFT_VERSION' => '5.0',
      'TARGETED_DEVICE_FAMILY' => '1,2',
      'SKIP_INSTALL' => 'YES'
    )
  end

  runner.add_dependency(widget)
  embed = runner.new_copy_files_build_phase('Embed Foundation Extensions')
  embed.symbol_dst_subfolder_spec = :plug_ins
  file = embed.add_file_reference(widget.product_reference)
  file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

  # Before "Thin Binary", otherwise Xcode reports a dependency cycle.
  thin = runner.build_phases.index { |p| p.respond_to?(:name) && p.name == 'Thin Binary' }
  runner.build_phases.move(embed, thin) if thin
end

project.save
puts 'DaycastWidget target is ready'
