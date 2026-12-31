require 'yaml'
require 'tmpdir'
Dir.chdir(File.expand_path('..', __dir__))
config = YAML.load_file('components/controls.yaml')
# Match ESPHome code generation: an entity id alone is a pointer;
# id(entity).member is rewritten to pointer member access.
def generate(source)
  source.gsub('id(ceilingfan_fan).', 'ceilingfan_fan->')
        .gsub('id(ceilingfan_fan)', 'ceilingfan_fan')
end
handler = generate(config['fan'][0]['on_state'][0]['lambda'])
dp = config['tuya']['on_datapoint_update'].map{|e|generate(e['then'][0]['lambda'])}
cpp = <<~CPP
#include <cassert>
#include <cstdint>
#define id(x) x
#define ESP_LOGW(...)
namespace fan { enum class FanDirection {FORWARD,REVERSE}; }
int pending_level=0, sync_mask=0, sent_speed=0, writes=0;
uint32_t level_at=0;
uint32_t millis(){return 1234;}
bool starting=false, mcu_update=false;
struct Bus {
 void set_integer_datapoint_value(int dp,int s){assert(dp==3 && s>=1 && s<=5);sent_speed=s; ++writes;}
 void set_boolean_datapoint_value(int,bool){++writes;}
 void set_enum_datapoint_value(int,int){++writes;}
} tuyamcu;
void changed();
struct Call {
 int state=-1, speed=-1; bool preset=false;
 Call& set_speed(int n){speed=n;return *this;}
 Call& set_state(bool v){state=v;return *this;}
 Call& set_preset_mode(const char*){preset=true;return *this;}
 void perform();
};
struct Motor {
 bool state=false,preset=false;int speed=0;
 fan::FanDirection direction=fan::FanDirection::FORWARD;
 bool has_preset_mode(){return preset;}
 Call make_call(){return {};}
} motor_storage;
Motor *const ceilingfan_fan = &motor_storage;
void Call::perform(){
 auto &m=*ceilingfan_fan;
 if(!m.state && state==1 && !m.preset && speed<0 && !m.speed) speed=5;
 if(state>=0)m.state=state;
 if(speed>=0){m.speed=speed;m.preset=false;}
 if(preset)m.preset=true;
 changed();
}
void changed(){#{handler}}
void power(bool x){#{dp[0]}}
void level(int x){#{dp[1]}}
int main(){
 auto &m=*ceilingfan_fan;
 power(false);level(5);assert(!m.state && !m.speed && !writes);
 for(int n=1;n<=5;++n){
  m.make_call().set_state(true).set_speed(n).perform();
  assert(m.speed==n && sent_speed==n);
  m.make_call().set_state(false).perform(); assert(m.speed==0);
 }
 m.make_call().set_state(true).perform();assert(m.speed==1 && sent_speed==1);
 writes=0;power(false);level(4);power(true);assert(m.speed==4);
 level(2);level(6);assert(m.speed==2);power(false);assert(m.speed==0 && !writes);
}
CPP
Dir.mktmpdir do |d|
 File.write("#{d}/test.cpp",cpp)
 abort unless system('clang++','-std=c++17',"#{d}/test.cpp",'-o',"#{d}/test") && system("#{d}/test")
 puts 'Simulated fan callbacks passed'
end
