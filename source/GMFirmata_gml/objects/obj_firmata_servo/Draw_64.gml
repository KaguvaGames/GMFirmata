var _sim = global.fd.sim, _shown = is_undefined(_sim) ? angle : firmata_sim_get_output(_sim, 9);

fd_panel(60, 90, 1160, 350);
// The servo: body, dial and horn
var _x = 330, _y = 330;
for (var _a = 0; _a <= 180; _a += 15)
{
    var _long = _a mod 45 == 0;
    draw_set_colour(_long ? FD_COL_TEXT : FD_COL_DIM);
    draw_line_width(_x + lengthdir_x(170, _a), _y + lengthdir_y(170, _a), _x + lengthdir_x(_long ? 190 : 180, _a), _y + lengthdir_y(_long ? 190 : 180, _a), 2);
}
draw_set_colour(make_colour_rgb(40, 90, 200));
draw_roundrect_ext(_x - 60, _y - 30, _x + 60, _y + 90, 10, 10, false);
draw_set_colour(c_white);
draw_line_width(_x, _y, _x + lengthdir_x(150, _shown), _y + lengthdir_y(150, _shown), 16);
draw_circle(_x, _y, 22, false);
draw_set_colour(FD_COL_DIM);
draw_circle(_x, _y, 7, false);

angle = fd_slider("angle", 680, 170, 460, angle / 180, "Angle " + string(round(angle))) * 180;
if (fd_button(680, 270, 160, 44, "Sweep", sweep)) sweep = !sweep;
if (fd_button(860, 270, 120, 44, "Centre")) { sweep = false; angle = 90; }

fd_notes(60, 470, "The servo's signal wire (orange or white) to pin 9,\nbrown or black to GND, red to 5V.\n\nA big servo needs its own 5V supply, with GND shared.",
    "firmata_servo_write(board, 9, angle);   // 0 to 180");
