// ============================================================================
// ANTIGRAVITY QUOTA DISPLAY — MODULAR ROG-STYLE ENCLOSURE (v1.0)
// Target Printer: Bambu Lab P2S + AMS Pro (zero-swap multi-color parts)
//
// Core Pod + 3 Interchangeable Bolt-On Mounts:
//   1. mount_desk          : Weighted 18 deg desk stand (recommended, zero OLED risk)
//   2. mount_monitor_saddle: Zero-clamp felt-padded gravity saddle for Asus ROG XG34WCDG
//   3. mount_tripod_tab    : 1/4"-20 top chassis mount adapter
//
// Hardware per unit:
//   - 6x M3 x 4 x 5mm brass heat-set inserts (4x front corners, 2x bottom mount)
//   - 4x M3 x 12mm socket-head cap screws (front bezel; M3x10 minimum)
//   - 2x M3 x 10mm socket-head cap screws (pod-to-mount)
//   - 4x M2 x 5mm or M2 x 6mm screws (Waveshare 2" LCD into self-tapping bosses)
//   - Waveshare 2-inch IPS LCD (58.0 x 35.0 mm PCB, PH2.0 on RIGHT, standoffs removed)
//   - Arduino Nano USB-C (45.0 x 18.0 mm, downward headers + Dupont jumpers)
// ============================================================================

/* [Render Part Selection] */
part = "assembly"; // ["assembly", "assembly_exploded", "front_bezel", "main_body", "nano_tray", "nano_spine", "red_trim", "robot_inset", "mount_desk", "desk_base_lid", "mount_monitor_saddle", "mount_tripod_tab", "fit_jig", "nano_jig"]
preview_mount = "desk"; // ["desk", "monitor_saddle", "tripod", "none"]
show_electronics = true; // Ghosted LCD + Nano + Dupont envelope in assembly views

/* [Global Resolution] */
$fn = 48;

/* [Pod Shell Dimensions (mm)] */
pod_w         = 110.0; // Overall width (widened left cheek for robot inset + Nano)
pod_h         = 60.0;  // Overall height
pod_d         = 58.0;  // Overall depth (front Z=0 to rear Z=58)
pod_ch        = 8.0;   // 45-degree corner chamfer size
wall          = 3.2;   // Side/top/bottom shell wall thickness
rear_wall     = 3.0;   // Rear face thickness
front_d       = 9.0;   // Front bezel depth (Z = 0 .. 9.0)
trim_t        = 2.0;   // Red accent trim thickness (Z = 9.0 .. 11.0)
bevel_front   = 2.0;   // Front outer edge bevel
bevel_back    = 6.0;   // Rear outer edge bevel
bezel_face_t  = 2.4;   // Front solid face thickness around screen

/* [ROG Accent Bridges (Matte Black Tabs Over Red Trim)] */
top_bridge_hw = 22.0;  // Half-width of top-center black bridge
bot_bridge_hw = 26.0;  // Half-width of bottom-center black bridge
bridge_inset  = 2.6;   // Radial inset depth of red trim at bridges
bridge_clear  = 0.25;  // Clearance between bridge tab and red trim

/* [Waveshare 2-inch IPS LCD (Landscape, PH2.0 on RIGHT +X)] */
lcd_pcb_w     = 58.0;  // Official PCB width
lcd_pcb_h     = 35.0;  // Official PCB height
lcd_pcb_t     = 1.6;   // PCB thickness
lcd_pcb_r     = 1.5;   // PCB corner radius
lcd_glass_t   = 2.4;   // Glass + metal frame height in front of PCB
lcd_hole_dx   = 53.0;  // Horizontal hole pitch (58.0 - 2*2.50)
lcd_hole_dy   = 29.8;  // Vertical hole pitch (splits 30.0 drawing vs 29.5 measured)
lcd_aa_w      = 40.8;  // Active display width
lcd_aa_h      = 30.6;  // Active display height
lcd_aa_off_x  = -1.5;  // Active area X offset from PCB center (shifted toward right PH2.0)
lcd_aa_off_y  = 0.0;   // Active area Y offset from PCB center
lcd_win_margin= 0.4;   // Window margin around active area
lcd_win_bevel = 1.8;   // Outward 45-deg bezel chamfer at Z=0
lcd_cx        = -11.0; // Screen center X inside pod (viewer's RIGHT when upright)
lcd_cy        = 0.0;   // Screen center Y inside pod
m2_pilot_d    = 1.75;  // Self-tapping pilot bore for M2x5/M2x6 screws
m2_boss_od    = 4.6;   // Outer diameter of LCD mounting bosses
m2_pilot_depth= 3.9;   // Blind pilot depth (does not pierce front face)

/* [Robot Emoji Flush AMS Inlay (Baby Blue PLA, Face-Down Layers 1-3)] */
robot_cx          = 30.5; // Centered on left cheek (viewer's LEFT when upright)
robot_cy          = 0.0;
robot_scale       = 1.0;  // Uniform scale (1.0 = ~22.5 x 23.5 mm)
robot_inlay_depth = 0.60; // 3 layers @ 0.20mm (only 3 AMS swaps, flush on build plate)

