// GMFirmata over GMAsio: USB serial on Windows / macOS / Linux, Web Serial in browsers (Chrome, Edge, Opera), and TCP
// for boards on the network (StandardFirmataWiFi, StandardFirmataEthernet).
// Needs the GMAsio extension. A game that uses another transport can leave this script out.

// StandardFirmata's speed. ConfigurableFirmata sketches often use 115200
#macro FIRMATA_DEFAULT_BAUD 57600

/// @desc Opens the board on a serial port. Most Arduinos restart when their port opens, so Ready takes about 2 seconds.
/// @param {string} _port a name from asio_serial_list: "COM3", "/dev/cu.usbmodem14101", "web:1"
/// @param {function} [_callback] function(FirmataEvent)
/// @param {real} [_baud] the sketch's Firmata.begin(...) speed
/// @param {struct.FirmataOptions} [_options]
/// @returns {struct.FirmataBoard}
function firmata_serial_open(_port, _callback = undefined, _baud = FIRMATA_DEFAULT_BAUD, _options = undefined)
{
    return firmata_open(firmata_transport_serial(_port, _baud), _callback, _options);
}

/// @desc Opens a board on the network
/// @param {string} _host a name or an address
/// @param {real} _tcp_port the sketch's port (3030 in StandardFirmataWiFi)
/// @param {function} [_callback] function(FirmataEvent)
/// @param {struct.FirmataOptions} [_options]
/// @returns {struct.FirmataBoard}
function firmata_tcp_open(_host, _tcp_port, _callback = undefined, _options = undefined)
{
    return firmata_open(firmata_transport_tcp(_host, _tcp_port), _callback, _options);
}

/// @desc The serial ports that look like an Arduino or a compatible board (by USB vendor), the official ones first. In a
///       browser: the ports the player allowed; ask for one with asio_serial_request from a click.
/// @returns {array<string>} port names
function firmata_serial_find()
{
    // Arduino, Arduino (old), Adafruit, Seeed, PJRC Teensy, Raspberry Pi, Espressif, then the USB chips of clones: CH34x, FTDI, CP210x
    static _vendors = [0x2341, 0x2A03, 0x239A, 0x2886, 0x16C0, 0x2E8A, 0x303A, 0x1A86, 0x0403, 0x10C4];
    var _list = asio_serial_list(), _found = [];
    if (!is_array(_list)) return _found;
    for (var _v = 0; _v < array_length(_vendors); _v++)
        for (var _i = 0; _i < array_length(_list); _i++)
            if (_list[_i].vid == _vendors[_v]) array_push(_found, _list[_i].name);
    return _found;
}

/// @desc The transport behind firmata_serial_open
function firmata_transport_serial(_port, _baud = FIRMATA_DEFAULT_BAUD)
{
    var _t = new __FirmataAsioTransport(_port);
    _t.baud = _baud;
    _t.connect = method(_t, function(_callback)
    {
        var _set = new AsioSerialSettings();
        _set.baud_rate = baud;
        _set.dtr = true; // boards with their own USB (Leonardo, Micro, SAMD, RP2040) only talk while it is up
        _set.rts = true;
        return asio_serial_open(name, _set, _callback);
    });
    return _t;
}

/// @desc The transport behind firmata_tcp_open
function firmata_transport_tcp(_host, _tcp_port)
{
    var _t = new __FirmataAsioTransport(_host + ":" + string(_tcp_port));
    _t.host = _host;
    _t.tcp_port = _tcp_port;
    _t.connect = method(_t, function(_callback) { return asio_tcp_connect(host, tcp_port, _callback); });
    return _t;
}

/// @ignore Any GMAsio byte stream. connect(callback) is set by the functions above.
function __FirmataAsioTransport(_name) constructor
{
    name = _name;
    connect = undefined;
    __handle = 0;
    __link = undefined;
    __rx = undefined;       // a buffer while it is started

    static start = function(_link)
    {
        __link = _link;
        __rx = buffer_create(1024, buffer_fixed, 1);
        __handle = connect(method(self, __on_event));
        // No GMAsio on this platform. (A negative error also sends an Error event, handled below.)
        if (is_undefined(__handle)) { __handle = 0; _link.failed("GMAsio is not available on this platform"); }
    }

    static write = function(_buffer, _size)
    {
        return __handle > 0 ? asio_write(__handle, _buffer, 0, _size) : -1;
    }

    static stop = function()
    {
        if (__handle > 0) asio_close(__handle);
        __handle = 0;
        if (!is_undefined(__rx)) buffer_delete(__rx);
        __rx = undefined;
    }

    static __on_event = function(_ev)
    {
        if (is_undefined(__rx)) return; // stopped
        switch (_ev.type)
        {
            case AsioEventType.Connected: __link.opened(); break;
            case AsioEventType.Data:
                // One event per burst: read until it is empty. The link may stop us in the middle.
                while (!is_undefined(__rx))
                {
                    var _n = asio_read(__handle, __rx, 0, 1024);
                    if (_n <= 0) break;
                    __link.received(__rx, _n);
                }
                break;
            case AsioEventType.Closed: __link.closed(_ev.message); break;
            case AsioEventType.Error: __link.failed(_ev.message); break;
        }
    }
}
