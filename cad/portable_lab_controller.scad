/*
  Portable lab controller — PARAMETRIC CONCEPT, not a fit-verified production model.
  Units: millimetres.

  Default concept: landscape handheld enclosure; TFT on the left, joystick on the right,
  four side tact-button plungers, and a provisional guarded 2x22 DevKit header pattern exiting through the rear.

  IMPORTANT: Dimensions for ESP, TFT, NRF24, joystick, IR modules and TP4056 are provisional
  reference envelopes. Confirm the actual boards with calipers before printing the final case.
  No GPIO assignment or power wiring is encoded in this model.

  Open in OpenSCAD and set render_mode to one of:
    "exploded"      assembly overview, default
    "closed"        assembled enclosure with component envelopes
    "front_shell"   export the front half
    "rear_shell"    export the rear tray, automatically placed on Z=0
    "button_caps"   print four side-button plungers
    "header_caps"   print one removable cover for both 1x22 header rows
    "fit_coupon"    print a small clearance/tolerance test
    "layout"        top-view component envelopes

  For an STL: select the desired part, press F6 (Render), then File > Export > Export as STL.
*/

$fn = 48;

// ------------------------- User-adjustable parameters -------------------------
render_mode = "exploded";
show_component_envelopes = true;
show_button_plungers = true;
show_header_models = true;

// Main shell. All external dimensions fit within the A1 mini's nominal 180 mm cube.
body_w = 160;
body_h = 96;
body_d = 38;
corner_r = 14;
wall = 2.2;
front_skin = 2.4;
rear_skin = 2.4;
front_depth = 8;

// FDM fit allowances. Calibrate with the included fit_coupon before final printing.
button_hole_d = 5.4;
button_shaft_d = 4.7;
button_head_d = 8.0;
button_head_t = 1.6;
button_shaft_len = 5.2;
button_ys = [35, 51];
button_z = front_depth / 2;

// User reports a 5.8 x 3.8 cm TFT PCB in landscape orientation; hole pattern/stack are not measured.
// Keep the outline adjustable until the slot centers, board thickness, and SD-slot clearance are checked.
tft_board_w = 58.0;
tft_board_h = 38.0;
tft_board_t = 2.0; // Provisional PCB thickness, not measured
tft_x = 7;
tft_y = 29;
// One similar 1.8-inch module listing gives 4 x 2 mm mounting slots; verify this board.
tft_hole_w = 4.0;
tft_hole_h = 2.0;
tft_hole_offset_x = 3.0;
tft_hole_offset_y = 3.0;
tft_hole_slot_angle = 0;
// Provisional standoffs place the PCB behind the front-facing LCD stack.
tft_mount_plane_z = 5.2; // PCB underside / top of support bosses
tft_screen_stack_t = 2.8;
tft_mount_boss_d = 4.8;
tft_mount_pilot_d = 1.8;
tft_mount_pilot_depth = 2.0;
// Viewing opening approximates a similar module's active area; adjust to the actual TFT bezel.
tft_window_w = 35;
tft_window_h = 28;
tft_window_r = 1.5;
tft_window_x = tft_x + (tft_board_w - tft_window_w) / 2;
tft_window_y = tft_y + (tft_board_h - tft_window_h) / 2;

// KY-023-style joystick reference envelope. Exact stem and hole sizes vary by module.
joy_board_w = 34;
joy_board_h = 39;
joy_center_x = 123;
joy_center_y = 48;
joy_hole_d = 12;
joy_envelope_z = 5;
joy_envelope_h = 17;

// Photo suggests an ESP32-S3-DevKitC-1-like board; exact model, pin count, and USB-C clone are unconfirmed.
// PCB outline follows the official 25.4 x 62.74 mm reference provisionally; measure the actual board.
esp_board_w = 25.4;
esp_board_l = 62.74;
esp_board_t = 1.6;
esp_component_stack_h = 11.0; // Total thickness from rear PCB face to tallest front-side component
esp_x = 78;
esp_y = 30;
// PCB back face is near the rear shell for a provisional 2x22 external header layout.
esp_pcb_back_z = 32.6;
esp_header_pin_len = 11.5;
esp_usb_cut_w = 22.5;
esp_usb_cut_h = 7.0;
esp_usb_x = esp_x + (esp_board_w-esp_usb_cut_w)/2;
esp_usb_z = 27;

