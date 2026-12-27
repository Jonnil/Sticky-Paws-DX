#define NOMINMAX
#include <windows.h>
#include <setupapi.h>
#include <cfgmgr32.h>
#include <initguid.h>
#include <devpkey.h>
#include <vector>
#include <GameInput.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <deque>
#include <mutex>
#include <string>
using namespace GameInput::v4;
#define EXPORT extern "C" __declspec(dllexport)
struct Pad { IGameInputDevice* device=nullptr; APP_LOCAL_DEVICE_ID id{},root{}; GUID container{}; bool connected=false; bool certified=false; bool validationPending=false; bool mappedInfo=false; bool neutralRequired=true; GameInputGamepadState state{}; GameInputGamepadInfo info{}; std::string idString,rootString,name,path; int family=0; unsigned rumble=0; unsigned long long generation=0; ULONGLONG sourceChanged=0; };
static IGameInput* input=nullptr;
static GameInputCallbackToken token=0;
static std::mutex guard;
static std::deque<Pad> pads;
static bool focused=false;
static ULONGLONG deviceChanged=0;
static unsigned long long nextGeneration=0;
static unsigned callbacksInFlight=0;
static bool validationFailed=false;
// The game may reserve a disconnected slot for an existing player.
static unsigned reservedSlots=0;
static constexpr size_t visibleSlots=12;
static std::string to_id(const APP_LOCAL_DEVICE_ID& id) { static const char h[]="0123456789abcdef"; std::string s; for(auto b:id.value) {s.push_back(h[b>>4]);s.push_back(h[b&15]);} return s; }

static std::string read_path(IGameInputDevice* device) {
 uint32_t size=device->GetPnpPath(0,nullptr);if(size<1||size>65536)return {};
 std::vector<char> bytes(size);if(device->GetPnpPath(size,bytes.data())!=size||bytes.back()!=0)return {};
 return std::string(bytes.data());
}
static std::string read_name(IGameInputDevice* device) {
 uint32_t size=device->GetDisplayName(0,nullptr);if(size<1||size>65536)return {};
 std::vector<char> bytes(size);if(device->GetDisplayName(size,bytes.data())!=size||bytes.back()!=0)return {};
 return std::string(bytes.data());
}
static bool usb_hardware(const char* path,const GUID& expected){
 if(!path || _strnicmp(path,"\\\\?\\",4)!=0)return false;
 int size=MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,path,-1,nullptr,0);if(size<1||size>65536)return false;
 std::vector<wchar_t> wide(size);if(MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,path,-1,wide.data(),size)!=size)return false;
 HDEVINFO h=SetupDiCreateDeviceInfoList(nullptr,nullptr);if(h==INVALID_HANDLE_VALUE)return false;
 SP_DEVICE_INTERFACE_DATA iface={};iface.cbSize=sizeof(iface);SP_DEVINFO_DATA info={};info.cbSize=sizeof(info);
 if(!SetupDiOpenDeviceInterfaceW(h,wide.data(),0,&iface)){SetupDiDestroyDeviceInfoList(h);return false;}
 DWORD n=0;SetupDiGetDeviceInterfaceDetailW(h,&iface,nullptr,0,&n,nullptr);if(!n||n>1048576){SetupDiDestroyDeviceInfoList(h);return false;}
 std::vector<unsigned char> data(n);auto detail=(SP_DEVICE_INTERFACE_DETAIL_DATA_W*)data.data();detail->cbSize=sizeof(*detail);
 bool ok=SetupDiGetDeviceInterfaceDetailW(h,&iface,detail,n,nullptr,&info);SetupDiDestroyDeviceInfoList(h);if(!ok)return false;
 GUID actual={};DEVPROPTYPE type=0;ULONG bytes=sizeof(actual);
 if(CM_Get_DevNode_PropertyW(info.DevInst,&DEVPKEY_Device_ContainerId,&type,(PBYTE)&actual,&bytes,0)!=CR_SUCCESS||type!=DEVPROP_TYPE_GUID||bytes!=sizeof(actual)||memcmp(&actual,&expected,sizeof(actual))!=0||IsEqualGUID(actual,GUID_NULL))return false;
 bool usb=false,pci=false;DEVINST node=info.DevInst;
 for(int depth=0;depth<32;++depth){wchar_t id[MAX_DEVICE_ID_LEN]={};if(CM_Get_Device_IDW(node,id,MAX_DEVICE_ID_LEN,0)!=CR_SUCCESS)return false;
  if(_wcsupr_s(id)!=0)return false;if(wcsstr(id,L"VIGEM")||wcsstr(id,L"VIRTUAL")||wcsstr(id,L"STEAM"))return false;
  if(!_wcsnicmp(id,L"USB\\VID_",8))usb=true;if(!_wcsnicmp(id,L"PCI\\VEN_",8))pci=true;DEVINST parent;if(CM_Get_Parent(&parent,node,0)!=CR_SUCCESS)break;node=parent;
 }return usb&&pci;
}
static const char* safety_reason(int slot){
 if(slot<0||slot>=(int)pads.size()||!pads[slot].connected)return "Controller is disconnected";
 if(validationFailed)return "Controller source validation failed";
 const auto& candidate=pads[slot];
 if(candidate.validationPending)return "Checking controller source";
 if(!candidate.certified)return "Controller source is unknown or virtual";
 if(GetTickCount64()-candidate.sourceChanged<2000)return "Waiting for controller";
 for(size_t i=0;i<pads.size();++i){
  const auto& other=pads[i];
  if(i==(size_t)slot||!other.connected||!other.certified||other.validationPending)continue;
  if(memcmp(&candidate.container,&other.container,sizeof(GUID))==0 || memcmp(&candidate.root,&other.root,sizeof(APP_LOCAL_DEVICE_ID))==0 || memcmp(&candidate.id,&other.id,sizeof(APP_LOCAL_DEVICE_ID))==0)return "Controller entries share an identity";
 }return "";
}

