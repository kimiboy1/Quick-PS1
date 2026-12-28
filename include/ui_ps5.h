#ifndef UI_PS5_H
#define UI_PS5_H
#include <stdint.h>

typedef struct {
    int w;
    int h;
    uint32_t *px;
} ui_img_t;

int  ui_ps5_display_init(void);
void ui_set_smooth_filter(int enabled);
void ui_ps5_present(void);
void ui_ps5_present_framegen(int enable_fg);
void ui_init(uint8_t *fb, int w, int h);
void ui_fill(uint8_t r, uint8_t g, uint8_t b, uint8_t a);
void ui_dim_screen(uint8_t alpha);
void ui_panel(int x, int y, int w, int h, uint8_t r, uint8_t g, uint8_t b, uint8_t a, int active);
void ui_text(int x, int y, int scale, const char *s, uint8_t r, uint8_t g, uint8_t b, uint8_t a);
int  ui_text_width(int scale, const char *s);

ui_img_t *ui_load_png(const char *path1, const char *path2);
void ui_draw_png(const ui_img_t *img, int x, int y, int dst_w, int dst_h);

void ui_button_hint(int x, int y, const char *letter, const char *label,
                    uint8_t r, uint8_t g, uint8_t b);

typedef struct { uint8_t bg[3]; uint8_t accent[3]; uint8_t panel[3]; } ui_theme_t;
void ui_set_theme(int index);
extern ui_theme_t g_theme;

void ui_blit_core_frame(const void *data, unsigned src_w, unsigned src_h,
                        unsigned long pitch, int fmt, int widescreen_16_9);
int  ui_save_bmp(const char *path);

#endif
