require 'yaml'
Dir.chdir(File.expand_path('..', __dir__))
files = YAML.load_file('skyfan.yaml').fetch('packages').values
cfg = files.map { |p| YAML.load_file(p) }.reduce({}, :merge)
raise unless cfg['esp32']['board']=='esp32-c3-devkitm-1'
raise unless cfg['uart'].values_at('rx_pin','tx_pin')==%w[GPIO21 GPIO20]
raise unless cfg['fan'][0]['speed_count']==5
raise unless cfg['fan'][0]['on_state'].to_s.include?('set_integer_datapoint_value(3, motor.speed)')
raise unless cfg['tuya']['on_datapoint_update'].map{|d|d['sensor_datapoint']}==[1,3,8,15,16,19]
raise unless cfg['select'].find{|e|e['id']=='datapoint_mode'}['options'].values==%w[Normal Eco Sleep]
raise unless cfg['esphome']['on_boot'].last.to_s.include?('ESP_RST_POWERON')
raise unless cfg['sensor'].find{|e|e['id']=='fan_power'}['lambda'].include?('spd + 1')
raise unless YAML.load_file('skyfan.yaml')['ota'].first.key?('encryption')
puts 'C3 package structure OK'