/* [M3 Fasteners & Heat-Set Inserts] */
m3_clear_d      = 3.4;   // M3 shaft clearance
m3_cbore_d      = 6.0;   // M3 socket-head cap counterbore
m3_cbore_depth  = 3.3;   // Counterbore depth
m3_insert_hole_d= 4.30;  // Bore for M3 x 4 x 5.0mm OD brass inserts
m3_insert_depth = 5.2;   // Insert depth + melt relief
m3_boss_od      = 8.8;   // Boss OD around M3 insert
bezel_screw_x   = 45.5;  // 4 front corner screws X
bezel_screw_y   = 22.0;  // 4 front corner screws Y
mount_screw_x   = 24.0;  // 2 bottom mount screws X
mount_screw_z   = 34.0;  // 2 bottom mount screws Z

/* [Arduino Nano USB-C (Downward Headers + Dupont Jumpers)] */
nano_pcb_len  = 45.0;  // PCB length (classic 45mm; some clones 43.2mm)
nano_pcb_w    = 18.0;  // PCB width
nano_pcb_t    = 1.6;   // PCB thickness
nano_clear    = 0.50;  // Slide-in rail clearance per side (19.0mm channel for 18.0-18.5mm clones)
nano_cx       = 30.5;  // Centered in left bay behind robot inset (viewer's LEFT)
nano_pcb_y    = 11.5;  // PCB bottom plane Y (headers + Duponts hang down to ~Y=-5)
nano_rear_z   = pod_d - rear_wall - 0.5; // 54.5mm
usbc_cut_w    = 13.5;  // USB-C overmold cutout width
usbc_cut_h    = 8.5;   // USB-C overmold cutout height
usbc_cut_r    = 2.5;   // USB-C cutout corner radius

/* [Mount 1: Weighted Desk Stand (15 deg Tilt)] */
desk_tilt_deg   = 15.0;
desk_base_w     = 96.0;
desk_base_d     = 72.0;
desk_base_ch    = 7.0;
desk_pivot_z    = 22.0;
desk_base_y_off = 2.0;
lid_nub_protrude= 0.40; // Spring-grip nub protrusion per side on desk_base_lid

/* [Mount 2: Asus ROG XG34WCDG Zero-Clamp Gravity Saddle] */
mon_bezel_thick    = 8.3;  // Measured monitor top bezel thickness
mon_pad_thick      = 1.0;  // 1mm adhesive felt/EVA foam pad allowance
mon_front_lip_drop = 4.5;  // < 6.0mm max so it never touches active OLED
mon_rear_drop      = 76.0; // Clears ~70mm thin OLED zone to rest on rear chassis
mon_rear_step_z    = 12.0; // Step back from front bezel to thick rear chassis
mon_vent_arch_h    = 3.0;  // Relief arch height above top monitor vents

// ============================================================================
// DERIVED CONSTANTS
// ============================================================================
body_start_z = front_d + trim_t; // 11.0 mm
lip_z        = 1.4;              // Forward alignment lip on main_body
lip_clear    = 0.25;
world_nano_x = -nano_cx;         // -30.5 in upright world coords (viewer's LEFT)
eps          = 0.05;

// ============================================================================
// 2D & 3D PRIMITIVES
// ============================================================================
module oct_2d(w, h, ch) {
    hw = w / 2;
    hh = h / 2;
    c  = min(ch, min(hw, hh) - 0.1);
    polygon([
        [-hw + c, -hh], [ hw - c, -hh],
        [ hw, -hh + c], [ hw,  hh - c],
        [ hw - c,  hh], [-hw + c,  hh],
        [-hw,  hh - c], [-hw, -hh + c]
    ]);
}

module rounded_rect_2d(w, h, r) {
    hw = w / 2 - r;
    hh = h / 2 - r;
    hull() {
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * hw, sy * hh]) circle(r = r);
    }
}

module bevel_oct(w, h, ch, d, b_bot = 0, b_top = 0) {
    // Chamfered octagon prism along +Z from Z=0 to Z=d
    hull() {
        if (b_bot > 0) {
            linear_extrude(0.01) oct_2d(w - 2*b_bot, h - 2*b_bot, max(0.5, ch - b_bot*0.6));
            translate([0, 0, b_bot])
                linear_extrude(0.01) oct_2d(w, h, ch);
        } else {
            linear_extrude(0.01) oct_2d(w, h, ch);
        }
        if (b_top > 0) {
            translate([0, 0, d - b_top])
                linear_extrude(0.01) oct_2d(w, h, ch);
            translate([0, 0, d - 0.01])
                linear_extrude(0.01) oct_2d(w - 2*b_top, h - 2*b_top, max(0.5, ch - b_top*0.6));
        } else {
            translate([0, 0, d - 0.01])
                linear_extrude(0.01) oct_2d(w, h, ch);
        }
    }
}

module cbore_hole_bridged(d_clear, d_cbore, cbore_depth, total_depth, layer_h = 0.20) {
    // Face-down printable counterbore with 1-layer bridge slot for clean M3 bore
    translate([0, 0, -eps])
        cylinder(d = d_cbore, h = cbore_depth + eps);
    // 1-layer bridge transition
    translate([0, 0, cbore_depth])
        intersection() {
            cylinder(d = d_cbore, h = layer_h + eps);
            cube([d_clear, d_cbore + 1, layer_h * 2 + 0.2], center = true);
        }
    translate([0, 0, cbore_depth - eps])
        cylinder(d = d_clear, h = total_depth - cbore_depth + 2*eps);
}

