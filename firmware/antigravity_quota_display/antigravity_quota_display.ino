#include <SPI.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ST7789.h>
#include "pins_config.h"

Adafruit_ST7789 tft = Adafruit_ST7789(TFT_CS, TFT_DC, TFT_RST);

// --- Landscape (320x240) Layout Constants ---
static const int16_t SCREEN_W = 320;
static const int16_t HEADER_H = 32;

static const int16_t CARD_X = 10;
static const int16_t CARD_W = 300;
static const int16_t CARD_H = 90;
static const int16_t CARD_R = 8;
static const int16_t CARD1_Y = 40;
static const int16_t CARD2_Y = 140;

static const int16_t BAR_X = 22;
static const int16_t BAR_INNER_W = 276;
static const int16_t BAR_INNER_H = 22;

enum LinkStatus : uint8_t {
  LINK_WAIT  = 0,
  LINK_LIVE  = 1,
  LINK_STALE = 2
};

struct CardState {
  int8_t pct;       // -1 = unknown (--%), 0..100 = valid percentage
  int8_t pacePct;   // -1 = hidden, 0..100 = pace marker position along bar
  int8_t paceOk;    // 1 = green, 2 = yellow, 0 = red, -1 = neutral
  char rst[7];      // Up to 6 printable ASCII chars + NUL (e.g. "3d15h")
  char paceMsg[12]; // Up to 11 printable ASCII chars + NUL (e.g. "OUT 1d15h")
};

struct CardRenderCache {
  int8_t pct;
  int16_t fillPx;
  int16_t pacePx;
  uint16_t barColor;
  int8_t paceOk;
  char rst[7];
  char paceMsg[12];
  bool initialized;
};

static CardState state5h = { -1, -1, -1, "--", "--" };
static CardState stateWk = { -1, -1, -1, "--", "--" };
static CardRenderCache cache5h = { -2, -1, -1, 0, -2, "", "", false };
static CardRenderCache cacheWk = { -2, -1, -1, 0, -2, "", "", false };

static LinkStatus currentLink = LINK_WAIT;
static uint8_t renderedLink = 255;
static uint32_t lastRxMs = 0;

static char rxBuf[144];
static uint8_t rxLen = 0;
static bool rxOverflow = false;

uint16_t colorForPct(int8_t pct) {
  if (pct < 0) {
    return COLOR_GRAY;
  }
#if QUOTA_SHOW_USED
  if (pct >= THRESH_USED_RED_MIN) return COLOR_RED;
  if (pct >= THRESH_USED_YELLOW_MIN) return COLOR_YELLOW;
  return COLOR_GREEN;
#else
  if (pct >= THRESH_GREEN_MIN) return COLOR_GREEN;
  if (pct >= THRESH_YELLOW_MIN) return COLOR_YELLOW;
  return COLOR_RED;
#endif
}

uint16_t colorForCard(int8_t pct, int8_t paceOk) {
  if (paceOk == 1) return COLOR_GREEN;
  if (paceOk == 2) return COLOR_YELLOW;
  if (paceOk == 0) return COLOR_RED;
  return colorForPct(pct);
}

uint16_t colorForPaceText(int8_t paceOk) {
  if (paceOk == 1) return COLOR_GREEN;
  if (paceOk == 2) return COLOR_YELLOW;
  if (paceOk == 0) return COLOR_RED;
  return COLOR_TEXT_MUTED;
}

void drawStaticCard(int16_t cardY, const __FlashStringHelper *title) {
  tft.fillRoundRect(CARD_X, cardY, CARD_W, CARD_H, CARD_R, COLOR_CARD_BG);
  tft.drawRoundRect(CARD_X, cardY, CARD_W, CARD_H, CARD_R, COLOR_CARD_BORDER);

  tft.setTextSize(2);
  tft.setTextColor(COLOR_ACCENT, COLOR_CARD_BG);
  tft.setCursor(22, cardY + 8);
  tft.print(title);

  // Progress bar frame & initial empty track
  tft.drawRect(BAR_X - 1, cardY + 35, BAR_INNER_W + 2, BAR_INNER_H + 2, COLOR_BAR_BORDER);
  tft.fillRect(BAR_X, cardY + 36, BAR_INNER_W, BAR_INNER_H, COLOR_BAR_TRACK);

  tft.setTextSize(2);
  tft.setTextColor(COLOR_TEXT_MUTED, COLOR_CARD_BG);
  tft.setCursor(22, cardY + 66);
  tft.print(F("RST"));
}

