var _board = global.fd.board;
if (sweep) angle = 90 + 80 * sin(current_time / 600);
if (firmata_is_ready(_board)) firmata_servo_write(_board, 9, angle); // sets the pin up by itself; sends only changes