// ============================================================================
// ROBOT EMOJI 2D PROFILE
// ============================================================================
module robot_outer_2d(s = 1.0, extra_r = 0) {
    scale([s, s]) offset(r = extra_r) {
        // Main rounded square head
        rounded_rect_2d(17.5, 16.5, 3.8);
        // Side ear blocks joined by solid necks
        for (sx = [-1, 1]) {
            translate([sx * 9.8, 0]) rounded_rect_2d(2.4, 6.8, 0.9);
            translate([sx * 8.4, 0]) square([2.2, 4.2], center = true);
        }
        // Antenna collar + bulb on top
        translate([0, 8.6]) rounded_rect_2d(6.8, 2.2, 0.9);
        translate([0, 9.6]) square([2.2, 2.4], center = true);
        translate([0, 11.4]) circle(d = 4.4);
    }
}

module robot_face_cutouts_2d(s = 1.0) {
    scale([s, s]) {
        // Two circular eyes
        for (sx = [-1, 1])
            translate([sx * 4.3, 1.6]) circle(d = 4.2);
        // Rounded triangle nose
        translate([0, -0.9]) offset(r = 0.4)
            polygon([[-1.2, -1.0], [1.2, -1.0], [0, 1.4]]);
        // Segmented mouth (4 tooth slots)
        translate([0, -4.6]) difference() {
            rounded_rect_2d(9.4, 2.8, 1.0);
            for (x_div = [-2.1, 0, 2.1])
                square([0.75, 3.4], center = true);
        }
    }
}

module robot_shape_2d(s = 1.0) {
    difference() {
        robot_outer_2d(s, 0);
        robot_face_cutouts_2d(s);
    }
}

// ============================================================================
// PART 1: FRONT BEZEL (Matte Black PLA, prints face-down at Z=0)
// ============================================================================
module part_front_bezel() {
    difference() {
        union() {
            // Outer chamfered octagon shell
            bevel_oct(pod_w, pod_h, pod_ch, front_d, b_bot = bevel_front, b_top = 0);
        }

        // Hollow interior cavity behind bezel_face_t
        translate([0, 0, bezel_face_t])
            linear_extrude(front_d - bezel_face_t + eps)
                oct_2d(pod_w - 2*wall, pod_h - 2*wall, max(2.0, pod_ch - wall*0.6));

        // Beveled LCD active area window
        translate([lcd_cx + lcd_aa_off_x, lcd_cy + lcd_aa_off_y, -eps]) {
            win_w = lcd_aa_w + 2*lcd_win_margin;
            win_h = lcd_aa_h + 2*lcd_win_margin;
            hull() {
                linear_extrude(0.01)
                    square([win_w + 2*lcd_win_bevel, win_h + 2*lcd_win_bevel], center = true);
                translate([0, 0, bezel_face_t + 2*eps])
                    linear_extrude(0.01)
                        square([win_w, win_h], center = true);
            }
        }

        // Flush AMS inlay cavity for baby-blue robot (0.00mm gap; black fills eyes/nose/mouth)
        translate([robot_cx, robot_cy, -eps])
            linear_extrude(robot_inlay_depth + eps)
                robot_shape_2d(robot_scale);

        // 4x Corner M3 counterbored screw holes
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bezel_screw_x, sy * bezel_screw_y, 0])
                cbore_hole_bridged(m3_clear_d, m3_cbore_d, m3_cbore_depth, front_d + eps);
    }

    // Add 4x corner screw bosses & 4x LCD M2 standoffs & Nano front stop rib
    difference() {
        union() {
            // 4x Corner M3 screw bosses inside cavity
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * bezel_screw_x, sy * bezel_screw_y, bezel_face_t - eps])
                    cylinder(d = m3_boss_od, h = front_d - bezel_face_t + eps);

            // 4x Waveshare LCD M2 self-tapping standoffs
            for (sx = [-1, 1], sy = [-1, 1])
                translate([lcd_cx + sx * lcd_hole_dx/2, lcd_cy + sy * lcd_hole_dy/2, bezel_face_t - eps])
                    cylinder(d = m2_boss_od, h = lcd_glass_t + 0.1 + eps);

            // Nano front retention stop rib (holds Nano when unplugging USB-C)
            nano_front_z = nano_rear_z - nano_pcb_len - 0.3;
            if (nano_front_z > bezel_face_t + 0.5)
                translate([nano_cx, nano_pcb_y + 0.8, bezel_face_t - eps])
                    translate([-4.0, -1.5, 0])
                        cube([8.0, 3.0, nano_front_z - bezel_face_t + eps]);
        }

        // Re-cut 4x M3 clearance bores through bosses
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bezel_screw_x, sy * bezel_screw_y, -eps])
                cylinder(d = m3_clear_d, h = front_d + 2*eps);

        // Cut blind M2 pilot holes into LCD bosses
        for (sx = [-1, 1], sy = [-1, 1])
            translate([lcd_cx + sx * lcd_hole_dx/2, lcd_cy + sy * lcd_hole_dy/2, bezel_face_t + lcd_glass_t + 0.1 - m2_pilot_depth])
                cylinder(d = m2_pilot_d, h = m2_pilot_depth + eps);
    }
}