void drawStaticLayout() {
  tft.fillScreen(COLOR_BG);

  // Header bar
  tft.fillRect(0, 0, SCREEN_W, HEADER_H, COLOR_HEADER_BG);
  tft.drawFastHLine(0, HEADER_H, SCREEN_W, COLOR_CARD_BORDER);

  tft.setTextSize(2);
  tft.setTextColor(COLOR_TEXT_PRIMARY, COLOR_HEADER_BG);
  tft.setCursor(10, 8);
  tft.print(F("ANTIGRAVITY"));

  drawStaticCard(CARD1_Y, F("5-HOUR"));
  drawStaticCard(CARD2_Y, F("WEEKLY"));
}

void updateHeaderStatus(LinkStatus next) {
  if (renderedLink == (uint8_t)next) {
    return;
  }
  renderedLink = (uint8_t)next;

  uint16_t dotColor = COLOR_YELLOW;
  const __FlashStringHelper *label = F("WAIT ");
  if (next == LINK_LIVE) {
    dotColor = COLOR_GREEN;
    label = F("LIVE ");
  } else if (next == LINK_STALE) {
    dotColor = COLOR_RED;
    label = F("STALE");
  }

  tft.fillCircle(232, 16, 5, dotColor);
  tft.setTextSize(2);
  tft.setTextColor(COLOR_TEXT_PRIMARY, COLOR_HEADER_BG);
  tft.setCursor(244, 8);
  tft.print(label);
}

int16_t pacePxFromPct(int8_t pacePct) {
  if (pacePct < 0) return -1;
  int16_t px = (int16_t)(((int32_t)(BAR_INNER_W - 2) * pacePct) / 100);
  if (px < 0) px = 0;
  if (px > BAR_INNER_W - 2) px = BAR_INNER_W - 2;
  return px;
}

void erasePaceMarker(int16_t barY, int16_t oldPx, int16_t fillPx, uint16_t barColor) {
  if (oldPx < 0) return;
  int16_t x = BAR_X + oldPx;
  tft.fillRect(x, barY - 4, 2, 3, COLOR_CARD_BG);
  tft.drawFastHLine(x, barY - 1, 2, COLOR_BAR_BORDER);
  tft.drawFastHLine(x, barY + BAR_INNER_H, 2, COLOR_BAR_BORDER);
  tft.fillRect(x, barY + BAR_INNER_H + 1, 2, 3, COLOR_CARD_BG);
  for (int16_t dx = 0; dx < 2; ++dx) {
    uint16_t col = (oldPx + dx < fillPx) ? barColor : COLOR_BAR_TRACK;
    tft.drawFastVLine(x + dx, barY, BAR_INNER_H, col);
  }
}

void drawPaceMarker(int16_t barY, int16_t px) {
  if (px < 0) return;
  tft.fillRect(BAR_X + px, barY - 3, 2, BAR_INNER_H + 6, COLOR_TEXT_PRIMARY);
}

