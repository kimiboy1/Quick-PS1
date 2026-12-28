/* Заглушки Sony-библиотек для сборки на ноутбуке (тот же набор, что уже
 * проверялся для saturn-app). На консоли не используется и не собирается. */
#include <stdint.h>
#include <stddef.h>
int32_t sceVideoOutOpen(int32_t u, int32_t b, int32_t i, const void *p) { (void)u;(void)b;(void)i;(void)p; return -1; }
int32_t sceVideoOutClose(int32_t h) { (void)h; return 0; }
int32_t sceVideoOutSubmitFlip(int32_t h, int32_t b, int32_t m, int64_t a) { (void)h;(void)b;(void)m;(void)a; return 0; }
int32_t sceVideoOutRegisterBuffers(int32_t h, int32_t s, void **a, int32_t c, const void *at) { (void)h;(void)s;(void)a;(void)c;(void)at; return -1; }
int32_t sceAudioOutOpen(int32_t u, int32_t t, int32_t i, int32_t l, int32_t f, int32_t p) { (void)u;(void)t;(void)i;(void)l;(void)f;(void)p; return -1; }
int32_t sceAudioOutOutput(int32_t h, const void *p) { (void)h;(void)p; return 0; }
int32_t sceAudioOutClose(int32_t h) { (void)h; return 0; }
int32_t sceUserServiceInitialize(void *p) { (void)p; return 0; }
int32_t sceUserServiceGetInitialUser(int32_t *u) { *u = 0; return 0; }
int32_t scePadInit(void) { return 0; }
int32_t scePadOpen(int32_t u, int32_t t, int32_t i, void *p) { (void)u;(void)t;(void)i;(void)p; return -1; }
int32_t scePadReadState(int32_t h, void *d) { (void)h; (void)d; return -1; }
int32_t scePadClose(int32_t h) { (void)h; return 0; }