// ============================================================================
// PART 2: RED ACCENT TRIM (Red PLA, prints flat at Z=0)
// ============================================================================
module part_red_trim() {
    difference() {
        union() {
            // Outer ring matching pod profile
            linear_extrude(trim_t)
                oct_2d(pod_w, pod_h, pod_ch);
            // 4x Corner clamping ears for M3 alignment
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * bezel_screw_x, sy * bezel_screw_y, 0])
                    cylinder(d = m3_boss_od, h = trim_t);
        }

        // Inner hollow cutout (leaves 3.2mm wall + lip clearance)
        translate([0, 0, -eps])
            linear_extrude(trim_t + 2*eps)
                oct_2d(pod_w - 2*wall + 2*lip_clear, pod_h - 2*wall + 2*lip_clear, max(1.5, pod_ch - wall*0.6));

        // Top-center ROG black bridge notch
        translate([-top_bridge_hw, pod_h/2 - bridge_inset, -eps])
            cube([2*top_bridge_hw, bridge_inset + 1, trim_t + 2*eps]);

        // Bottom-center ROG black bridge notch
        translate([-bot_bridge_hw, -pod_h/2 - 1, -eps])
            cube([2*bot_bridge_hw, bridge_inset + 1, trim_t + 2*eps]);

        // 4x Corner M3 pass-through holes
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bezel_screw_x, sy * bezel_screw_y, -eps])
                cylinder(d = m3_clear_d, h = trim_t + 2*eps);
    }
}

// ============================================================================
// PART 3: ROBOT EMOJI AMS INLAY (Baby Blue PLA, pre-aligned to front_bezel at Z=0)
// ============================================================================
module part_robot_inset() {
    translate([robot_cx, robot_cy, 0])
        linear_extrude(robot_inlay_depth)
            robot_shape_2d(robot_scale);
}

// ============================================================================
// PART 4: MAIN BODY (Matte Black PLA, prints back-down in export)
// ============================================================================
module part_main_body_raw() {
    body_len = pod_d - body_start_z;
    nano_cradle_z0 = body_start_z + 1.0; // Z = 12.0
    nano_cradle_len = nano_rear_z - nano_cradle_z0 + 0.5;

    difference() {
        union() {
            // Main rear shell
            translate([0, 0, body_start_z])
                bevel_oct(pod_w, pod_h, pod_ch, body_len, b_bot = 0, b_top = bevel_back);

            // Top & bottom matte-black ROG bridge tabs extending forward over red_trim
            translate([-top_bridge_hw + bridge_clear, pod_h/2 - bridge_inset + bridge_clear, front_d + 0.1])
                cube([2*(top_bridge_hw - bridge_clear), bridge_inset - bridge_clear, trim_t - 0.1 + eps]);
            translate([-bot_bridge_hw + bridge_clear, -pod_h/2, front_d + 0.1])
                cube([2*(bot_bridge_hw - bridge_clear), bridge_inset - bridge_clear, trim_t - 0.1 + eps]);

            // Forward alignment lip into red_trim
            translate([0, 0, body_start_z - lip_z])
                linear_extrude(lip_z + eps)
                    difference() {
                        oct_2d(pod_w - 2*wall - 2*lip_clear, pod_h - 2*wall - 2*lip_clear, max(1.5, pod_ch - wall*0.6));
                        oct_2d(pod_w - 2*wall - 2*lip_clear - 2.8, pod_h - 2*wall - 2*lip_clear - 2.8, max(1.0, pod_ch - wall*0.6 - 1.0));
                    }
        }

        // Hollow interior cavity
        translate([0, 0, body_start_z - lip_z - eps])
            linear_extrude(pod_d - rear_wall - (body_start_z - lip_z) + eps)
                oct_2d(pod_w - 2*wall, pod_h - 2*wall, max(2.0, pod_ch - wall*0.6));

        // Rear USB-C cutout aligned to Arduino Nano
        translate([nano_cx, nano_pcb_y + nano_pcb_t + 1.6, pod_d - rear_wall - eps])
            linear_extrude(rear_wall + 2*eps)
                rounded_rect_2d(usbc_cut_w, usbc_cut_h, usbc_cut_r);

        // Bottom mount M3 insert bores (in reinforced bottom wall)
        for (sx = [-1, 1])
            translate([sx * mount_screw_x, -pod_h/2 - eps, mount_screw_z])
                rotate([-90, 0, 0])
                    cylinder(d = m3_insert_hole_d, h = m3_insert_depth + eps);

        // Bottom mount alignment slot
        translate([-8.0, -pod_h/2 - eps, mount_screw_z - 2.0])
            cube([16.0, 1.5 + eps, 4.0]);
    }

    // Internal bosses & Arduino Nano vertical slide-in cradle
    // 1. 4x Corner M3 insert columns (grow straight up from rear wall when printing back-down)
    difference() {
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bezel_screw_x, sy * bezel_screw_y, body_start_z])
                cylinder(d = m3_boss_od, h = pod_d - rear_wall - body_start_z + eps);

        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bezel_screw_x, sy * bezel_screw_y, body_start_z - eps])
                cylinder(d = m3_insert_hole_d, h = m3_insert_depth + eps);
    }

    // 2. Reinforced bottom mount bosses inside floor
    difference() {
        for (sx = [-1, 1])
            translate([sx * mount_screw_x, -pod_h/2 + wall - eps, mount_screw_z])
                rotate([-90, 0, 0])
                    cylinder(d = m3_boss_od, h = 3.2);
        for (sx = [-1, 1])
            translate([sx * mount_screw_x, -pod_h/2 - eps, mount_screw_z])
                rotate([-90, 0, 0])
                    cylinder(d = m3_insert_hole_d, h = m3_insert_depth + eps);
    }

    // Note: Arduino Nano mounts via the flat-printed drop-in nano_tray + nano_spine
    // (100% compatible with already-printed main_body shells after flush-cutting old rails).
}

