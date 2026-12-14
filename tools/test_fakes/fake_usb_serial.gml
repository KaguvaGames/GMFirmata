// Test only: UsbSerialForAndroid's functions on top of GMAsio, so that the Android adapter runs on a PC.
enum UsbSerialEventType { Connected = 0, Data = 1, Accepted = 2, Closed = 3, Error = 4, PortAdded = 5, PortRemoved = 6 }
global.fake_usb_allowed = false;
global.fake_usb_answer = true;
function UsbSerialSettings() constructor { baud_rate = undefined; data_bits = undefined; parity = undefined; stop_bits = undefined; flow_control = undefined; dtr = undefined; rts = undefined; }
function usb_serial_has_permission(_port) { return global.fake_usb_allowed; }
function usb_serial_request_permission(_port, _callback)
{
    __firmata_defer(_callback, { granted: global.fake_usb_answer, error: global.fake_usb_answer ? 0 : -4, message: "", name: _port });
    return 0;
}
function usb_serial_open(_port, _settings, _callback)
{
    var _s = new AsioSerialSettings();
    _s.baud_rate = _settings.baud_rate;
    return asio_serial_open(_port, _s, _callback);
}
function usb_serial_write(_h, _b, _o, _n) { return asio_write(_h, _b, _o, _n); }
function usb_serial_read(_h, _b, _o, _n) { return asio_read(_h, _b, _o, _n); }
function usb_serial_close(_h) { return asio_close(_h); }