void updateCard(int16_t cardY, const CardState &target, CardRenderCache &cache) {
  // 1. Percentage text (4 chars fixed width: "100%" or " --%")
  if (!cache.initialized || target.pct != cache.pct) {
    char pctBuf[6];
    if (target.pct < 0) {
      snprintf(pctBuf, sizeof(pctBuf), " --%%");
    } else {
      snprintf(pctBuf, sizeof(pctBuf), "%3d%%", target.pct);
    }
    tft.setTextSize(3);
    tft.setTextColor(COLOR_TEXT_PRIMARY, COLOR_CARD_BG);
    tft.setCursor(224, cardY + 6);
    tft.print(pctBuf);
    cache.pct = target.pct;
  }

  // 2. Horizontal gauge bar + pace marker (zero-ghosting delta redraw)
  uint16_t newColor = colorForCard(target.pct, target.paceOk);
  int16_t newFillPx = 0;
  if (target.pct > 0) {
    newFillPx = (int16_t)(((int32_t)BAR_INNER_W * target.pct) / 100);
  }
  int16_t newPacePx = pacePxFromPct(target.pacePct);
  int16_t barY = cardY + 36;

  bool barChanged = (!cache.initialized || newColor != cache.barColor || newFillPx != cache.fillPx);
  bool paceMoved = (!cache.initialized || newPacePx != cache.pacePx);

  if (paceMoved && cache.pacePx >= 0) {
    erasePaceMarker(barY, cache.pacePx, cache.fillPx, cache.barColor);
  }

  if (!cache.initialized || newColor != cache.barColor) {
    if (newFillPx > 0) {
      tft.fillRect(BAR_X, barY, newFillPx, BAR_INNER_H, newColor);
    }
    if (newFillPx < BAR_INNER_W) {
      tft.fillRect(BAR_X + newFillPx, barY, BAR_INNER_W - newFillPx, BAR_INNER_H, COLOR_BAR_TRACK);
    }
    cache.barColor = newColor;
    cache.fillPx = newFillPx;
  } else if (newFillPx != cache.fillPx) {
    if (newFillPx > cache.fillPx) {
      tft.fillRect(BAR_X + cache.fillPx, barY, newFillPx - cache.fillPx, BAR_INNER_H, newColor);
    } else {
      tft.fillRect(BAR_X + newFillPx, barY, cache.fillPx - newFillPx, BAR_INNER_H, COLOR_BAR_TRACK);
    }
    cache.fillPx = newFillPx;
  }

  if ((barChanged || paceMoved) && newPacePx >= 0) {
    drawPaceMarker(barY, newPacePx);
  }
  cache.pacePx = newPacePx;

  // 3. Reset countdown string (6 chars fixed width)
  if (!cache.initialized || strcmp(target.rst, cache.rst) != 0) {
    char rstBuf[7];
    snprintf(rstBuf, sizeof(rstBuf), "%-6.6s", target.rst);
    tft.setTextSize(2);
    tft.setTextColor(COLOR_TEXT_PRIMARY, COLOR_CARD_BG);
    tft.setCursor(70, cardY + 66);
    tft.print(rstBuf);
    strncpy(cache.rst, target.rst, sizeof(cache.rst) - 1);
    cache.rst[sizeof(cache.rst) - 1] = '\0';
  }

  // 4. Pace status string (11 chars right-aligned, color-coded)
  if (!cache.initialized || target.paceOk != cache.paceOk || strcmp(target.paceMsg, cache.paceMsg) != 0) {
    char msgBuf[12];
    snprintf(msgBuf, sizeof(msgBuf), "%11.11s", target.paceMsg);
    tft.setTextSize(2);
    tft.setTextColor(colorForPaceText(target.paceOk), COLOR_CARD_BG);
    tft.setCursor(166, cardY + 66);
    tft.print(msgBuf);
    cache.paceOk = target.paceOk;
    strncpy(cache.paceMsg, target.paceMsg, sizeof(cache.paceMsg) - 1);
    cache.paceMsg[sizeof(cache.paceMsg) - 1] = '\0';
  }

  cache.initialized = true;
}

static int8_t parsePctValue(const char *val) {
  if (!val || val[0] == '\0' || strcmp(val, "--") == 0) {
    return -1;
  }
  long parsed = strtol(val, nullptr, 10);
  if (parsed < 0) return -1;
  if (parsed > 100) return 100;
  return (int8_t)parsed;
}

static int8_t parsePaceOk(const char *val) {
  if (!val || val[0] == '\0') return -1;
  long parsed = strtol(val, nullptr, 10);
  if (parsed < 0) return -1;
  if (parsed > 2) return 2;
  return (int8_t)parsed;
}

static void copySanitizedReset(char *dst, size_t dstSize, const char *src) {
  if (!src || src[0] == '\0') {
    strncpy(dst, "--", dstSize - 1);
    dst[dstSize - 1] = '\0';
    return;
  }
  size_t j = 0;
  for (size_t i = 0; src[i] != '\0' && j < dstSize - 1; ++i) {
    char c = src[i];
    if (c >= 0x20 && c <= 0x7E) {
      dst[j++] = c;
    }
  }
  if (j == 0) {
    strncpy(dst, "--", dstSize - 1);
    dst[dstSize - 1] = '\0';
  } else {
    dst[j] = '\0';
  }
}