module part_main_body_print() {
    // Rotate 180 deg around X so rear face Z=pod_d sits flat on Z=0
    translate([0, 0, pod_d])
        rotate([180, 0, 0])
            part_main_body_raw();
}

// ============================================================================
// PART 4B: DROP-IN NANO TRAY & SPINE (Matte Black PLA, ~12 min flat rescue print)
// Zero fragile legs, 19.0mm open channel, closed rear bridge + 2x front M2 screws
// ============================================================================
module part_nano_tray_raw() {
    tray_top_y  = pod_h/2 - wall;          // +26.8mm (interior top ceiling)
    tray_z0     = body_start_z + 3.0;      // 14.0mm (leaves Z=9..14 for front M2 ears)
    tray_z1     = pod_d - rear_wall;       // 55.0mm (interior rear wall)
    tray_len    = tray_z1 - tray_z0;       // 41.0mm
    rail_x_in   = nano_pcb_w/2 + nano_clear; // 9.5mm (19.0mm channel)
    tray_wall_t = 2.6;                     // Sturdy side walls
    ear_x       = rail_x_in + 1.8;         // 11.3mm from nano_cx

    difference() {
        union() {
            // Top ceiling glue plate
            translate([nano_cx - (rail_x_in + tray_wall_t), tray_top_y - 2.4, tray_z0])
                cube([2 * (rail_x_in + tray_wall_t), 2.4, tray_len]);

            for (sx = [-1, 1]) {
                // Sturdy 2.6mm side guide wall (stops at Y=nano_pcb_y so Duponts hang in open air)
                translate([nano_cx + sx * (rail_x_in + tray_wall_t/2) - tray_wall_t/2, nano_pcb_y, tray_z0])
                    cube([tray_wall_t, tray_top_y - nano_pcb_y, tray_len]);

                // Front M2 boss thickening
                translate([nano_cx + sx * ear_x - 2.1, nano_pcb_y, tray_z0])
                    cube([4.2, 6.5, 8.0]);

                // Support-free 45-deg chamfered upper PCB stop ledge
                hull() {
                    translate([nano_cx + sx * (rail_x_in - 0.6) - 0.6, nano_pcb_y + nano_pcb_t + 0.35, tray_z0])
                        cube([1.2, 0.5, tray_len]);
                    translate([nano_cx + sx * rail_x_in - 0.1, nano_pcb_y + nano_pcb_t + 1.55, tray_z0])
                        cube([0.2, 0.5, tray_len]);
                }

                // Full-height rear PCB stop cheek (anchored to top ceiling, clear of USB-C)
                translate([nano_cx + sx * 8.0 - 1.0, nano_pcb_y, nano_rear_z])
                    cube([2.0, tray_top_y - nano_pcb_y, tray_z1 - nano_rear_z]);

                // Rear drop leg for closed slide-in bridge pocket (behind header pins)
                translate([nano_cx + sx * (rail_x_in + tray_wall_t/2) - tray_wall_t/2, nano_pcb_y - 5.2, 51.8])
                    cube([tray_wall_t, 5.2 + eps, 3.2]);
            }

            // Closed rear bottom bridge bar (traps nano_spine positively at the back)
            translate([nano_cx - (rail_x_in + tray_wall_t), nano_pcb_y - 5.2, 51.8])
                cube([2 * (rail_x_in + tray_wall_t), 2.0, 3.2]);
        }

        // Auto-indexing crescent around top-left M3 corner boss
        translate([bezel_screw_x, bezel_screw_y, tray_z0 - eps])
            cylinder(d = m3_boss_od + 0.6, h = tray_len + 2*eps);

        // Rear USB-C pass-through relief
        translate([nano_cx, nano_pcb_y + nano_pcb_t + 1.6, nano_rear_z - eps])
            linear_extrude(tray_z1 - nano_rear_z + 2*eps)
                rounded_rect_2d(usbc_cut_w, usbc_cut_h, usbc_cut_r);

        // 2x Front-access M2 self-tapping pilot holes (+Z into front face Z=tray_z0)
        for (sx = [-1, 1])
            translate([nano_cx + sx * ear_x, nano_pcb_y + 3.0, tray_z0 - eps])
                cylinder(d = m2_pilot_d, h = 6.5 + eps);
    }
}

module part_nano_tray() {
    tray_top_y = pod_h/2 - wall;
    tray_z0    = body_start_z + 3.0;
    translate([-nano_cx, -tray_z0, tray_top_y])
        rotate([-90, 0, 0])
            part_nano_tray_raw();
}

module part_nano_spine_raw() {
    tray_z0   = body_start_z + 3.0; // 14.0mm
    tray_z1   = pod_d - rear_wall;  // 55.0mm
    rail_x_in = nano_pcb_w/2 + nano_clear;
    ear_x     = rail_x_in + 1.8;    // 11.3mm
    base_y    = nano_pcb_y - 3.1;   // 8.4mm (0.1mm above nano_tray rear bridge Y=8.3)