// Common nRF24L01+ PA/LNA envelope with external SMA antenna (reference only).
nrf_board_l = 41;
nrf_board_w = 15.5;
nrf_board_h = 12.2;
// The preview mounts the module on edge so a typical SMA connector can exit the left side.
// This assumes a right-angle header/bracket or short wired mount; change after inspecting the module.
nrf_x = 3;
nrf_y = 36;
nrf_z = 11;
sma_hole_d = 6.5;
sma_y = 72;
sma_z = 18.75;

// Battery reference: PL/LP103450, nominally 52.5 x 35 x 10.2 mm for one listing.
// Keep this editable: actual pouch packs, protection boards and wire exits vary.
batt_l = 52.5;
batt_w = 35;
batt_t = 10.2;
batt_x = 22;
batt_y = 7;
batt_clear_z = 0.4;

// Generic Type-C TP4056 reference and a separate unknown power-regulator envelope.
tp_w = 28;
tp_h = 17;
tp_t = 5.6;
tp_x = 67;
tp_y = 3;
tp_z = 11;
tp_usb_x = 80;
tp_usb_z = 12.5;
tp_usb_cut_w = 10;
tp_usb_cut_h = 4.5;

power_w = 28;
power_h = 20;
power_t = 8;
power_x = 67;
power_y = 69;
power_z = 5;

// IR windows only: actual receiver/LED package and PCB are not yet identified.
ir_hole_d = 4.5;
ir_xs = [53, 63];
ir_z = 4.2;

// Default keeps the full provisional 2x22 DevKit header accessible; verify count/pitch on the actual board.
// Pins exit through the rear shell; signal assignments and exact header length remain TBD.
pin_rows = 2;
pin_cols = 22;
pin_pitch = 2.54;
esp_pin_center_margin = 1.27;
pin_row_spacing = esp_board_w - 2*esp_pin_center_margin;
pin_end_margin = (esp_board_l - (pin_cols-1)*pin_pitch)/2;
pin_first_x = esp_x + esp_pin_center_margin;
pin_hole_d = 1.2;
pin_field_margin = 3.0;
pin_body_t = 2.5;
pin_guard_depth = 4.0;
pin_guard_wall = 1.4;
pin_cap_wall = 1.4;
pin_cap_depth = 10.0;

// Screw posts: provisional M2 self-tapping screw pilots, to be checked against chosen fasteners.
screw_xy = [[14,14], [body_w-14,14], [14,body_h-14], [body_w-14,body_h-14]];
screw_clear_d = 2.5;
screw_pilot_d = 1.8;
post_d = 5.4;

// ------------------------------- Guard checks ---------------------------------
assert(body_w <= 180 && body_h <= 180 && body_d <= 180,
       "Part exceeds the nominal 180 mm A1 mini build envelope; split or re-orient it.");
assert(front_depth > front_skin + 1, "front_depth must exceed front_skin.");
assert(tft_mount_plane_z > front_skin, "TFT support bosses must rise above the front skin.");
assert(tft_mount_pilot_depth < tft_mount_plane_z-front_skin,
       "TFT pilot depth must leave material below the blind hole.");
assert(tft_hole_h > 0 && tft_hole_w >= tft_hole_h,
       "TFT slot width must be at least its height; rotate the slot with tft_hole_slot_angle.");
assert(pin_cols >= 1 && pin_rows >= 1, "Header row/column count must be positive.");

// ------------------------------- 2D / 3D helpers -------------------------------
module rounded_2d(w, h, r) {
    // Offset around a smaller square gives an exact overall w x h rounded rectangle.
    offset(r = r) square([w - 2*r, h - 2*r], center = false);
}

module rounded_prism(w, h, d, r) {
    linear_extrude(height = d) rounded_2d(w, h, r);
}

module rounded_cut(x, y, w, h, d, r = 1.2) {
    translate([x, y, -0.15]) rounded_prism(w, h, d + 0.3, min(r, min(w,h)/2 - 0.05));
}

