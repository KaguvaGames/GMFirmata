// The simulated board behind a real serial port, so that the whole path (GMAsio, the system's driver) runs without an
// Arduino, or another program can talk to it. Needs GMAsio and GMFirmata_sim. For tests: games do not need this script.

/// @desc Puts a simulated board on a serial port: one end of a null-modem pair (com0com, two adapters wired together)
/// @param {struct.FirmataSim} _sim
/// @param {string} _port
/// @param {real} [_baud]
/// @returns {real} the port's GMAsio handle (> 0) or a negative AsioError
function firmata_sim_serve_port(_sim, _port, _baud = FIRMATA_DEFAULT_BAUD)
{
    var _set = new AsioSerialSettings();
    _set.baud_rate = _baud;
    return __firmata_sim_serve(_sim, asio_serial_open(_port, _set, __firmata_sim_serve_events(_sim)));
}

/// @desc Puts a simulated board on a new virtual serial port (macOS, Linux, browsers). Open the board on the port
///       asio_get_info(handle).name
/// @returns {real} the port's GMAsio handle (> 0) or a negative AsioError
function firmata_sim_serve_virtual(_sim)
{
    return __firmata_sim_serve(_sim, asio_serial_create_virtual(__firmata_sim_serve_events(_sim)));
}

/// @desc Takes the board off its port (a virtual port disappears, like a board that is unplugged)
function firmata_sim_serve_stop(_sim, _handle)
{
    _sim.__disconnect();
    if (_handle > 0) asio_close(_handle);
}

/// @ignore
function __firmata_sim_serve_events(_sim)
{
    return method({ sim: _sim }, function(_ev)
    {
        if (_ev.type != AsioEventType.Data) return;
        var _rx = buffer_create(1024, buffer_fixed, 1), _bytes = [];
        for (var _n = asio_read(_ev.handle, _rx, 0, 1024); _n > 0; _n = asio_read(_ev.handle, _rx, 0, 1024))
        {
            buffer_seek(_rx, buffer_seek_start, 0);
            repeat (_n) array_push(_bytes, buffer_read(_rx, buffer_u8));
        }
        buffer_delete(_rx);
        sim.__receive(_bytes);
    });
}

/// @ignore
function __firmata_sim_serve(_sim, _handle)
{
    if (!is_numeric(_handle)) return -1;
    if (_handle <= 0) return _handle;
    _sim.__connect(method({ handle: _handle }, function(_bytes)
    {
        var _n = array_length(_bytes), _tx = buffer_create(_n, buffer_fixed, 1);
        for (var _i = 0; _i < _n; _i++) buffer_write(_tx, buffer_u8, _bytes[_i]);
        asio_write(handle, _tx, 0, _n);
        buffer_delete(_tx);
    }));
    return _handle;
}
