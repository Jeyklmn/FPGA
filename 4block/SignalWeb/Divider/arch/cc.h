#pragma once
#define LWIP_PLATFORM_DIAG(x) ((void)0)
#define LWIP_PLATFORM_ASSERT(x) do { for(;;){} } while(0)
unsigned net_random(void);
#define LWIP_RAND() net_random()