function pin_guard_w() = pin_row_spacing + 2*pin_field_margin;
function pin_guard_h() = (pin_cols-1)*pin_pitch + 2*pin_field_margin;
function pin_first_y() = esp_y + pin_end_margin;
function pin_row_x(row) = pin_first_x + row*pin_row_spacing;
function pin_guard_x() = pin_first_x - pin_field_margin;
function pin_guard_y() = pin_first_y() - pin_field_margin;

module shell_screw_posts() {
    // Long posts are part of the front half and guide the rear screws.
    for (p = screw_xy) {
        difference() {
            translate([p[0], p[1], front_skin])
                cylinder(d = post_d, h = body_d - rear_skin - front_skin);
            translate([p[0], p[1], front_skin - 0.1])
                cylinder(d = screw_pilot_d, h = body_d - rear_skin - front_skin + 0.2);
        }
    }
}

module tft_slot_2d() {
    // Capsule slot; set the angle to match the actual board's slot orientation.
    rotate([0,0,tft_hole_slot_angle])
        hull() {
            translate([-(tft_hole_w-tft_hole_h)/2, 0]) circle(d=tft_hole_h);
            translate([ (tft_hole_w-tft_hole_h)/2, 0]) circle(d=tft_hole_h);
        }
}

module tft_hole_cut(x, y, z, h) {
    translate([x, y, z]) linear_extrude(height=h) tft_slot_2d();
}

module tft_mount_bosses() {
    // Blind pilot bosses support the PCB at its four assumed corner slots.
    // Choose actual screw/pilot sizes only after measuring the board and hardware.
    for (xx = [tft_x+tft_hole_offset_x, tft_x+tft_board_w-tft_hole_offset_x])
        for (yy = [tft_y+tft_hole_offset_y, tft_y+tft_board_h-tft_hole_offset_y])
            difference() {
                translate([xx, yy, front_skin])
                    cylinder(d=tft_mount_boss_d, h=tft_mount_plane_z-front_skin);
                translate([xx, yy, tft_mount_plane_z-tft_mount_pilot_depth])
                    cylinder(d=tft_mount_pilot_d, h=tft_mount_pilot_depth+0.1);
            }
}

module front_shell() {
    union() {
        difference() {
            rounded_prism(body_w, body_h, front_depth, corner_r);
            translate([wall, wall, front_skin])
                rounded_prism(body_w-2*wall, body_h-2*wall,
                              front_depth-front_skin+0.25, corner_r-wall);

            // TFT viewing window and joystick stem opening.
            rounded_cut(tft_window_x, tft_window_y,
                        tft_window_w, tft_window_h, front_depth+0.3, tft_window_r);
            translate([joy_center_x, joy_center_y, -0.15])
                cylinder(d = joy_hole_d, h = front_depth + 0.3);

            // Side-button plunger openings, two per long side.
            for (yy = button_ys) {
                translate([-0.2, yy, button_z])
                    rotate([0,90,0]) cylinder(d = button_hole_d, h = wall+0.4);
                translate([body_w+0.2, yy, button_z])
                    rotate([0,-90,0]) cylinder(d = button_hole_d, h = wall+0.4);
            }

            // Two IR optical windows through the upper edge of the front bezel.
            for (xx = ir_xs)
                translate([xx, body_h+0.2, ir_z])
                    rotate([90,0,0]) cylinder(d = ir_hole_d, h = wall+0.4);
        }
        tft_mount_bosses();
        shell_screw_posts();
    }
}

module pin_holes_in_rear() {
    for (row = [0:pin_rows-1])
        for (col = [0:pin_cols-1]) {
            xx = pin_row_x(row);
            yy = pin_first_y() + col*pin_pitch;
            translate([xx, yy, body_d-rear_skin-0.15])
                cylinder(d = pin_hole_d, h = rear_skin+0.3);
        }
}