static bool is_neutral(const GameInputGamepadState& s) { return s.buttons==GameInputGamepadNone && s.leftTrigger<0.5f && s.rightTrigger<0.5f && fabs(s.leftThumbstickX)<0.5f && fabs(s.leftThumbstickY)<0.5f && fabs(s.rightThumbstickX)<0.5f && fabs(s.rightThumbstickY)<0.5f; }
struct PendingCallback {
 PendingCallback(){std::lock_guard<std::mutex> l(guard);++callbacksInFlight;deviceChanged=GetTickCount64();}
 ~PendingCallback(){std::lock_guard<std::mutex> l(guard);--callbacksInFlight;deviceChanged=GetTickCount64();}
};
static void device_event(GameInputDeviceEvent event,IGameInputDevice* dev) {
 if(event!=GameInputDeviceEventConnected && event!=GameInputDeviceEventDisconnected)return;
 if(event==GameInputDeviceEventDisconnected) {
  std::lock_guard<std::mutex> l(guard);deviceChanged=GetTickCount64();
  for(auto& p:pads) if(p.connected&&p.device==dev){p.connected=false;p.certified=false;p.validationPending=false;p.neutralRequired=true;p.sourceChanged=GetTickCount64();p.state={};p.device->Release();p.device=nullptr;break;}
  return;
 }
 PendingCallback pending;
 APP_LOCAL_DEVICE_ID id{},root{};dev->GetDeviceId(&id);dev->GetDeviceRootId(&root);GUID container{};dev->GetContainerId(&container);
 const int family=(int)dev->GetDeviceFamily();const unsigned rumble=dev->GetSupportedRumbleMotors();
 GameInputGamepadInfo info{};bool mapped=dev->GetGamepadInfo(&info);
 std::string name=read_name(dev),path=read_path(dev);
 if(name.empty()){char fallback[64];sprintf_s(fallback,"Gamepad %04X:%04X",dev->GetVendorId(),dev->GetProductId());name=fallback;}
 Pad* selected=nullptr;unsigned long long generation=0;
 {
  std::lock_guard<std::mutex> l(guard);deviceChanged=GetTickCount64();
  for(auto& p:pads) if(p.connected&&p.device==dev)return;
  for(auto& p:pads) if(!p.connected&&!memcmp(&p.id,&id,sizeof(id))){selected=&p;break;}
  // Reuse inactive overflow storage only. Visible slots may belong to a
  // disconnected player and can only be recycled after the game updates its reservations.
  if(!selected)for(size_t i=visibleSlots;i<pads.size();++i)if(!pads[i].connected&&!pads[i].validationPending){selected=&pads[i];break;}
  if(!selected){pads.emplace_back();selected=&pads.back();}
  Pad& p=*selected;p.device=dev;dev->AddRef();p.id=id;p.root=root;p.container=container;p.idString=to_id(id);p.rootString=to_id(root);
  p.family=family;p.rumble=rumble;p.name=name;p.path=path;p.info=info;p.mappedInfo=mapped;p.connected=true;p.certified=false;p.validationPending=true;p.neutralRequired=true;p.sourceChanged=GetTickCount64();p.state={};p.generation=++nextGeneration;generation=p.generation;
 }
 // Driver enumeration can be slow. Never hold the per-frame input mutex here.
 bool certified=(family==GameInputFamilyXboxOne||family==GameInputFamilyXbox360||family==GameInputFamilyHid)&&usb_hardware(path.c_str(),container)&&dev->IsConnected();
 {
  std::lock_guard<std::mutex> l(guard);
  if(selected->connected&&selected->device==dev&&selected->generation==generation){selected->certified=certified;selected->validationPending=false;selected->sourceChanged=GetTickCount64();deviceChanged=selected->sourceChanged;}
 }
}
static void CALLBACK on_device(GameInputCallbackToken,void*,GameInputDeviceEvent event,IGameInputDevice* dev){try{device_event(event,dev);}catch(...){std::lock_guard<std::mutex> l(guard);validationFailed=true;deviceChanged=GetTickCount64();}}
EXPORT double __cdecl sp_gameinput_init() {
 if(input)return 1; IGameInput* gi=nullptr;if(FAILED(GameInputCreate(&gi)))return 0;input=gi;
 auto h=input->RegisterDeviceCallback(nullptr,GameInputKindGamepad,nullptr,on_device,&token);
 if(FAILED(h)){input->Release();input=nullptr;return 0;}return 1;
}
EXPORT double __cdecl sp_gameinput_shutdown() {
 if(!input)return 1;input->UnregisterCallback(token);
 std::lock_guard<std::mutex> l(guard);for(auto& p:pads) if(p.device){p.device->SetRumbleState(nullptr);p.device->Release();p.device=nullptr;}pads.clear();input->Release();input=nullptr;token=0;focused=false;validationFailed=false;reservedSlots=0;return 1;
}
EXPORT double __cdecl sp_gameinput_reserved_slots(double mask) {
 std::lock_guard<std::mutex> l(guard);
 reservedSlots=(std::isfinite(mask)&&mask>=0&&mask<4096)?(unsigned)mask:4095;
 return 1;
}
static void promote_overflow(){
 for(size_t i=visibleSlots;i<pads.size();++i){
  if(!pads[i].connected||pads[i].validationPending)continue;
  for(size_t slot=0;slot<visibleSlots;++slot){
   if(pads[slot].connected||(reservedSlots&(1u<<slot)))continue;
   // The old disconnected identity moves into overflow for later reconnection.
   std::swap(pads[slot],pads[i]);break;
  }
 }
}
EXPORT double __cdecl sp_gameinput_refresh(double hasFocus) {
 if(!input)return 0;std::lock_guard<std::mutex> l(guard);bool f=hasFocus!=0;
 if(pads.size()>visibleSlots)promote_overflow();
 for(auto& p:pads){if(!p.connected||!p.device)continue;
  if(!f){if(focused)p.device->SetRumbleState(nullptr);p.state={};p.neutralRequired=true;continue;}
  IGameInputReading* r=nullptr;GameInputGamepadState next{};if(FAILED(input->GetCurrentReading(GameInputKindGamepad,p.device,&r))){p.state={};p.neutralRequired=true;continue;}
  bool ok=r->GetGamepadState(&next);r->Release();if(!ok){p.state={};p.neutralRequired=true;continue;}
  if(p.neutralRequired){p.state={};if(is_neutral(next))p.neutralRequired=false;}else p.state=next;
 }focused=f;return 1;
}
EXPORT double __cdecl sp_gameinput_device_count(){std::lock_guard<std::mutex>l(guard);return double(pads.size());}
EXPORT double __cdecl sp_gameinput_connected(double index){std::lock_guard<std::mutex>l(guard);int i=(int)index;return i>=0&&i<(int)pads.size()&&pads[i].connected;}
EXPORT double __cdecl sp_gameinput_ready(double index){std::lock_guard<std::mutex>l(guard);int i=(int)index;return i>=0&&i<(int)pads.size()&&pads[i].connected&&focused&&!pads[i].neutralRequired;}
EXPORT const char* __cdecl sp_gameinput_id(double index){thread_local std::string value;std::lock_guard<std::mutex>l(guard);int i=(int)index;value=i>=0&&i<(int)pads.size()?pads[i].idString:"";return value.c_str();}
EXPORT const char* __cdecl sp_gameinput_root(double index){thread_local std::string value;std::lock_guard<std::mutex>l(guard);int i=(int)index;value=i>=0&&i<(int)pads.size()?pads[i].rootString:"";return value.c_str();}
EXPORT const char* __cdecl sp_gameinput_name(double index){thread_local std::string value;std::lock_guard<std::mutex>l(guard);int i=(int)index;value=i>=0&&i<(int)pads.size()?pads[i].name:"";return value.c_str();}
EXPORT double __cdecl sp_gameinput_family(double index){std::lock_guard<std::mutex>l(guard);int i=(int)index;return i>=0&&i<(int)pads.size()?pads[i].family:0;}
EXPORT double __cdecl sp_gameinput_button(double index,double button){std::lock_guard<std::mutex>l(guard);int i=(int)index,b=(int)button;if(i<0||i>=(int)pads.size()||!pads[i].connected||!focused||pads[i].neutralRequired)return 0;const auto&s=pads[i].state;static const unsigned masks[]={GameInputGamepadA,GameInputGamepadB,GameInputGamepadX,GameInputGamepadY,GameInputGamepadLeftShoulder,GameInputGamepadRightShoulder,0,0,GameInputGamepadView,GameInputGamepadMenu,GameInputGamepadLeftThumbstick,GameInputGamepadRightThumbstick,GameInputGamepadDPadUp,GameInputGamepadDPadDown,GameInputGamepadDPadLeft,GameInputGamepadDPadRight};if(b<0||b>=16)return 0;if(b==6)return s.leftTrigger;if(b==7)return s.rightTrigger;return (s.buttons&masks[b])?1:0;}
EXPORT double __cdecl sp_gameinput_axis(double index,double axis){std::lock_guard<std::mutex>l(guard);int i=(int)index,a=(int)axis;if(i<0||i>=(int)pads.size()||!pads[i].connected||!focused||pads[i].neutralRequired)return 0;const auto&s=pads[i].state;switch(a){case 0:return s.leftThumbstickX;case 1:return -s.leftThumbstickY;case 2:return s.rightThumbstickX;case 3:return -s.rightThumbstickY;default:return 0;}}
EXPORT double __cdecl sp_gameinput_rumble(double index,double low,double high){std::lock_guard<std::mutex>l(guard);int i=(int)index;if(i<0||i>=(int)pads.size()||!pads[i].connected||!focused||!pads[i].device)return 0;auto bound=[](double v){return (float)(std::isfinite(v)?std::max(0.0,std::min(1.0,v)):0.0);};GameInputRumbleParams p{};p.lowFrequency=bound(low);p.highFrequency=bound(high);pads[i].device->SetRumbleState(&p);return pads[i].rumble!=0;}
EXPORT double __cdecl sp_gameinput_source_unique(double index){std::lock_guard<std::mutex>l(guard);return safety_reason((int)index)[0]==0;}
EXPORT const char* __cdecl sp_gameinput_reason(double index){thread_local std::string value;std::lock_guard<std::mutex>l(guard);value=safety_reason((int)index);return value.c_str();}
EXPORT double __cdecl sp_gameinput_label(double index,double button){std::lock_guard<std::mutex>l(guard);int i=(int)index,b=(int)button;if(i<0||i>=(int)pads.size()||!pads[i].connected||!pads[i].mappedInfo)return -1;const auto&v=pads[i].info;switch(b){case 0:return v.aButtonLabel;case 1:return v.bButtonLabel;case 2:return v.xButtonLabel;case 3:return v.yButtonLabel;case 4:return v.leftShoulderButtonLabel;case 5:return v.rightShoulderButtonLabel;case 6:return v.leftTriggerLabel;case 7:return v.rightTriggerLabel;case 8:return v.viewButtonLabel;case 9:return v.menuButtonLabel;case 10:return v.leftThumbstickButtonLabel;case 11:return v.rightThumbstickButtonLabel;case 12:return v.dpadUpLabel;case 13:return v.dpadDownLabel;case 14:return v.dpadLeftLabel;case 15:return v.dpadRightLabel;default:return -1;}}