    difference() {
        union() {
            // Low-profile 1.0mm thick center tongue (Y=8.4..9.4 -> 2.1mm SMD clearance for cap/S4/CH340)
            translate([nano_cx - 4.2, base_y, tray_z0 - 2.2])
                cube([8.4, 1.0, (tray_z1 - 0.6) - (tray_z0 - 2.2)]);

            // Subtle mid-zone outer cradle ribs (stop well before rear USB-C SMD cap/diode)
            for (sx = [-1, 1])
                translate([nano_cx + sx * 3.7 - 0.5, base_y + 1.0 - eps, 16.0])
                    cube([1.0, 1.1 + eps, 27.0]);

            // Low-profile front cross-bar strictly below PCB & front solder pads
            translate([nano_cx - (ear_x + 2.3), base_y, tray_z0 - 2.2])
                cube([2 * (ear_x + 2.3), 1.4, 2.1]);

            // 2x Upturned front M2 screw ears (outside +-9.5mm PCB)
            for (sx = [-1, 1])
                translate([nano_cx + sx * ear_x - 2.3, base_y, tray_z0 - 2.2])
                    cube([4.6, 8.7, 2.1]);
        }

        // 2x M2 clearance holes through front ears (exact match to printed nano_tray)
        for (sx = [-1, 1])
            translate([nano_cx + sx * ear_x, nano_pcb_y + 3.0, tray_z0 - 2.2 - eps])
                cylinder(d = 2.4, h = 2.1 + 2*eps);
    }
}

module part_nano_spine() {
    base_y = nano_pcb_y - 3.1;
    translate([-nano_cx, 55.0, -base_y])
        rotate([90, 0, 0])
            part_nano_spine_raw();
}

// ============================================================================
// PART 5: WEIGHTED DESK STAND (Matte Black PLA)
// Upright world frame: Z=0 desk, -Y front facing viewer, +Y back, +X right
// ============================================================================
module part_mount_desk() {
    difference() {
        union() {
            // Chamfered octagonal base slab (11mm tall for generous ballast bay)
            translate([0, desk_base_y_off, 0])
                bevel_oct(desk_base_w, desk_base_d, desk_base_ch, 11.0, b_bot = 0, b_top = 1.5);

            // Tilted cradle pedestal
            hull() {
                translate([0, 0, 10.5])
                    linear_extrude(0.5)
                        oct_2d(68.0, 36.0, 5.0);
                translate([0, 0, desk_pivot_z])
                    rotate([-desk_tilt_deg, 0, 0])
                        translate([0, 0, -5.5])
                            linear_extrude(5.5)
                                oct_2d(64.0, 32.0, 4.0);
            }

            // Alignment tongue into main_body bottom slot
            translate([0, 0, desk_pivot_z])
                rotate([-desk_tilt_deg, 0, 0])
                    translate([-7.8, -1.8, -0.1])
                        cube([15.6, 3.6, 1.4]);
        }

        // Generous central ballast pocket (centered at Y = desk_base_y_off, overlapped seams = no coplanar skin)
        translate([0, desk_base_y_off, 0]) {
            // 1. Flush lid recess (Z = -0.1 .. 2.1, 37.0 x 52.0 mm)
            translate([-18.5, -26.0, -0.1])
                cube([37.0, 52.0, 2.2]);
            // 2. 45-deg inward lid stop lip (Z = 2.0 .. 3.1, shrinks to 35.0 x 50.0 mm)
            hull() {
                translate([-18.5, -26.0, 2.0]) cube([37.0, 52.0, 0.05]);
                translate([-17.5, -25.0, 3.1]) cube([35.0, 50.0, 0.05]);
            }
            // 3. Straight ballast chamber (Z = 3.0 .. 7.6, 35.0 x 50.0 mm — fits 2 quarter stacks or wheel weights)
            translate([-17.5, -25.0, 3.0])
                cube([35.0, 50.0, 4.6]);
            // 4. 45-deg vaulted roof (Z = 7.5 .. 9.5, clean bridge ceiling with 1.5mm solid top)
            hull() {
                translate([-17.5, -25.0, 7.5]) cube([35.0, 50.0, 0.05]);
                translate([-15.5, -23.0, 9.5]) cube([31.0, 46.0, 0.05]);
            }
        }

        // 2x Tilted M3 mounting holes (open stepped bridge — no drilling needed)
        translate([0, 0, desk_pivot_z])
            rotate([-desk_tilt_deg, 0, 0])
                for (sx = [-1, 1])
                    translate([sx * mount_screw_x, 0, -28.0])
                        cbore_hole_bridged(m3_clear_d, 6.5, 22.5, 29.5, layer_h = 0.40);

        // 4x Silicone foot recesses (10.5mm dia x 0.8mm)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * 37.0, desk_base_y_off + sy * 25.0, -eps])
                cylinder(d = 10.5, h = 0.8 + eps);
    }

    // Rear USB-C cable strain-relief C-clip on BACK edge (+Y)
    translate([world_nano_x, desk_base_y_off + desk_base_d/2 - 1.5, 0])
        difference() {
            cylinder(d = 11.0, h = 11.0);
            translate([0, 0, -eps]) cylinder(d = 5.2, h = 11.0 + 2*eps);
            translate([-2.0, 0, -eps]) cube([4.0, 7.0, 11.0 + 2*eps]);
        }
}