module battery_rails() {
    // Light battery-locating rails on the inside face; they do not clamp the pouch.
    rail_h = 1.2;
    rail_z = body_d - rear_skin - rail_h;
    translate([batt_x-1.5, batt_y-1.5, rail_z])
        cube([batt_l+3, 1.2, rail_h]);
    translate([batt_x-1.5, batt_y+batt_w+0.3, rail_z])
        cube([batt_l+3, 1.2, rail_h]);
    translate([batt_x-1.5, batt_y-0.3, rail_z])
        cube([1.2, batt_w+0.6, rail_h]);
    translate([batt_x+batt_l+0.3, batt_y-0.3, rail_z])
        cube([1.2, batt_w+0.6, rail_h]);
}

module header_guard_rings() {
    // One raised guard around the provisional pair of 1x22 header rows.
    difference() {
        translate([pin_guard_x(), pin_guard_y(), body_d])
            rounded_prism(pin_guard_w(), pin_guard_h(), pin_guard_depth, 1.2);
        translate([pin_guard_x()+pin_guard_wall, pin_guard_y()+pin_guard_wall, body_d-0.1])
            rounded_prism(pin_guard_w()-2*pin_guard_wall,
                          pin_guard_h()-2*pin_guard_wall,
                          pin_guard_depth+0.2, 0.8);
    }
}

module rear_shell() {
    union() {
        difference() {
            translate([0,0,front_depth])
                rounded_prism(body_w, body_h, body_d-front_depth, corner_r);

            // Hollow the rear tray, leaving the back skin.
            translate([wall, wall, front_depth-0.1])
                rounded_prism(body_w-2*wall, body_h-2*wall,
                              body_d-front_depth-rear_skin+0.1, corner_r-wall);

            // Screw clearance holes through the back wall.
            for (p = screw_xy)
                translate([p[0], p[1], body_d-rear_skin-0.15])
                    cylinder(d = screw_clear_d, h = rear_skin+0.3);

            // USB-C access for the TP4056: a provisional bottom-edge slot.
            translate([tp_usb_x-tp_usb_cut_w/2, -0.2, tp_usb_z-tp_usb_cut_h/2])
                cube([tp_usb_cut_w, wall+0.4, tp_usb_cut_h]);

            // Larger adjustable opening at the upper edge for whichever DevKit USB connector is present.
            translate([esp_usb_x, body_h-wall-0.2, esp_usb_z])
                cube([esp_usb_cut_w, wall+0.4, esp_usb_cut_h]);

            // SMA bulkhead opening for a side-mounted NRF24 antenna connector.
            translate([-0.2, sma_y, sma_z])
                rotate([0,90,0]) cylinder(d = sma_hole_d, h = wall+0.4);

            // Strap slots to retain the battery without pressing on it.
            for (yy = [batt_y-3.0, batt_y+batt_w+1.0])
                translate([batt_x+batt_l/2-8, yy, body_d-rear_skin-0.15])
                    cube([16, 2.0, rear_skin+0.3]);

            // Forty-four through-holes aligned with the DevKit's two 1x22 pin rows.
            pin_holes_in_rear();
        }
        // Add interior rails and exterior guard rings after hollowing the shell.
        battery_rails();
        header_guard_rings();
    }
}

// ------------------------- Small printable loose parts -------------------------
module button_cap() {
    union() {
        cylinder(d = button_shaft_d, h = button_shaft_len);
        cylinder(d = button_head_d, h = button_head_t);
    }
}

module button_caps_for_print() {
    for (i = [0:3])
        translate([12 + (i%2)*15, 12 + floor(i/2)*15, 0]) button_cap();
}

module button_plungers_preview() {
    // Left side: shafts point inward (+X); right side: shafts point inward (-X).
    for (yy = button_ys) {
        color([0.12,0.14,0.18])
            translate([-2.8, yy, button_z]) rotate([0,90,0]) button_cap();
        color([0.12,0.14,0.18])
            translate([body_w+2.8, yy, button_z]) rotate([0,-90,0]) button_cap();
    }
}

module header_cap_one() {
    outer_w = pin_guard_w() + 2*pin_cap_wall + 0.4;
    outer_h = pin_guard_h() + 2*pin_cap_wall + 0.4;
    difference() {
        rounded_prism(outer_w, outer_h, pin_cap_depth, 1.2);
        translate([pin_cap_wall, pin_cap_wall, -0.1])
            rounded_prism(outer_w-2*pin_cap_wall, outer_h-2*pin_cap_wall,
                          pin_cap_depth-pin_cap_wall+0.2, 0.8);
    }
}

