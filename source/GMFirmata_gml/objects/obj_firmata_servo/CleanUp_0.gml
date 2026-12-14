// Any other mode lets the servo go
if (firmata_is_ready(global.fd.board)) firmata_pin_set_mode(global.fd.board, 9, FirmataPinMode.Output);
