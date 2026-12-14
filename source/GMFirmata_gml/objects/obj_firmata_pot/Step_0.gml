var _board = global.fd.board;
for (var _i = 0; _i < array_length(stars); _i++) stars[_i][1] = (stars[_i][1] + stars[_i][2] * delta_time / 8000) mod 330;
if (!firmata_is_ready(_board)) exit;
if (fd_needs_setup(session))
{
    session = global.fd.session;
    pin = firmata_analog_pin(_board, 0); // A0, whatever its number is on this board
    firmata_analog_watch(_board, pin);
}
// The autotest turns the simulated knob by itself
if (obj_firmata_app.autotest) knob = 0.5 + 0.4 * sin(current_time / 400);
if (!is_undefined(global.fd.sim)) firmata_sim_set_analog(global.fd.sim, 0, knob * 1023);

var _target = lerp(130, 1150, firmata_analog_read_unit(_board, pin));
ship_x = lerp(ship_x, _target, 1 - power(0.0001, delta_time / 1000000)); // smooths the input's flicker, the same at any frame rate
