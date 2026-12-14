var _board = global.fd.board;
if (!firmata_is_ready(_board)) exit;
if (fd_needs_setup(session)) { session = global.fd.session; next_at = 0; }

if (current_time >= next_at)
{
    on = !on;
    firmata_digital_write(_board, 13, on);
    next_at = current_time + lerp(1000, 50, rate);
}
// Every frame is fine: the same value again sends nothing
firmata_analog_write(_board, 9, brightness * 255);