module part_desk_base_lid() {
    lid_w = 36.70;
    lid_l = 51.70;
    difference() {
        union() {
            translate([-lid_w/2, -lid_l/2, 0])
                cube([lid_w, lid_l, 2.0]);
            // 4x rounded friction nubs at midpoints of the leaf-spring beams
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * (lid_w/2 + lid_nub_protrude - 1.2), sy * 12.0, 0])
                    cylinder(d = 2.4, h = 2.0);
        }
        // 4x 1.0mm flex relief slots behind 1.2mm leaf-spring beams (12mm long)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * (lid_w/2 - 1.2 - 0.5) - 0.5, sy * 12.0 - 6.0, -eps])
                cube([1.0, 12.0, 2.0 + 2*eps]);
        // Small pry notch on one end
        translate([0, lid_l/2 - 1.5, 1.0])
            cube([6.0, 3.2, 2.0 + 2*eps], center = true);
    }
}

// ============================================================================
// PART 6: ASUS ROG XG34WCDG ZERO-CLAMP GRAVITY SADDLE (Matte Black PLA)
// Upright mount frame: Z=0 is pod underside, Y=0 is M3 screw line
// ============================================================================
module part_mount_monitor_saddle_raw() {
    arm_w = 62.0;
    lip_gap = mon_bezel_thick + 2*mon_pad_thick; // 10.3mm padded bezel slot
    y_contact = -18.0 + lip_gap + mon_rear_step_z;

    difference() {
        union() {
            // Pod mounting plate (Z = -6.0 .. 0.0)
            translate([-arm_w/2, -22.0, -6.0])
                cube([arm_w, 40.0, 6.0]);

            // Alignment tongue
            translate([-7.8, -1.8, -eps])
                cube([15.6, 3.6, 1.4]);

            // Front OLED-safe shallow lip (4.5mm drop, < 6.0mm max)
            translate([-arm_w/2, -22.0, -6.0 - mon_front_lip_drop])
                cube([arm_w, 4.0, mon_front_lip_drop + eps]);

            // Narrow vent-clearing rear drop spine (28mm wide)
            translate([-14.0, 11.0, -6.0 - mon_rear_drop])
                cube([28.0, 7.0, mon_rear_drop + eps]);

            // Rear padded chassis contact foot
            translate([-22.0, min(11.0, y_contact), -6.0 - mon_rear_drop])
                cube([44.0, max(7.0, 18.0 - y_contact), 14.0]);
        }

        // 2x M3 counterbored mounting holes entering from Z = -6.0 upward
        for (sx = [-1, 1])
            translate([sx * mount_screw_x, 0, -6.0 - eps])
                cbore_hole_bridged(m3_clear_d, m3_cbore_d, m3_cbore_depth, 6.0 + 2*eps);

        // Optional coin counterweight pocket in rear foot
        translate([0, 14.5, -6.0 - mon_rear_drop + 4.0])
            cylinder(d = 25.2, h = 11.0);
    }

    // Rear USB-C cable guide C-clip on side arm aligned to Nano
    translate([world_nano_x, 19.5, -6.0 - mon_rear_drop/2])
        difference() {
            cylinder(d = 10.0, h = 12.0);
            translate([0, 0, -eps]) cylinder(d = 5.0, h = 12.0 + 2*eps);
            translate([-1.8, 0, -eps]) cube([3.6, 6.0, 12.0 + 2*eps]);
        }
    translate([world_nano_x, 14.5, -6.0 - mon_rear_drop/2])
        cube([-world_nano_x - 13.0, 3.5, 12.0]);
}

module part_mount_monitor_saddle() {
    // Rotate onto side so it prints 100% support-free
    translate([-6.0, 0, 31.0])
        rotate([0, -90, 0])
            part_mount_monitor_saddle_raw();
}

// ============================================================================
// PART 7: 1/4"-20 TRIPOD TAB (Matte Black PLA)
// ============================================================================
module part_mount_tripod_tab() {
    difference() {
        union() {
            linear_extrude(6.0) oct_2d(70.0, 44.0, 5.0);
            translate([-7.8, -1.8, 6.0 - eps]) cube([15.6, 3.6, 1.4]);
        }
        // 2x M3 counterbored mount holes
        for (sx = [-1, 1])
            translate([sx * mount_screw_x, 0, -eps])
                cbore_hole_bridged(m3_clear_d, m3_cbore_d, m3_cbore_depth, 6.0 + 2*eps);
        // 1/4"-20 clearance hole + washer recess
        translate([0, 0, -eps]) cylinder(d = 6.8, h = 6.0 + 2*eps);
        translate([0, 0, 4.0]) cylinder(d = 14.5, h = 2.0 + eps);
    }
}

// ============================================================================
// PART 8 & 9: FIT-TEST JIGS
// ============================================================================
module part_fit_jig() {
    // Compact hardware test swatch: M3 insert bore, M2 LCD pilot bore, M3 counterbore
    difference() {
        linear_extrude(6.0) rounded_rect_2d(36.0, 26.0, 4.0);
        // M3 heat-set insert test bore
        translate([-10.0, 0, 6.0 - m3_insert_depth])
            cylinder(d = m3_insert_hole_d, h = m3_insert_depth + eps);
        // M2 LCD pilot test bore
        translate([0, 0, 6.0 - m2_pilot_depth])
            cylinder(d = m2_pilot_d, h = m2_pilot_depth + eps);
        // M3 bridged counterbore
        translate([10.0, 0, 0])
            cbore_hole_bridged(m3_clear_d, m3_cbore_d, m3_cbore_depth, 6.0 + eps);
    }
}

