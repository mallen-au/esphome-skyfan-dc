require 'yaml'
Dir.chdir(File.expand_path('..', __dir__))
def expand(file)
  config = YAML.load_file(file)
  files = config.fetch('packages').values
  files.map { |p| YAML.load_file(p) }.reduce({}) do |out, component|
    out.merge(component) { |_, a, b| a.merge(b) }
  end.merge('ota' => config['ota'])
end
c3 = expand('skyfan-esp32-c3.yaml')
raise unless YAML.load_file('skyfan.yaml')['packages']=={'legacy_c3'=>'skyfan-esp32-c3.yaml'}
d1 = expand('skyfan-esp8266.yaml')
raise unless c3['esp32']['board']=='esp32-c3-devkitm-1' && !c3.key?('esp8266')
raise unless c3['uart'].values_at('rx_pin','tx_pin')==%w[GPIO21 GPIO20]
raise unless c3['status_led']['pin']=='GPIO8'
raise unless d1['esp8266']['board']=='d1_mini' && !d1.key?('esp32')
raise unless d1['esp8266']['restore_from_flash'] && d1['logger']['baud_rate']==0
raise unless d1['uart'].values_at('rx_pin','tx_pin')==%w[GPIO3 GPIO1]
raise unless d1['i2c'].values_at('sda','scl')==%w[GPIO4 GPIO5]
raise unless d1['status_led']['pin']=={'number'=>'GPIO2','inverted'=>true}
raise unless d1['esphome']['includes']==['<Esp.h>'] && d1['esphome']['includes_c']==['<user_interface.h>']
[c3,d1].each do |cfg|
  raise unless cfg['fan'][0]['speed_count']==5
  raise unless cfg['fan'][0]['on_state'].to_s.include?('set_integer_datapoint_value(3, motor.speed)')
  raise unless cfg['tuya']['on_datapoint_update'].map{|d|d['sensor_datapoint']}==[1,3,8,15,16,19]
  raise unless cfg['select'].find{|e|e['id']=='datapoint_mode'}['options'].values==%w[Normal Eco Sleep]
  raise unless cfg['esphome']['on_boot'].last.to_s.include?('ESP_RST_POWERON')
  raise unless cfg['esphome']['on_boot'].last.to_s.include?('REASON_DEFAULT_RST')
  raise unless cfg['sensor'].find{|e|e['id']=='fan_power'}['lambda'].include?('spd + 1')
  raise unless cfg['ota'].first.key?('encryption')
end
%w[fan tuya select sensor light output globals ota].each { |key| raise unless c3[key]==d1[key] }
recovery = YAML.load_file('components/recovery.yaml')
raise unless recovery['wifi']['ap']['password']=='${skyfan_fallback_password}'
raise unless recovery['wifi']['ap']['ap_timeout']=='90s' && recovery.key?('captive_portal')
raise if recovery.key?('web_server')
%w[esp32-c3 esp8266].each do |board|
  example = YAML.load_file("examples/#{board}.yaml")
  raise unless example['packages']['skyfan']['files'].include?('components/recovery.yaml')
  raise unless example['substitutions']['skyfan_fallback_password']=='skyfan_fallback_password'
end
puts 'Both board package structures OK; shared controls identical; optional recovery OK'
