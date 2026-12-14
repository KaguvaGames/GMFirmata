// With the simulated board the LEDs show what the board really outputs
var _sim = global.fd.sim, _ready = firmata_is_ready(global.fd.board);
var _led = is_undefined(_sim) ? (_ready && on) : firmata_sim_get_output(_sim, 13);
var _pwm = is_undefined(_sim) ? (_ready ? brightness : 0) : firmata_sim_get_output(_sim, 9) / 255;

fd_panel(60, 90, 1160, 350);
for (var _i = 0; _i < 2; _i++)
{
    var _x = 220 + _i * 260, _level = _i == 0 ? _led : _pwm, _col = _i == 0 ? make_colour_rgb(255, 190, 40) : make_colour_rgb(255, 60, 60);
    draw_set_alpha(_level * 0.25);
    draw_circle_colour(_x, 240, 130, _col, FD_COL_PANEL, false);
    draw_set_alpha(1);
    draw_set_colour(merge_colour(make_colour_rgb(60, 56, 56), _col, _level));
    draw_circle(_x, 240, 52, false);
    draw_set_colour(FD_COL_DIM);
    draw_circle(_x, 240, 53, true);
    fd_text(_x, 388, _i == 0 ? "pin 13" : "pin 9 (PWM)", FD_COL_DIM, fa_center);
}
rate = fd_slider("rate", 680, 150, 460, rate, "Blink every " + string(round(lerp(1000, 50, rate))) + " ms");
brightness = fd_slider("bright", 680, 270, 460, brightness, "Brightness " + string(round(brightness * 255)) + " of 255");

fd_notes(60, 470, "Pin 13: nothing to wire, the board has its own LED.\n\nPin 9 -> resistor (220 ohm) -> LED -> GND.",
    "firmata_digital_write(board, 13, on);\n\nfirmata_analog_write(board, 9, brightness * 255);");