void parseSerialLine(char *line) {
  // Trim trailing CR/LF/spaces
  size_t len = strlen(line);
  while (len > 0 && (line[len - 1] == '\r' || line[len - 1] == '\n' || line[len - 1] == ' ')) {
    line[--len] = '\0';
  }
  if (len == 0) return;

  if (strcmp(line, "PING") == 0) {
    Serial.println(F("PONG"));
    return;
  }

  if (strncmp(line, "AGY:", 4) != 0) {
    return;
  }

  bool updated = false;
  char *cursor = line + 4;
  while (cursor && *cursor != '\0') {
    char *comma = strchr(cursor, ',');
    if (comma) {
      *comma = '\0';
    }

    char *eq = strchr(cursor, '=');
    if (eq) {
      *eq = '\0';
      const char *key = cursor;
      const char *val = eq + 1;

      if (strcmp(key, "5H") == 0) {
        state5h.pct = parsePctValue(val);
        updated = true;
      } else if (strcmp(key, "WK") == 0) {
        stateWk.pct = parsePctValue(val);
        updated = true;
      } else if (strcmp(key, "RST5H") == 0) {
        copySanitizedReset(state5h.rst, sizeof(state5h.rst), val);
        updated = true;
      } else if (strcmp(key, "RSTWK") == 0) {
        copySanitizedReset(stateWk.rst, sizeof(stateWk.rst), val);
        updated = true;
      } else if (strcmp(key, "P5H") == 0) {
        state5h.pacePct = parsePctValue(val);
        updated = true;
      } else if (strcmp(key, "PWK") == 0) {
        stateWk.pacePct = parsePctValue(val);
        updated = true;
      } else if (strcmp(key, "MSG5H") == 0) {
        copySanitizedReset(state5h.paceMsg, sizeof(state5h.paceMsg), val);
        updated = true;
      } else if (strcmp(key, "MSGWK") == 0) {
        copySanitizedReset(stateWk.paceMsg, sizeof(stateWk.paceMsg), val);
        updated = true;
      } else if (strcmp(key, "OK5H") == 0) {
        state5h.paceOk = parsePaceOk(val);
        updated = true;
      } else if (strcmp(key, "OKWK") == 0) {
        stateWk.paceOk = parsePaceOk(val);
        updated = true;
      } else if (strcmp(key, "BL") == 0) {
#if TFT_BL >= 0
        long bl = strtol(val, nullptr, 10);
        if (bl < 0) bl = 0;
        if (bl > 255) bl = 255;
        analogWrite(TFT_BL, (uint8_t)bl);
#endif
      }
    }

    cursor = comma ? (comma + 1) : nullptr;
  }

  if (updated) {
    lastRxMs = millis();
    currentLink = LINK_LIVE;
    updateHeaderStatus(currentLink);
    updateCard(CARD1_Y, state5h, cache5h);
    updateCard(CARD2_Y, stateWk, cacheWk);
  }
}

void setup() {
  Serial.begin(SERIAL_BAUD);

#if TFT_BL >= 0
  pinMode(TFT_BL, OUTPUT);
  analogWrite(TFT_BL, TFT_BL_BRIGHTNESS);
#endif

  tft.init(TFT_NATIVE_W, TFT_NATIVE_H);
  tft.setRotation(TFT_ROTATION);
  tft.invertDisplay(TFT_INVERT_DISPLAY != 0);
  tft.setTextWrap(false);

  drawStaticLayout();
  updateHeaderStatus(LINK_WAIT);
  updateCard(CARD1_Y, state5h, cache5h);
  updateCard(CARD2_Y, stateWk, cacheWk);

  Serial.println(F("AGY_DISPLAY_READY"));
}

void loop() {
  while (Serial.available() > 0) {
    char c = (char)Serial.read();
    if (c == '\n') {
      if (!rxOverflow) {
        rxBuf[rxLen] = '\0';
        parseSerialLine(rxBuf);
      }
      rxLen = 0;
      rxOverflow = false;
    } else if (c != '\r') {
      if (!rxOverflow) {
        if (rxLen < sizeof(rxBuf) - 1) {
          rxBuf[rxLen++] = c;
        } else {
          rxOverflow = true;
        }
      }
    }
  }

  if (currentLink == LINK_LIVE && (uint32_t)(millis() - lastRxMs) > STALE_TIMEOUT_MS) {
    currentLink = LINK_STALE;
    updateHeaderStatus(currentLink);
  }
}
