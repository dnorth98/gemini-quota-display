#pragma once

/*
 * ============================================================================
 *  Waveshare 2-inch IPS LCD (240x320, ST7789V, 8-pin SPI, Non-Touch)
 *  Wiring for Arduino Nano (ATmega328P)
 * ============================================================================
 *  LCD Pin   | Arduino Nano | Notes
 *  ----------+--------------+-------------------------------------------------
 *  VCC       | 5V           | Official Waveshare 2" module includes an onboard
 *            |              | 3.3V LDO + level translator. Verify 5V support
 *            |              | if using a third-party bare 3.3V-only clone.
 *  GND       | GND          | Common ground
 *  DIN       | D11 (MOSI)   | Hardware SPI MOSI
 *  CLK       | D13 (SCK)    | Hardware SPI SCK
 *  CS        | D10 (SS)     | Hardware SPI SS (must stay OUTPUT in master mode)
 *  DC        | D9           | Data / Command select
 *  RST       | D8           | Hardware Reset
 *  BL        | D6 (PWM)     | Backlight PWM (or tie to 5V/3.3V & set TFT_BL -1)
 * ============================================================================
 */

// --- Pin Assignments ---
#define TFT_CS   10
#define TFT_DC    9
#define TFT_RST   8
#define TFT_BL    6   // Set to -1 if BL is tied directly to 5V or 3.3V

// --- Display Geometry & Orientation ---
#define TFT_NATIVE_W       240
#define TFT_NATIVE_H       320
#define TFT_ROTATION       1     // 1 = Landscape (320x240), 3 = Landscape 180 deg
#define TFT_INVERT_DISPLAY 1     // ST7789V IPS panels normally require inversion
#define TFT_BL_BRIGHTNESS  220   // 0..255 PWM duty cycle when TFT_BL >= 0

// --- Serial & Link Watchdog ---
#define SERIAL_BAUD        115200
#define STALE_TIMEOUT_MS   90000UL

// --- Quota Display Mode & Color Thresholds ---
// 0 = Remaining % (green >= 50, yellow 20..49, red < 20)
// 1 = Used %      (green < 50,  yellow 50..79, red >= 80)
#define QUOTA_SHOW_USED        0
#define THRESH_GREEN_MIN      50
#define THRESH_YELLOW_MIN     20
#define THRESH_USED_YELLOW_MIN 50
#define THRESH_USED_RED_MIN    80

// --- RGB565 Color Palette ---
#define COLOR_BG           0x0841  // Deep charcoal
#define COLOR_HEADER_BG    0x10A2  // Slate header
#define COLOR_CARD_BG      0x18E3  // Card surface
#define COLOR_CARD_BORDER  0x39E7  // Subtle card outline
#define COLOR_BAR_BORDER   0x528A  // Gauge frame
#define COLOR_BAR_TRACK    0x2945  // Empty gauge track
#define COLOR_TEXT_PRIMARY 0xFFFF  // White
#define COLOR_TEXT_MUTED   0x9CF3  // Muted cool gray
#define COLOR_ACCENT       0x3EBF  // Cyan-blue accent
#define COLOR_GREEN        0x2E8B  // Vivid emerald
#define COLOR_YELLOW       0xFE60  // Amber-yellow
#define COLOR_RED          0xF9A6  // Coral-red
#define COLOR_GRAY         0x7BEF  // Neutral gray (unknown / --%)
