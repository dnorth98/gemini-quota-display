# Antigravity Quota Display — 3D Printing & Assembly Guide (v1.0, Bambu Lab P2S + AMS Pro)

ROG-inspired matte-black chamfered enclosure for the **Waveshare 2-inch IPS LCD Module** (`58.0 × 35.0 mm`, ST7789V, 8-pin SPI) and **Arduino Nano (USB-C)**, designed for **zero-swap, zero-support** printing on a **Bambu Lab P2S + AMS Pro**.

### Design Highlights
* **Low-waste multi-color accents:** `front_bezel.stl` + `robot_inset.stl` print together face-down as a flush 2-color AMS multi-part object (`0.60 mm` = 3 layers @ `0.20 mm` → only **3 filament swaps total** on layers 1–3, glass-smooth PEI finish, zero glue). The **Red** ROG accent stripe (`red_trim.stl`), `main_body.stl`, and mount print as **0-swap single-color plates**.
* **Three interchangeable bolt-on mounts** (all share the same 2× M3 bottom mount pattern):
  1. **`mount_desk` (Recommended — zero OLED risk):** Weighted 15° tilted desk stand for sitting cleanly underneath your monitor. Includes a bottom ballast pocket (quarters or stick-on wheel weights) + rear USB-C strain-relief clip.
  2. **`mount_monitor_saddle`:** Zero-clamp, felt-padded gravity saddle for the **Asus ROG XG34WCDG** (`8.3 mm` bezel, `4.5 mm` front lip `< 6 mm` max, `3 mm` top-vent arch, `76 mm` rear drop to clear the thin OLED zone).
  3. **`mount_tripod_tab`:** `1/4"-20` adapter tab for the XG34WCDG top tripod socket.
* **Support-free internal layout:** The Arduino Nano slides vertically into a pin-free U-channel cradle in the left bay with full clearance below for downward headers + Dupont jumpers, and a straight rear USB-C cutout.

---

## 1. Exporting STLs from OpenSCAD (`quota_display_v1.scad`)
Open `quota_display_v1.scad`, set `part` in the Customizer (or at the top of the file), then render (**F6**) and export (**F7**) each STL:

| # | OpenSCAD `part` Value | Output Filename | Filament Assignment | Print Orientation | Supports |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `"front_bezel"` | `front_bezel.stl` | **A1:** Matte Black PLA | Face-down (`Z = 0`) | **OFF** |
| 2 | `"main_body"` | `main_body.stl` | **A1:** Matte Black PLA | Back-down (`Z = 0`) | **OFF** |
| 2b | `"nano_tray"` | `nano_tray.stl` | **A1:** Matte Black PLA | Flat (`Z = 0`) | **OFF** |
| 2c | `"nano_spine"` | `nano_spine.stl` | **A1:** Matte Black PLA | Flat (`Z = 0`) | **OFF** |
| 3 | `"red_trim"` | `red_trim.stl` | **A2:** Red PLA | Flat (`Z = 0`) | **OFF** |
| 4 | `"robot_inset"` | `robot_inset.stl` | **A3:** Baby Blue PLA | Pre-aligned `0.60 mm` AMS inlay (load with `front_bezel.stl`) | **OFF** |
| 5 | `"mount_desk"` *(opt)* | `mount_desk.stl` | **A1:** Matte Black PLA | Flat bottom (`Z = 0`) | **OFF** |
| 6 | `"desk_base_lid"` *(opt)* | `desk_base_lid.stl` | **A1:** Matte Black PLA | Flat (`Z = 0`) | **OFF** |
| 7 | `"mount_monitor_saddle"` *(opt)* | `mount_monitor_saddle.stl` | **A1:** Matte Black PLA | Side-down (`Z = 0`) | **OFF** |
| 8 | `"mount_tripod_tab"` *(opt)* | `mount_tripod_tab.stl` | **A1:** Matte Black PLA | Flat (`Z = 0`) | **OFF** |

> **Pre-print fit jigs (recommended before full plates):**
> * `part = "fit_jig"` (~10 min): Tests one `M3 × 4 × 5 mm` heat-set insert bore (`4.30 mm`), one `M2` self-tapping LCD pilot bore (`1.75 mm`), and one `M3` bridged counterbore.
> * `part = "nano_jig"` (~12 min): Tests the Arduino Nano USB-C slide-in cradle rails and rear USB-C overmold cutout.

---

## 2. Hardware & Materials Checklist (BOM)
* **6 × M3 × 4 × 5 mm** brass heat-set inserts (`5.0 mm` OD) — `4×` front corners, `2×` bottom mount
* **4 × M3 × 12 mm** socket-head cap screws (front bezel; `M3 × 10 mm` minimum)
* **2 × M3 × 10 mm** socket-head cap screws (pod-to-mount)
* **6 × M2 × 5 mm** or **M2 × 6 mm** screws (`4×` LCD into `front_bezel` plastic standoffs, `2×` `nano_spine` front retention into `nano_tray`)
* **Optional (`mount_desk`):** 12–14 US quarters (~75–80 g) or stick-on `1/4 oz` wheel weights, `4× 10 mm` silicone bumper pads (`desk_base_lid` is a flush press-fit cover)
* **Optional (`mount_monitor_saddle`):** `1 mm` adhesive felt or EVA foam strips on all bezel/rear contact surfaces (**critical for OLED protection**), plus optional 4–6 quarters in the rear counterweight pocket

