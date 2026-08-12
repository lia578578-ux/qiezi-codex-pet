#!/usr/bin/ruby
# frozen_string_literal: true

APP_ROOT = ENV.fetch("QIEZI_APP_ROOT", "/Applications/ChatGPT.app")
TARGET = "#{APP_ROOT}/Contents/Resources/app.asar"
BACKUP = "#{TARGET}.qiezi-before-aladdin-factory-26.803.61601"

abort "没有找到可恢复的备份：#{BACKUP}" unless File.file?(BACKUP)
abort "没有找到当前应用文件：#{TARGET}" unless File.file?(TARGET)

temporary = "#{TARGET}.qiezi-restoring-#{Process.pid}"
File.binwrite(temporary, File.binread(BACKUP))
File.chmod(File.stat(TARGET).mode, temporary)
File.rename(temporary, TARGET)
puts "已从备份恢复 Codex 应用文件。"
