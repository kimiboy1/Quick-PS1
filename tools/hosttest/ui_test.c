#include <stdlib.h>
#include <stdio.h>
#include "../../include/ui_ps5.h"

#define W 960
#define H 540

int main(void) {
    uint8_t *fb = calloc((size_t)W * H, 4);
    ui_init(fb, W, H);

    ui_fill(g_theme.bg[0], g_theme.bg[1], g_theme.bg[2], 255);

    // заголовок
    ui_text(30, 20, 3, "QUICK", g_theme.accent[0], g_theme.accent[1], g_theme.accent[2], 255);
    ui_text(30, 56, 1, "PS1 FRONTEND", 150, 170, 200, 255);

    // панель списка игр
    const char *games[] = {"CRASH BANDICOOT", "SPYRO 2", "TEKKEN 3", "FF7"};
    for (int i = 0; i < 4; i++) {
        int y = 110 + i * 60;
        int active = (i == 1);
        ui_panel(30, y, W - 340, 52, g_theme.panel[0], g_theme.panel[1], g_theme.panel[2], 255, active);
        ui_text(50, y + 18, 2, games[i], 220, 230, 245, 255);
    }

    // правая панель - темы
    ui_panel(W - 280, 110, 250, 200, g_theme.panel[0], g_theme.panel[1], g_theme.panel[2], 255, 0);
    ui_text(W - 260, 128, 2, "THEME", g_theme.accent[0], g_theme.accent[1], g_theme.accent[2], 255);

    // подсказки кнопок внизу (как в Yermuki, но своя графика)
    ui_button_hint(30, H - 50, "A", "SELECT", g_theme.accent[0], g_theme.accent[1], g_theme.accent[2]);
    ui_button_hint(200, H - 50, "B", "BACK", 160, 60, 60);

    FILE *f = fopen("/tmp/ui_mock.ppm", "wb");
    fprintf(f, "P6\n%d %d\n255\n", W, H);
    for (int i = 0; i < W * H; i++) fwrite(fb + i * 4, 1, 3, f);
    fclose(f);
    printf("рендер сохранён: /tmp/ui_mock.ppm\n");
    return 0;
}
