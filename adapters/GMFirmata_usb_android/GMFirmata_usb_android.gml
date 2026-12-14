// GMFirmata over UsbSerialForAndroid: an Arduino on a phone's or tablet's USB port (with an OTG cable).
// Needs the UsbSerialForAndroid extension. Add this script to your project next to GMFirmata.

/// @desc Opens the board on an Android USB serial port. Asks for Android's "allow access" first when it is needed.
/// @param {string} _port a name from usb_serial_list
/// @param {function} [_callback] function(FirmataEvent)
/// @param {real} [_baud] the sketch's Firmata.begin(...) speed; StandardFirmata's is 57600
/// @param {struct.FirmataOptions} [_options] the handshake's time limit also counts while the player reads the dialog
/// @returns {struct.FirmataBoard}
function firmata_usb_open(_port, _callback = undefined, _baud = 57600, _options = undefined)
{
    return firmata_open(firmata_transport_usb(_port, _baud), _callback, _options);
}

/// @desc The transport behind firmata_usb_open
function firmata_transport_usb(_port, _baud = 57600)
{
    return new __FirmataUsbTransport(_port, _baud);
}

/// @ignore
function __FirmataUsbTransport(_port, _baud) constructor
{
    name = _port;
    baud = _baud;
    __handle = 0;
    __link = undefined;
    __rx = undefined;       // a buffer while it is started

    static start = function(_link)
    {
        __link = _link;
        __rx = buffer_create(1024, buffer_fixed, 1);
        if (usb_serial_has_permission(name) == true) { __open(); return; }
        // Already allowed or no such port: it answers at once, through the same callback
        var _e = usb_serial_request_permission(name, method(self, function(_result)
        {
            if (is_undefined(__rx)) return; // closed meanwhile
            if (_result.granted) __open();
            else __link.failed(_result.message != "" ? _result.message : "the player did not allow access to the USB device");
        }));
        if (is_undefined(_e)) _link.failed("UsbSerialForAndroid works only on Android");
    }

    static __open = function()
    {
        var _set = new UsbSerialSettings();
        _set.baud_rate = baud;
        _set.dtr = true; // boards with their own USB (Leonardo, SAMD, RP2040) only talk while it is up
        _set.rts = true;
        __handle = usb_serial_open(name, _set, method(self, __on_event));
        if (is_undefined(__handle)) { __handle = 0; __link.failed("UsbSerialForAndroid works only on Android"); }
    }

    static write = function(_buffer, _size)
    {
        return __handle > 0 ? usb_serial_write(__handle, _buffer, 0, _size) : -1;
    }

    static stop = function()
    {
        if (__handle > 0) usb_serial_close(__handle);
        __handle = 0;
        if (!is_undefined(__rx)) buffer_delete(__rx);
        __rx = undefined;
    }

    static __on_event = function(_ev)
    {
        if (is_undefined(__rx)) return; // stopped
        switch (_ev.type)
        {
            case UsbSerialEventType.Connected: __link.opened(); break;
            case UsbSerialEventType.Data:
                while (!is_undefined(__rx)) // the link may stop us in the middle
                {
                    var _n = usb_serial_read(__handle, __rx, 0, 1024);
                    if (_n <= 0) break;
                    __link.received(__rx, _n);
                }
                break;
            case UsbSerialEventType.Closed: __link.closed(_ev.message); break;
            case UsbSerialEventType.Error: __link.failed(_ev.message); break;
        }
    }
}