---

## 3. AMS Pro 3-Slot Filament Loadout & Bambu Studio Settings
* **Slot A1:** **Matte Black PLA** *(shell + chosen mount)*
* **Slot A2:** **Red PLA** *(`red_trim`)*
* **Slot A3:** **Baby Blue PLA** *(`robot_inset`)*

### Global Settings (`Bambu Lab P2S 0.4 nozzle`)
* **Build Plate:** Bambu Smooth PEI Plate (or Textured PEI)
* **Process Preset:** `0.20mm Standard @BBL P2S`
* **Wall loops:** `4`
* **Top / bottom shells:** `4` top / `3` bottom
* **Sparse infill:** `15%` **Gyroid**
* **Wall generator:** **`Arachne`**
* **Initial layer speed:** `45 mm/s` (infill `80 mm/s`)
* **Support:** **OFF** globally
* **Prime tower:** **Enable** + **Rib wall** (Width `35 mm`). Bambu Studio automatically omits it on single-color plates.
* **Flushing volumes:** Multiplier `1.00`. Check that **Black → Baby Blue** is ≥ **`500 mm³`** so Matte Black does not bleed into the Baby Blue on layers 1–3.

### Plate-by-Plate Layout
* **Plate A (2-Color Face-Down, 3 swaps on Layers 1–3):**
  1. Drag `front_bezel.stl` and `robot_inset.stl` in together and click **Yes** to load them as one multi-part object.
  2. In the **Objects** tab, place `robot_inset.stl` **below** `front_bezel.stl`.
  3. Assign filaments: `front_bezel` → **A1 (Matte Black)**, `robot_inset` → **A3 (Baby Blue)**. Smooth PEI plate recommended.
* **Plate B (Single-Color Matte Black, 0 swaps):** `main_body.stl`, `nano_tray.stl`, `nano_spine.stl`, plus your chosen mount (`mount_desk.stl` + `desk_base_lid.stl`, `mount_monitor_saddle.stl`, or `mount_tripod_tab.stl`).
* **Plate C (Single-Color Red, 0 swaps):** `red_trim.stl`.

---

## 4. Assembly Steps
1. **Install M3 heat-set inserts:** Press **6 × M3 × 4 × 5 mm** inserts flush into `main_body` (`4×` front corner columns + `2×` bottom mount bosses). Keep the mating faces clean and flat.
2. **Prep the Waveshare 2" LCD:** Unscrew and remove the tiny factory brass standoffs from the 4 corners of the LCD PCB.
3. **Mount the LCD:** Seat the LCD face-down into `front_bezel` with the **8-pin PH2.0 connector on the RIGHT (`+X`)** when viewed from the front. Secure with **4 × M2 × 5/6 mm** screws into the 4 plastic standoffs (snug, do not overtighten).
4. **Wire & seat the Arduino Nano:**
   * Glue `nano_tray` inside `main_body` with CA gel, pressed flush against the top ceiling and rear wall (its corner crescent auto-indexes around the top-left M3 boss).
   * Plug the 8-pin PH2.0-to-Dupont cable into the LCD and attach the Dupont jumpers to the downward headers on the Arduino Nano.
   * Slide the Nano into `nano_tray` until the USB-C port aligns with the rear cutout, slide `nano_spine` into the closed rear bridge pocket, and lock the front with **2 × M2 × 5/6 mm** screws.
5. **Close the pod:**
   * Place `red_trim` onto the `main_body` alignment lip (notch gaps align with the top/bottom black ROG bridges).
   * Seat `front_bezel` over `red_trim` and tighten **4 × M3 × 12 mm** socket-head screws from the front corners.
6. **Attach your mount:** Bolt `mount_desk`, `mount_monitor_saddle`, or `mount_tripod_tab` to the bottom of `main_body` using **2 × M3 × 10 mm** screws. Route the USB-C cable through the rear C-clip.

---

## 5. Parameter Tuning Guide (`quota_display_v1.scad`)
| Symptom | Parameter to Adjust |
| :--- | :--- |
| Black shows through Baby Blue robot inlay | Raise `robot_inlay_depth` (`0.60` → `0.80`) |
| LCD M2 holes slightly off vertically (`29.5` vs `30.0`) | Adjust `lcd_hole_dy` (`29.8`) |
| M2 screws too tight / loose in LCD bosses | Adjust `m2_pilot_d` (`1.75` → `1.85` looser, `1.65` tighter) |
| M3 heat-set insert spins / too tight | Adjust `m3_insert_hole_d` (`4.30` → `4.20` tighter, `4.40` looser) |
| Arduino Nano clone is shorter (`43.2 mm`) | Set `nano_pcb_len = 43.2` |
| XG34WCDG rear chassis step differs | Adjust `mon_rear_step_z` (`12.0`) |
| Desk stand viewing angle | Adjust `desk_tilt_deg` (`15.0`) |