module part_nano_jig() {
    // Print the real flat nano_tray + nano_spine side by side (~12 min total, zero fragile legs)
    translate([-18.0, 0, 0]) part_nano_tray();
    translate([ 18.0, 0, 0]) part_nano_spine();
}

// ============================================================================
// GHOSTED ELECTRONICS (For Assembly Visual Clearance Verification)
// ============================================================================
module ghost_electronics() {
    // Waveshare 2" LCD
    translate([lcd_cx, lcd_cy, bezel_face_t + lcd_glass_t]) {
        color([0.1, 0.3, 0.7, 0.45])
            linear_extrude(lcd_pcb_t) rounded_rect_2d(lcd_pcb_w, lcd_pcb_h, lcd_pcb_r);
        color([0.05, 0.05, 0.08, 0.65])
            translate([lcd_aa_off_x, lcd_aa_off_y, -lcd_glass_t])
                linear_extrude(lcd_glass_t) square([lcd_aa_w, lcd_aa_h], center = true);
        // Right-side PH2.0 connector (Pod -X = viewer's RIGHT)
        color([0.9, 0.9, 0.85, 0.6])
            translate([-lcd_pcb_w/2 + 3.5, 0, lcd_pcb_t])
                cube([5.0, 18.0, 4.5], center = true);
    }
    // Arduino Nano USB-C + downward headers/Dupont envelope
    translate([nano_cx, nano_pcb_y, nano_rear_z - nano_pcb_len]) {
        color([0.1, 0.5, 0.3, 0.5])
            translate([-nano_pcb_w/2, 0, 0])
                cube([nano_pcb_w, nano_pcb_t, nano_pcb_len]);
        // Dupont jumper envelope below PCB
        color([0.2, 0.2, 0.2, 0.35])
            translate([-nano_pcb_w/2 + 1.0, -16.0, 3.0])
                cube([nano_pcb_w - 2.0, 16.0, nano_pcb_len - 6.0]);
    }
}

// ============================================================================
// ASSEMBLY & PART DISPATCH
// ============================================================================
module pod_in_mount_frame(exp = 0) {
    // Maps Pod (x, y, z) -> Upright Mount Frame:
    // X = -x (Viewer's Left = -X, Right = +X)
    // Y = z - mount_screw_z (Front = -Y, Back = +Y, Screw line = 0)
    // Z = y + pod_h/2 (Pod underside = 0, Top = +pod_h)
    translate([0, -mount_screw_z, pod_h/2])
        rotate([0, 0, 180])
            rotate([90, 0, 0]) {
                color([0.15, 0.15, 0.17]) translate([0, 0, -exp]) part_front_bezel();
                color([0.85, 0.12, 0.12]) translate([0, 0, front_d]) part_red_trim();
                color([0.55, 0.80, 0.95]) translate([0, 0, -exp * 1.5]) part_robot_inset();
                color([0.15, 0.15, 0.17]) translate([0, 0, exp]) part_main_body_raw();
                color([0.25, 0.25, 0.28]) translate([0, 0, exp]) part_nano_tray_raw();
                color([0.25, 0.25, 0.28]) translate([0, -exp*0.5, exp]) part_nano_spine_raw();
                if (show_electronics) ghost_electronics();
            }
}

module show_assembly(exploded = false) {
    exp = exploded ? 18.0 : 0.0;

    if (preview_mount == "desk") {
        color([0.18, 0.18, 0.20]) part_mount_desk();
        color([0.14, 0.14, 0.16]) translate([0, desk_base_y_off, -exp]) part_desk_base_lid();
        translate([0, 0, desk_pivot_z + exp])
            rotate([-desk_tilt_deg, 0, 0])
                pod_in_mount_frame(exp);
    } else if (preview_mount == "monitor_saddle") {
        translate([0, 0, mon_rear_drop + 6.0]) {
            color([0.18, 0.18, 0.20]) translate([0, 0, -exp]) part_mount_monitor_saddle_raw();
            pod_in_mount_frame(exp);
        }
    } else if (preview_mount == "tripod") {
        color([0.18, 0.18, 0.20]) translate([0, 0, -exp]) part_mount_tripod_tab();
        translate([0, 0, 6.0])
            pod_in_mount_frame(exp);
    } else {
        pod_in_mount_frame(exp);
    }
}

if (part == "assembly")                 show_assembly(false);
else if (part == "assembly_exploded")   show_assembly(true);
else if (part == "front_bezel")         part_front_bezel();
else if (part == "main_body")           part_main_body_print();
else if (part == "nano_tray")           part_nano_tray();
else if (part == "nano_spine")          part_nano_spine();
else if (part == "red_trim")            part_red_trim();
else if (part == "robot_inset")         part_robot_inset();
else if (part == "mount_desk")          part_mount_desk();
else if (part == "desk_base_lid")       part_desk_base_lid();
else if (part == "mount_monitor_saddle") part_mount_monitor_saddle();
else if (part == "mount_tripod_tab")    part_mount_tripod_tab();
else if (part == "fit_jig")             part_fit_jig();
else if (part == "nano_jig")            part_nano_jig();