module header_caps_for_print() {
    translate([5, 5, 0]) header_cap_one();
}

module header_models_preview() {
    strip_len = (pin_cols-1)*pin_pitch + 2.54;
    // Two long plastic carriers align with the ESP board's two 1x22 header rows.
    for (row = [0:pin_rows-1]) {
        color([0.94,0.72,0.12])
            translate([pin_row_x(row)-1.27, pin_first_y()-1.27,
                       esp_pcb_back_z])
                cube([2.54, strip_len, pin_body_t]);
        color([0.74,0.76,0.79])
            for (col = [0:pin_cols-1]) {
                yy = pin_first_y() + col*pin_pitch;
                translate([pin_row_x(row)-0.32, yy-0.32, esp_pcb_back_z])
                    cube([0.64, 0.64, esp_header_pin_len]);
            }
    }
}

module header_caps_preview(z_offset = 0) {
    gx = pin_guard_x() - pin_cap_wall - 0.2;
    gy = pin_guard_y() - pin_cap_wall - 0.2;
    translate([gx, gy, body_d+pin_guard_depth+3+z_offset])
        color([0.28,0.32,0.38,0.75]) header_cap_one();
}

module fit_coupon() {
    // Clearance coupon for the printed button shaft and generic pin holes.
    // Print this before the shell; choose the best-fitting clearance, then update parameters.
    difference() {
        cube([48, 26, 3]);
        for (i = [0:2]) {
            d = 5.0 + i*0.3;
            translate([8 + i*15, 13, -0.1]) cylinder(d = d, h = 3.2);
        }
        for (i = [0:2]) {
            d = 1.0 + i*0.2;
            translate([8 + i*15, 5, -0.1]) cylinder(d = d, h = 3.2);
        }
    }
}

// -------------------------- Component fit envelopes ---------------------------
module component_envelopes(z_offset = 0, include_battery = true) {
    // Landscape four-slot TFT PCB reference; dimensions and hole offsets still need measurement.
    tft_z = tft_mount_plane_z+z_offset;
    color([0.10,0.36,0.19,0.88])
        difference() {
            translate([tft_x, tft_y, tft_z])
                cube([tft_board_w, tft_board_h, tft_board_t]);
            for (xx = [tft_x+tft_hole_offset_x, tft_x+tft_board_w-tft_hole_offset_x])
                for (yy = [tft_y+tft_hole_offset_y, tft_y+tft_board_h-tft_hole_offset_y])
                    tft_hole_cut(xx, yy, tft_z-0.1, tft_board_t+0.2);
        }
    // Simplified active-area stack, facing the front window; not a detailed LCD model.
    color([0.06,0.09,0.14,0.95])
        translate([tft_window_x, tft_window_y,
                   tft_z-tft_screen_stack_t])
            cube([tft_window_w, tft_window_h, tft_screen_stack_t]);

    // Joystick PCB/housing and visible stick cap.
    color([0.10,0.30,0.18,0.88])
        translate([joy_center_x-joy_board_w/2, joy_center_y-joy_board_h/2,
                   joy_envelope_z+z_offset])
            cube([joy_board_w, joy_board_h, joy_envelope_h]);
    color([0.16,0.17,0.19])
        translate([joy_center_x, joy_center_y, -8+z_offset])
            cylinder(d = 13, h = 7);
    color([0.22,0.23,0.25])
        translate([joy_center_x, joy_center_y, -1+z_offset])
            cylinder(d = 5, h = 13);

    // ESP32-S3 DevKitC-like reference board; components face toward the front shell.
    color([0.06,0.28,0.13,0.9])
        translate([esp_x, esp_y, esp_pcb_back_z-esp_board_t+z_offset])
            cube([esp_board_w, esp_board_l, esp_board_t]);
    color([0.05,0.22,0.11,0.72])
        translate([esp_x, esp_y,
                   esp_pcb_back_z-esp_component_stack_h+z_offset])
            cube([esp_board_w, esp_board_l, esp_component_stack_h-esp_board_t]);
    // Two USB-C connector envelopes at the same short edge shown in the reference photo.
    color([0.67,0.69,0.72,0.95])
        for (xx = [esp_x+2.3, esp_x+15.7])
            translate([xx, esp_y+esp_board_l-0.5, esp_usb_z+1.7+z_offset])
                cube([7.4, 3.5, 3.4]);

