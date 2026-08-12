#!/usr/bin/ruby
# frozen_string_literal: true

APP_ROOT = ENV.fetch("QIEZI_APP_ROOT", "/Applications/ChatGPT.app")
TARGET = "#{APP_ROOT}/Contents/Resources/app.asar"
INFO = "#{APP_ROOT}/Contents/Info.plist"
EXPECTED_VERSION = "26.803.61601"
EXPECTED_BUILD = "6396"
BACKUP = "#{TARGET}.qiezi-before-aladdin-factory-26.803.61601"

def plist_value(key)
  IO.popen(["/usr/libexec/PlistBuddy", "-c", "Print :#{key}", INFO], &:read).strip
end

abort "未找到 Codex 应用文件：#{TARGET}" unless File.file?(TARGET)
version = plist_value("CFBundleShortVersionString")
build = plist_value("CFBundleVersion")
unless version == EXPECTED_VERSION && build == EXPECTED_BUILD
  abort "版本不匹配：仅支持 #{EXPECTED_VERSION} (Build #{EXPECTED_BUILD})，当前为 #{version} (Build #{build})。未做修改。"
end

data = File.binread(TARGET)

patches = [
  [
    "动画循环与阿拉丁/拍照单次播放",
    "function f(e,t){let n=b[e];if(t)return{frames:[p(n,0)],loopStartIndex:null};if(e===`idle`)return{frames:y,loopStartIndex:0};let r=[...n,...n,...n];return{frames:[...r,...y],loopStartIndex:r.length}}",
    "function f(e,t){let n=b[e];if(t)return{frames:[p(n,0)]};if(e===`jumping`||e===`waving`)return{frames:n};if(e===`idle`)return{frames:y,loopStartIndex:0};return{frames:n,loopStartIndex:0}}"
  ],
  [
    "网页层每次打开触发阿拉丁",
    "function Gr(e,t){return Ge(e,t)||le(oi,[]).includes(e.id)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}",
    "function Gr(e,t){return Ge(e,t)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}"
  ],
  [
    "原生层每次打开触发阿拉丁",
    "function _n(e,t){return Ue(e,t)||ye(An,[]).includes(e.id)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}",
    "function _n(e,t){return Ue(e,t)?null:{avatarId:e.id,petName:e.displayName,startedAtMs:Date.now()}}"
  ],
  [
    "阿拉丁出场优先级",
    "function yn(e){switch(e){case`activity`:return-2;case`attention`:return-1;case`first-awake`:case`multi-agent`:case`session`:return 4}}",
    "function yn(e){switch(e){case`first-awake`:return-3;case`attention`:return-2;case`activity`:return-1;default:return 4}}"
  ],
  [
    "工作状态优先级",
    "function bn(e){switch(e){case`waiting`:return 0;case`failed`:return 1;case`review`:return 2;case`running`:return 3;case`idle`:return 4}}",
    "function bn(e){switch(e){case`waiting`:return 0;case`running`:return 1;case`failed`:return 2;case`review`:return 3;case`idle`:return 4}}"
  ],
  ["拍照三秒", "jumping:m(4,5,140,280)", "jumping:m(4,5,600,600)"],
  ["阿拉丁三秒并停留", "waving:m(3,4,140,280)", "waving:m(3,4,1e3,1e3)"]
]

already_patched = patches.all? { |_, _, replacement| data.include?(replacement) }
if already_patched
  puts "阿拉丁完整出厂设置已经安装，无需重复修改。"
  exit 0
end

patched = data.dup
patches.each do |name, original, replacement|
  abort "补丁内容过长：#{name}" if replacement.bytesize > original.bytesize
  old_count = patched.scan(original).length
  new_count = patched.scan(replacement).length
  unless old_count == 1 && new_count == 0
    abort "代码特征不匹配（#{name}）：old=#{old_count}, new=#{new_count}。未写入应用。"
  end
  patched.sub!(original, replacement.ljust(original.bytesize, ";"))
end

abort "内部校验失败：文件长度变化" unless patched.bytesize == data.bytesize
abort "未检测到 8 秒出场窗口，未写入应用" unless patched.scan("wn=8*1e3").length == 1

unless File.exist?(BACKUP)
  File.binwrite(BACKUP, data)
  File.chmod(File.stat(TARGET).mode, BACKUP)
end

temporary = "#{TARGET}.qiezi-patching-#{Process.pid}"
File.binwrite(temporary, patched)
File.chmod(File.stat(TARGET).mode, temporary)
File.rename(temporary, TARGET)

installed = File.binread(TARGET)
abort "写入后校验失败" unless patches.all? { |_, _, replacement| installed.scan(replacement).length == 1 }

puts "已应用阿拉丁完整出厂设置。"
puts "备份：#{BACKUP}"
puts "时间线：0/1/2/3 秒显示四帧，最后一帧停留到第 8 秒。"
