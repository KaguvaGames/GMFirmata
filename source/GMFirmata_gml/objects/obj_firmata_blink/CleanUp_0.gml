if (firmata_is_ready(global.fd.board))
{
    firmata_digital_write(global.fd.board, 13, false);
    firmata_analog_write(global.fd.board, 9, 0);
}
