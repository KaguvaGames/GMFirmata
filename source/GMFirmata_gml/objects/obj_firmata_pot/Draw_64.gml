fd_panel(60, 90, 1160, 350);
draw_set_colour(FD_COL_DIM);
for (var _i = 0; _i < array_length(stars); _i++) draw_circle(stars[_i][0], 100 + stars[_i][1], stars[_i][2] * 0.7, false);
var _v = firmata_analog_read(global.fd.board, pin);
draw_sprite_ext(spr_firmata_ship, 0, ship_x, 340, 1, 1, clamp((ship_x - last_x) * -2, -20, 20), c_white, 1);
last_x = ship_x;

draw_set_colour(FD_COL_BTN);
draw_rectangle(80, 112, 400, 124, false);
draw_set_colour(FD_COL_ACCENT);
draw_rectangle(80, 112, 80 + 320 * firmata_analog_read_unit(global.fd.board, pin), 124, false);
fd_text(80, 134, "A0 = " + string(_v));
if (!is_undefined(global.fd.sim)) knob = fd_slider("knob", 840, 106, 340, knob, "The simulated board's knob");

fd_notes(60, 470, "A potentiometer (10k): its ends to 5V and GND,\nits middle leg to A0.\n\nOn 3.3 V boards: 3.3V instead of 5V.",
    "pin = firmata_analog_pin(board, 0);   // once, when Ready\nfirmata_analog_watch(board, pin);\n\nx = firmata_analog_read_unit(board, pin) * room_width;");
