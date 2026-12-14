// The rooms' tabs
var _tabs = [["Connect", rm_firmata_connect], ["Blink", rm_firmata_blink], ["Potentiometer", rm_firmata_pot], ["Servo", rm_firmata_servo]];
for (var _i = 0; _i < array_length(_tabs); _i++)
    if (fd_button(60 + _i * 170, 24, 160, 40, _tabs[_i][0], room == _tabs[_i][1]) && room != _tabs[_i][1]) room_goto(_tabs[_i][1]);

draw_set_colour(c_black);
draw_rectangle(0, 686, 1280, 720, false);
fd_text(60, 694, global.fd.status, global.fd.status_col);
fd_text(1220, 694, autotest ? "AUTOTEST  pass " + string(global.at.pass) + "  fail " + string(global.at.fail) : firmata_get_version(), FD_COL_DIM, fa_right);

if (room != rm_firmata_connect && !firmata_is_ready(global.fd.board)) fd_text(1220, 34, "No board: choose one in Connect", FD_COL_ERR, fa_right);
