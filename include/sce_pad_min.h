#pragma once
#include <stdint.h>
#include <stddef.h>

/* Minimal ScePadData layout used by current public PS5 homebrew research.
 * Validate against the exact SDK/firmware headers before production use. */
typedef struct {
    uint16_t x, y;
    uint8_t id;
    uint8_t reserved[3];
} ScePadTouch;

typedef struct {
    uint8_t touchNum;
    uint8_t reserved[3];
    uint32_t reserved2;
    ScePadTouch touch[2];
} ScePadTouchData;

typedef struct {
    uint32_t buttons;
    uint8_t lx, ly, rx, ry;
    uint8_t l2, r2;
    uint8_t padding[2];
    float orientation[4];
    float acceleration[3];
    float angularVelocity[3];
    ScePadTouchData touchData;
    uint8_t connected;
    uint64_t timestamp;
    uint8_t extensionUnitData[16];
    uint8_t connectedCount;
    uint8_t reserved[2];
    uint8_t deviceUniqueDataLen;
    uint8_t deviceUniqueData[12];
} ScePadData;

_Static_assert(sizeof(ScePadData) == 120, "Unexpected ScePadData size");
_Static_assert(offsetof(ScePadData, touchData) == 52, "Unexpected touchData offset");
_Static_assert(offsetof(ScePadData, timestamp) == 80, "Unexpected timestamp offset");

int32_t sceUserServiceInitialize(void *params);
int32_t sceUserServiceGetInitialUser(int32_t *userId);
int32_t scePadInit(void);
int32_t scePadOpen(int32_t userId, int32_t type, int32_t index, const void *param);
int32_t scePadReadState(int32_t handle, ScePadData *data);
int32_t scePadClose(int32_t handle);
