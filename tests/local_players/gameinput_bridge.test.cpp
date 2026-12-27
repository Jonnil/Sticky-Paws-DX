#include "../../extensions/GameInputBridge/gameinput_bridge.cpp"
#include <cassert>
#include <cstdio>

static Pad make_pad(unsigned id, bool valid = true)
{
 Pad p;
 p.connected = true;
 p.certified = valid;
 p.id.value[0] = id;
 p.root.value[0] = id;
 p.container.Data1 = id;
 p.sourceChanged = GetTickCount64() - 3000;
 return p;
}

int main()
{
 pads.clear();
 validationFailed = false;
 pads.push_back(make_pad(1));
 pads.push_back(make_pad(2, false));
 pads.push_back(make_pad(3));
 assert(!*safety_reason(0) && *safety_reason(1) && !*safety_reason(2));
 pads[1].validationPending = true;
 callbacksInFlight = 1;
 assert(!*safety_reason(0) && *safety_reason(1) && !*safety_reason(2));
 callbacksInFlight = 0;
 pads[1].validationPending = false;
 pads[1].certified = true;
 pads[1].sourceChanged = GetTickCount64();
 assert(!*safety_reason(0) && *safety_reason(1));
 pads[1].sourceChanged = GetTickCount64() - 3000;

 pads[1].container = pads[0].container;
 assert(*safety_reason(0) && *safety_reason(1) && !*safety_reason(2));
 pads[1].container.Data1 = 2;
 pads[1].root = pads[0].root;
 assert(*safety_reason(0) && *safety_reason(1) && !*safety_reason(2));
 pads[1].root.value[0] = 2;
 pads[1].id = pads[0].id;
 assert(*safety_reason(0) && *safety_reason(1) && !*safety_reason(2));
 pads[1].connected = false;
 assert(!*safety_reason(0) && *safety_reason(1));

 pads.clear();
 for (unsigned i = 1; i <= 13; ++i) pads.push_back(make_pad(i));
 pads[2].connected = false;
 pads[5].connected = false;
 reservedSlots = (1u << 2);
 pads[12].validationPending = true;
 promote_overflow();
 assert(!pads[5].connected && pads[12].connected);
 pads[12].validationPending = false;
 promote_overflow();
 assert(!pads[2].connected);
 assert(pads[5].id.value[0] == 13);
 assert(!pads[12].connected && pads[12].id.value[0] == 6);
 sp_gameinput_reserved_slots(16);
 assert(reservedSlots == 16);
 sp_gameinput_reserved_slots(-1);
 assert(reservedSlots == 4095);
 puts("Native source isolation, duplicate rejection and reserved slot recycling passed");
}
