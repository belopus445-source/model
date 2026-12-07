/*
  Portable lab controller — PARAMETRIC CONCEPT, not a fit-verified production model.
  Units: millimetres.

  Default concept: landscape handheld enclosure; TFT on the left, joystick on the right,
  four side tact-button plungers, two guarded 2x8 expansion-header fields on the rear.

  IMPORTANT: Dimensions for ESP, TFT, NRF24, joystick, IR modules and TP4056 are provisional
  reference envelopes. Confirm the actual boards with calipers before printing the final case.
  No GPIO assignment or power wiring is encoded in this model.

  Open in OpenSCAD and set render_mode to one of:
    "exploded"      assembly overview, default
    "closed"        assembled enclosure with component envelopes
    "front_shell"   export the front half
    "rear_shell"    export the rear tray, automatically placed on Z=0
    "button_caps"   print four side-button plungers
    "header_caps"   print two removable expansion-header covers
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

// 1.8-inch TFT reference envelope: one common breakout is about 56 x 34 mm.
tft_board_w = 56;
tft_board_h = 34;
tft_board_t = 2.0;
tft_x = 8;
tft_y = 31;
tft_window_w = 35;
tft_window_h = 28;
tft_window_r = 1.5;
tft_window_x = tft_x + (tft_board_w - tft_window_w) / 2;
tft_window_y = tft_y + (tft_board_h - tft_window_h) / 2;

// KY-023-style joystick reference envelope. Exact stem and hole sizes vary by module.
joy_board_w = 34;
joy_board_h = 39;
joy_center_x = 119;
joy_center_y = 48;
joy_hole_d = 12;
joy_envelope_z = 5;
joy_envelope_h = 17;

// Provisional ESP dev-board envelope: rotated into a narrow vertical bay.
// This is deliberately large enough for several commonly sold DevKitC variants,
// but does NOT identify the user's exact board.
esp_board_w = 28;
esp_board_l = 63;
esp_board_t = 7;
esp_x = 67;
esp_y = 30;
esp_z = 14;
esp_usb_cut_w = 18;
esp_usb_cut_h = 7;
esp_usb_x = 72;
esp_usb_z = 14;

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
power_y = 45;
power_z = 25.4;

// IR windows only: actual receiver/LED package and PCB are not yet identified.
ir_hole_d = 4.5;
ir_xs = [53, 63];
ir_z = 4.2;

// Two physical 2x8 header fields on the rear. Electrical pinout is intentionally TBD.
pin_rows = 2;
pin_cols = 8;
pin_pitch = 2.54;
pin_hole_d = 1.2;
pin_x0 = 105;
pin_y0 = 24;
pin_group_gap = 26;
pin_body_margin = 1.0;
pin_body_t = 1.6;
pin_exposed_len = 5.0;
pin_guard_depth = 4.0;
pin_guard_wall = 1.5;
pin_cap_wall = 1.4;
pin_cap_depth = 9.0;

// Screw posts: provisional M2 self-tapping screw pilots, to be checked against chosen fasteners.
screw_xy = [[14,14], [body_w-14,14], [14,body_h-14], [body_w-14,body_h-14]];
screw_clear_d = 2.5;
screw_pilot_d = 1.8;
post_d = 5.4;

// ------------------------------- Guard checks ---------------------------------
assert(body_w <= 180 && body_h <= 180 && body_d <= 180,
       "Part exceeds the nominal 180 mm A1 mini build envelope; split or re-orient it.");
assert(front_depth > front_skin + 1, "front_depth must exceed front_skin.");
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

function pin_group_w() = (pin_cols - 1) * pin_pitch + 2 * pin_body_margin;
function pin_group_h() = (pin_rows - 1) * pin_pitch + 2 * pin_body_margin;
function pin_guard_w() = pin_group_w() + 2 * pin_guard_wall;
function pin_guard_h() = pin_group_h() + 2 * pin_guard_wall;
function pin_origin_x(g) = pin_x0 + g * pin_group_gap;

module pin_coordinates(g) {
    for (row = [0 : pin_rows-1])
        for (col = [0 : pin_cols-1])
            translate([pin_origin_x(g) + pin_guard_wall + pin_body_margin + col*pin_pitch,
                       pin_y0 + pin_guard_wall + pin_body_margin + row*pin_pitch,
                       0]) children();
}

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
        shell_screw_posts();
    }
}

module pin_holes_in_rear() {
    for (g = [0:1])
        for (row = [0:pin_rows-1])
            for (col = [0:pin_cols-1]) {
                xx = pin_origin_x(g) + pin_guard_wall + pin_body_margin + col*pin_pitch;
                yy = pin_y0 + pin_guard_wall + pin_body_margin + row*pin_pitch;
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
    // Raised guard lips around the external header groups.
    for (g = [0:1]) {
        gx = pin_origin_x(g);
        gy = pin_y0;
        difference() {
            translate([gx, gy, body_d])
                rounded_prism(pin_guard_w(), pin_guard_h(), pin_guard_depth, 1.0);
            translate([gx+pin_guard_wall, gy+pin_guard_wall, body_d-0.1])
                rounded_prism(pin_group_w(), pin_group_h(), pin_guard_depth+0.2, 0.7);
        }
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

            // Pin-through holes in two 2x8 header fields.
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
    for (g = [0:1])
        translate([5 + g*(pin_guard_w()+5), 5, 0]) header_cap_one();
}

module header_models_preview(z_offset = 0) {
    for (g = [0:1]) {
        gx = pin_origin_x(g);
        gy = pin_y0;
        // Generic plastic carrier, placed outside the rear wall.
        color([0.12,0.12,0.13])
            translate([gx+pin_guard_wall, gy+pin_guard_wall,
                       body_d+z_offset])
                cube([pin_group_w(), pin_group_h(), pin_body_t]);
        // Square pins: the physical count is a placeholder; their signal assignment is TBD.
        color([0.72,0.73,0.75])
            for (row = [0:pin_rows-1])
                for (col = [0:pin_cols-1]) {
                    xx = pin_origin_x(g) + pin_guard_wall + pin_body_margin + col*pin_pitch;
                    yy = pin_y0 + pin_guard_wall + pin_body_margin + row*pin_pitch;
                    translate([xx-0.32, yy-0.32, body_d-2+z_offset])
                        cube([0.64, 0.64, pin_exposed_len+pin_body_t+2]);
                }
    }
}

module header_caps_preview(z_offset = 0) {
    for (g = [0:1]) {
        gx = pin_origin_x(g) - pin_cap_wall - 0.2;
        gy = pin_y0 - pin_cap_wall - 0.2;
        translate([gx, gy, body_d+pin_guard_depth+3+z_offset])
            color([0.28,0.32,0.38,0.75]) header_cap_one();
    }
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
    // Display PCB and active screen; dimensions are a reference, not a verified model.
    color([0.10,0.36,0.19,0.88])
        translate([tft_x, tft_y, front_skin+0.4+z_offset])
            cube([tft_board_w, tft_board_h, tft_board_t]);
    color([0.06,0.09,0.14,0.95])
        translate([tft_window_x, tft_window_y, front_skin+0.1+z_offset])
            cube([tft_window_w, tft_window_h, 0.7]);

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

    // Dev board envelope in the narrow centre-top bay (rotated footprint).
    color([0.06,0.28,0.13,0.86])
        translate([esp_x, esp_y, esp_z+z_offset])
            cube([esp_board_w, esp_board_l, esp_board_t]);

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
        header_models_preview(explode);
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
