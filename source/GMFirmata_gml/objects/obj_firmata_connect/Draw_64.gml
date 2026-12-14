var _f = global.fd, _board = _f.board;

fd_panel(60, 90, 560, 570, "1. Upload StandardFirmata   2. Choose the port");
for (var _i = 0; _i < min(6, array_length(ports)); _i++)
    if (fd_button(76, 130 + _i * 52, 528, 44, string_copy(ports[_i].label, 1, 56), ports[_i].likely, fa_left)) fd_connect_port(ports[_i].name);
if (array_length(ports) == 0) fd_text(76, 140, web ? "Click \"Pick a port\" (Chrome, Edge or Opera on a computer)" : "No serial ports: plug the board in", FD_COL_DIM);

fd_text(76, 468, "Speed of the sketch (StandardFirmata: 57600)", FD_COL_DIM);
if (fd_button(76, 496, 130, 44, "57600", _f.baud == 57600)) _f.baud = 57600;
if (fd_button(216, 496, 130, 44, "115200", _f.baud == 115200)) _f.baud = 115200;
if (web && fd_button(404, 496, 200, 44, "Pick a port"))
{
    // Browsers show their port list only right after a click
    asio_serial_request(0, 0, function(_ev)
    {
        if (instance_exists(obj_firmata_connect)) obj_firmata_connect.ports = fd_list_ports();
        if (_ev.type == AsioEventType.PortAdded) fd_connect_port(_ev.name);
        else fd_status(_ev.message, FD_COL_ERR);
    });
}
if (fd_button(76, 600, 300, 44, "No Arduino: simulated board", !is_undefined(_f.sim))) fd_connect_sim();
if (!is_undefined(_board) && fd_button(404, 600, 200, 44, "Disconnect")) fd_disconnect();

fd_panel(660, 90, 560, 570, "The board");
if (!firmata_is_ready(_board))
{
    fd_text(676, 130, _f.status, _f.status_col);
    exit;
}
var _info = firmata_get_info(_board);
fd_text(676, 126, _info.firmware + " " + _info.firmware_version + "    Firmata " + _info.protocol + "    " + string(_info.pin_count) + " pins");
fd_text(676, 150, "received " + string(_info.bytes_received) + "   sent " + string(_info.bytes_sent) + " bytes", FD_COL_DIM);
// What every pin can do
var _modes = [FirmataPinMode.Output, FirmataPinMode.InputPullup, FirmataPinMode.Analog, FirmataPinMode.Pwm, FirmataPinMode.Servo, FirmataPinMode.I2c, FirmataPinMode.OneWire, FirmataPinMode.Stepper, FirmataPinMode.Encoder];
var _heads = ["out", "in", "analog", "PWM", "servo", "I2C", "1-wire", "step", "enc"];
for (var _m = 0; _m < array_length(_modes); _m++) fd_text(748 + _m * 52, 184, _heads[_m], FD_COL_DIM, fa_center, 0.85);
for (var _p = 0; _p < min(20, _info.pin_count); _p++)
{
    var _y = 208 + _p * 22, _a = _board.pins[_p].channel;
    fd_text(676, _y, string(_p) + (_a >= 0 ? " A" + string(_a) : ""), FD_COL_TEXT, fa_left, 0.9);
    for (var _m = 0; _m < array_length(_modes); _m++)
    {
        draw_set_colour(_board.pins[_p].mode == _modes[_m] ? c_white : (firmata_pin_supports(_board, _p, _modes[_m]) ? FD_COL_ACCENT : FD_COL_BTN));
        draw_circle(748 + _m * 52, _y + 9, 5, false);
    }
}