    // NRF24 PA/LNA envelope mounted on edge; exact mounting orientation must be checked.
    color([0.05,0.22,0.12,0.86])
        translate([nrf_x, nrf_y, nrf_z+z_offset])
            cube([nrf_board_h, nrf_board_l, nrf_board_w]);
    color([0.65,0.67,0.70,0.9])
        translate([-1.8, sma_y, sma_z+z_offset]) rotate([0,90,0])
            cylinder(d = 6.5, h = 4.0);
    // Typical external whip shown schematically; do not use this antenna model for fit tolerance.
    color([0.40,0.42,0.45,0.85])
        translate([0.2, sma_y, sma_z+z_offset]) rotate([0,-90,0])
            cylinder(d = 9.5, h = 87);

    // Battery, TP4056, and unknown regulator are shown as distinct envelopes.
    batt_z = body_d-rear_skin-batt_t-batt_clear_z;
    if (include_battery)
        color([0.38,0.38,0.40,0.92])
            translate([batt_x, batt_y, batt_z+z_offset])
                cube([batt_l, batt_w, batt_t]);
    color([0.10,0.27,0.14,0.9])
        translate([tp_x, tp_y, tp_z+z_offset]) cube([tp_w, tp_h, tp_t]);
    color([0.75,0.43,0.10,0.88])
        translate([power_x, power_y, power_z+z_offset])
            cube([power_w, power_h, power_t]);

    // IR package placeholders near the two upper-edge windows.
    color([0.16,0.16,0.17,0.9])
        translate([ir_xs[0]-3, body_h-12, 6+z_offset]) cube([6, 8, 6]);
    color([0.45,0.12,0.10,0.9])
        translate([ir_xs[1]-3, body_h-12, 6+z_offset]) cube([6, 8, 6]);
}

module closed_shell_preview() {
    color([0.74,0.77,0.80,1.0]) front_shell();
    color([0.53,0.57,0.62,1.0]) rear_shell();
    if (show_component_envelopes) component_envelopes();
    if (show_button_plungers) button_plungers_preview();
    if (show_header_models) header_models_preview();
}

module exploded_preview() {
    explode = 18;
    color([0.74,0.77,0.80,1.0]) front_shell();
    if (show_component_envelopes) component_envelopes(0, false);
    if (show_button_plungers) button_plungers_preview();
    // Rear tray and battery are lifted to reveal the provisional internal layout.
    color([0.53,0.57,0.62,0.88]) translate([0,0,explode]) rear_shell();
    if (show_component_envelopes) {
        batt_z = body_d-rear_skin-batt_t-batt_clear_z;
        color([0.38,0.38,0.40,0.92])
            translate([batt_x, batt_y, batt_z+explode]) cube([batt_l,batt_w,batt_t]);
    }
    if (show_header_models) {
        // The pin rows stay attached to the ESP board; only the rear shell and cap are lifted.
        header_models_preview();
        header_caps_preview(explode);
    }
}

module top_layout() {
    // A top-down layout image, intentionally without shell walls.
    color([0.88,0.89,0.91,0.35]) rounded_prism(body_w, body_h, 1.0, corner_r);
    component_envelopes();
    for (p = screw_xy)
        color([0.1,0.1,0.1]) translate([p[0],p[1],1.1]) cylinder(d=post_d,h=2);
}

// --------------------------------- Render mode ---------------------------------
if (render_mode == "front_shell") {
    front_shell();
} else if (render_mode == "rear_shell") {
    translate([0,0,-front_depth]) rear_shell();
} else if (render_mode == "button_caps") {
    button_caps_for_print();
} else if (render_mode == "header_caps") {
    header_caps_for_print();
} else if (render_mode == "fit_coupon") {
    fit_coupon();
} else if (render_mode == "layout") {
    top_layout();
} else if (render_mode == "closed") {
    closed_shell_preview();
} else {
    exploded_preview();
}
