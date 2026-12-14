// GMFirmata: control an Arduino (or any board running StandardFirmata / ConfigurableFirmata) from GML.
//
// Pure GML: no native library. The bytes travel through a *transport* (see "Board" below): GMFirmata_serial has the
// ones on top of GMAsio (USB serial on desktop, Web Serial in browsers, TCP), GMFirmata_sim an Arduino Uno that runs
// inside the game, and the repository's adapters folder Android USB serial.
//
//   board = firmata_serial_open("COM3", function(_ev)
//   {
//       if (_ev.type == FirmataEventType.Ready)
//       {
//           firmata_digital_write(_ev.board, 13, true);                          // LED on
//           firmata_analog_watch(_ev.board, firmata_analog_pin(_ev.board, 0));   // start reading A0
//       }
//       if (_ev.type == FirmataEventType.Error) show_debug_message(_ev.message);
//   });
//   x = firmata_analog_read_unit(board, firmata_analog_pin(board, 0)) * room_width;   // any Step event
//
// Rules every function follows:
// - Pins are the board's pin numbers. On an Uno A0 is pin 14: firmata_analog_pin(board, 0) finds it on any board.
// - Calls return FirmataError.Ok (0) or a negative FirmataError; firmata_last_error() says why, in words.
// - A call that takes a callback for one answer calls it exactly once, with success = false when it cannot be done,
//   and never from inside the call itself.
// - Numbers handed to the game are plain reals. In HTML5 the bit operators give 64-bit integers, and one of those times a
//   fraction (n * 0.5) is truncated: use arithmetic, or real(), for anything that leaves the library.
// Names starting with __ are internal.

#macro GMFIRMATA_VERSION "0.1.0"
#macro __FIRMATA_SYSEX_START 0xF0
#macro __FIRMATA_SYSEX_END   0xF7
#macro __FIRMATA_RX_SYSEX_MAX 16384

enum FirmataError
{
    Ok = 0,
    InvalidBoard = -1,      // not a board (or undefined)
    InvalidArgument = -2,   // a value out of range: a pin the board does not have, a stepper number, data over 7 bits...
    NotReady = -3,          // the board has not answered yet: wait for the Ready event
    NotConnected = -4,      // the board was closed or unplugged
    Unsupported = -5,       // this pin or firmware cannot do it
    Timeout = -6,           // the board did not answer in time
    TooLong = -7,           // the message does not fit the board's buffer (FirmataOptions.max_sysex)
    TransportFailed = -8,   // the port could not be opened or written
    Cancelled = -9,         // firmata_close, firmata_reset, a board restart or a newer request ended it
    Incomplete = -10        // the device answered with fewer bytes than asked (I2C: nothing at that address)
}

enum FirmataState
{
    Closed = 0,
    Opening = 1,    // the transport is opening
    Handshake = 2,  // asking the board what it is
    Ready = 3
}

enum FirmataEventType
{
    Ready = 0,      // the board answered: its pins are known and every call works
    Closed = 1,     // unplugged / connection lost after Ready. The struct stays readable; open a new board to go on
    Error = 2,      // it could not be opened or did not answer (error, message). Exactly one of Ready / Error comes
    Restarted = 3,  // the board reset itself (reset button, power dip): every pin is back to its default, set them again
    Digital = 4,    // a watched digital pin changed: pin, value (0 / 1)
    Analog = 5,     // a watched analog pin changed: pin, channel, value
    Text = 6,       // the board sent a string: text (StandardFirmata reports its errors this way)
    Sysex = 7       // a sysex message GMFirmata does not know: command, data (7-bit bytes)
}

// The numbers are Firmata's own
enum FirmataPinMode
{
    Unknown = -1,   // not set since the board started
    Input = 0,
    Output = 1,
    Analog = 2,
    Pwm = 3,
    Servo = 4,
    Shift = 5,
    I2c = 6,
    OneWire = 7,
    Stepper = 8,
    Encoder = 9,
    Serial = 10,
    InputPullup = 11,
    Spi = 12,
    Sonar = 13,
    Tone = 14,
    Dht = 15,
    Count = 16
}

// FirmataStepperConfig.wires
enum FirmataStepperWires
{
    Driver = 1,     // a step + direction driver (A4988, DRV8825, TMC2209, EasyDriver...)
    Two = 2,
    Three = 3,
    Four = 4
}

enum FirmataStepperStep
{
    Whole = 0,
    Half = 1,
    Quarter = 2,
    Eighth = 3,
    Sixteenth = 4
}

// ---------------------------------------------------------------------------------------------------------------------
// Structs
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Options of firmata_open and the functions built on it. Change the fields you need.
function FirmataOptions() constructor
{
    handshake_timeout_ms = 10000;   // Error (Timeout) when the board has not told what it is after this long
    retry_ms = 1000;                // an unanswered handshake question is sent again after this long
    reply_timeout_ms = 1000;        // I2C / OneWire / pin state... answers; a late one is dropped
    max_sysex = 64;                 // the firmware's message buffer (MAX_DATA_BYTES). 64 in the stock sketches
    skip_unchanged = true;          // writing the value a pin already has sends nothing
}

/// @desc What the board's callback and the pin callbacks get
function FirmataEvent(_type, _board) constructor
{
    type = _type;           // FirmataEventType
    board = _board;
    pin = -1;
    channel = -1;           // Analog: the analog channel (0 = A0)
    value = 0;
    text = "";
    command = 0;            // Sysex: its id
    data = [];              // Sysex: its bytes, 7 bits each
    error = FirmataError.Ok;
    message = "";
}

/// @desc What the callback of one request gets
function FirmataResult(_board, _kind) constructor
{
    board = _board;
    kind = _kind;           // "i2c", "onewire", "onewire_search", "pin_state", "stepper", "stepper_position", "stepper_group", "encoder"
    success = false;
    error = FirmataError.Ok;
    message = "";
    pin = -1;
    device = -1;            // I2C address, stepper / encoder / group number
    reg = -1;               // I2C: the register asked for
    value = 0;              // pin_state: the state; stepper / encoder: the position
    mode = FirmataPinMode.Unknown; // pin_state
    data = [];              // I2C / OneWire: the bytes read
    addresses = [];         // onewire_search: one array of 8 bytes per device
}

/// @desc firmata_stepper_config: which pins a stepper motor is on
/// @param {enum.FirmataStepperWires} _wires
/// @param {array<real>} _pins Driver: [step, direction]. Two / three / four wires: the motor pins in order
function FirmataStepperConfig(_wires, _pins) constructor
{
    wires = _wires;
    pins = _pins;
    step_size = FirmataStepperStep.Whole;
    enable_pin = -1;        // the driver's enable pin, or -1
    invert = 0;             // bits: 1 = first pin, 2 = second, 4 = third, 8 = fourth, 16 = enable pin
}

/// @desc firmata_onewire_transfer: one exchange on a OneWire pin, done in this order: reset, select, write, read, delay
function FirmataOneWireRequest() constructor
{
    reset = true;
    address = undefined;    // the device's 8 bytes (from firmata_onewire_search), or undefined = every device (skip ROM)
    select = true;          // false: neither select nor skip (go on with the device already selected)
    write = [];             // bytes to write
    read = 0;               // how many bytes to read after writing
    delay_ms = 0;           // the board waits this long at the end (a sensor's conversion time)
}

// ---------------------------------------------------------------------------------------------------------------------
// Library
// ---------------------------------------------------------------------------------------------------------------------

global.__firmata = {
    boards: [],         // open ones
    deferred: [],       // callbacks to call on the next frame
    tickers: [],        // functions called every frame (simulated boards)
    source: undefined,
    last_error: ""
};

/// @ignore A copy of an array
function __firmata_copy(_array)
{
    var _c = [];
    array_copy(_c, 0, _array, 0, array_length(_array));
    return _c;
}

/// @ignore Every frame, in every room: late answers, refused requests, simulated boards
function __firmata_tick()
{
    var _g = global.__firmata;
    var _d = _g.deferred;
    if (array_length(_d) > 0)
    {
        _g.deferred = [];
        for (var _i = 0; _i < array_length(_d); _i++) __firmata_call(_d[_i].callback, _d[_i].arg);
    }
    var _t = __firmata_copy(_g.tickers); // copies: a callback may open or close boards
    for (var _i = 0; _i < array_length(_t); _i++) _t[_i]();
    var _b = __firmata_copy(_g.boards);
    for (var _i = 0; _i < array_length(_b); _i++) _b[_i].__tick();
}

/// @ignore Starts the frame tick the first time something needs it
function __firmata_wake()
{
    var _g = global.__firmata;
    if (!is_undefined(_g.source)) return;
    _g.source = time_source_create(time_source_global, 1, time_source_units_frames, __firmata_tick, [], -1);
    time_source_start(_g.source);
}

/// @ignore
function __firmata_call(_callback, _arg)
{
    if (is_callable(_callback)) _callback(_arg);
}

/// @ignore Calls it on the next frame
function __firmata_defer(_callback, _arg)
{
    if (!is_callable(_callback)) return;
    array_push(global.__firmata.deferred, { callback: _callback, arg: _arg });
    __firmata_wake();
}

/// @ignore
function __firmata_fail(_error, _message)
{
    global.__firmata.last_error = _message;
    return _error;
}

/// @ignore
function __firmata_is_board(_board)
{
    return is_struct(_board) && is_instanceof(_board, FirmataBoard);
}

/// @ignore Is the board ready, does it have the pin, can the pin do the mode? Ok or the error.
function __firmata_check(_board, _pin = undefined, _mode = undefined)
{
    if (!__firmata_is_board(_board)) return __firmata_fail(FirmataError.InvalidBoard, "not a Firmata board");
    if (_board.state == FirmataState.Closed) return __firmata_fail(FirmataError.NotConnected, "the board is closed");
    if (_board.state != FirmataState.Ready) return __firmata_fail(FirmataError.NotReady, "the board has not answered yet: wait for the Ready event");
    if (is_undefined(_pin)) return FirmataError.Ok;
    if (!__firmata_is_int(_pin, 0, array_length(_board.pins) - 1)) return __firmata_fail(FirmataError.InvalidArgument, "the board has no pin " + string(_pin));
    if (!is_undefined(_mode) && (!__firmata_is_int(_mode, 0, FirmataPinMode.Count - 1) || _board.pins[_pin].modes[_mode] < 0))
        return __firmata_fail(FirmataError.Unsupported, "pin " + string(_pin) + " cannot do " + firmata_pin_mode_name(_mode));
    return FirmataError.Ok;
}

/// @ignore A whole number from _min to _max?
function __firmata_is_int(_v, _min, _max)
{
    return is_numeric(_v) && _v >= _min && _v <= _max && frac(_v) == 0;
}

/// @ignore A request that cannot be sent: its callback hears it on the next frame. Returns the error.
function __firmata_refuse(_callback, _result, _error)
{
    _result.success = false;
    _result.error = _error;
    _result.message = global.__firmata.last_error;
    __firmata_defer(_callback, _result);
    return _error;
}

/// @desc The library's version
/// @returns {string}
function firmata_get_version()
{
    return "GMFirmata " + GMFIRMATA_VERSION;
}

/// @desc Why the last call that failed did
/// @returns {string}
function firmata_last_error()
{
    return global.__firmata.last_error;
}

/// @desc Closes every board and drops every callback. Optional at game end.
function firmata_shutdown()
{
    var _g = global.__firmata;
    var _b = __firmata_copy(_g.boards);
    for (var _i = 0; _i < array_length(_b); _i++) firmata_close(_b[_i]);
    _g.deferred = [];
}

// ---------------------------------------------------------------------------------------------------------------------
// Board
// ---------------------------------------------------------------------------------------------------------------------
//
// Transports: anything that carries bytes both ways. A transport is a struct with
//   name                  what firmata_get_info shows ("COM3")
//   start(link)           opens it. Then (or at once) it calls link.opened(), link.received(buffer, size) for every
//                         piece that arrives (bytes 0..size-1), and link.closed(message) when the connection is lost or
//                         link.failed(message) when it cannot be opened
//   write(buffer, size)   sends bytes 0..size-1 of the buffer (it is reused: copy them). Returns < 0 on failure
//   stop()                closes it (called once, also after closed / failed). Calling link after that is harmless

/// @desc A board, made by firmata_open. Read state / protocol_* / firmware_* / pins freely; change nothing.
function FirmataBoard(_transport, _callback, _options) constructor
{
    state = FirmataState.Opening;
    transport = _transport;
    options = _options;
    callback = _callback;
    protocol_major = 0;
    protocol_minor = 0;
    firmware_name = "";
    firmware_major = 0;
    firmware_minor = 0;
    pins = [];              // per pin: modes[mode] = resolution in bits or -1, channel, mode, value...
    channels = [];          // analog channel -> pin
    sampling_ms = 19;
    bytes_received = 0;
    bytes_sent = 0;

    __tx = buffer_create(128, buffer_grow, 1);
    __cmd = 0;              // the command whose data bytes are arriving (0 = none)
    __args = [];
    __in_sysex = false;
    __step = 0;             // handshake: 0 version, 1 firmware, 2 capabilities, 3 analog mapping
    __step_tries = 0;
    __step_at = 0;
    __opened_at = current_time;
    __firmware_asked = -1000000;
    __pending = [];         // requests waiting for one answer
    __streams = [];         // I2C continuous reads
    __sysex_handlers = [];
    __encoders = [];
    __i2c_ready = false;
    __onewire_id = 0;

    var _me = self;
    __link = {
        board: _me,
        opened: function() { board.__on_opened(); },
        received: function(_buffer, _size) { board.__on_received(_buffer, _size); },
        closed: function(_message) { board.__on_lost(_message); },
        failed: function(_message) { board.__on_failed(FirmataError.TransportFailed, _message); }
    };

    static __emit = function(_ev)
    {
        __firmata_call(callback, _ev);
    }

    // --- sending ---

    /// Sends an array of bytes. Ok or an error.
    static __send = function(_bytes)
    {
        var _n = array_length(_bytes);
        buffer_seek(__tx, buffer_seek_start, 0);
        for (var _i = 0; _i < _n; _i++) buffer_write(__tx, buffer_u8, _bytes[_i]);
        var _r = transport.write(__tx, _n);
        if (is_numeric(_r) && _r < 0) return __firmata_fail(FirmataError.TransportFailed, "could not write to " + string(transport.name));
        bytes_sent += _n;
        return FirmataError.Ok;
    }

    /// Sends F0 <command> <data...> F7
    static __send_sysex = function(_command, _data)
    {
        var _n = array_length(_data);
        if (_n + 1 > options.max_sysex)
            return __firmata_fail(FirmataError.TooLong, "the message has " + string(_n + 1) + " bytes and the board takes " + string(options.max_sysex) + " (FirmataOptions.max_sysex)");
        return __send(array_concat([__FIRMATA_SYSEX_START, _command], _data, [__FIRMATA_SYSEX_END]));
    }

    // --- requests waiting for an answer: found again by kind + key ---

    /// _timeout < 0: no limit. _want: how many bytes the answer should have
    static __expect = function(_result, _callback, _key, _timeout, _want = 0)
    {
        array_push(__pending, { result: _result, callback: _callback, key: _key, want: _want, deadline: _timeout < 0 ? -1 : current_time + _timeout });
        return FirmataError.Ok;
    }

    /// Takes the oldest one out of the list (undefined when there is none)
    static __take = function(_kind, _key)
    {
        for (var _i = 0; _i < array_length(__pending); _i++)
        {
            var _p = __pending[_i];
            if (_p.key != _key || _p.result.kind != _kind) continue;
            array_delete(__pending, _i, 1);
            return _p;
        }
        return undefined;
    }

    static __finish = function(_p)
    {
        _p.result.success = true;
        __firmata_call(_p.callback, _p.result);
    }

    /// Its data arrived: complete, or short
    static __finish_data = function(_p, _data, _what)
    {
        _p.result.data = _data;
        var _n = array_length(_data);
        if (_n >= _p.want) __finish(_p);
        else __abort(_p, FirmataError.Incomplete, "the " + _what + " device sent " + string(_n) + " of " + string(_p.want) + " bytes");
    }

    static __abort = function(_p, _error, _message)
    {
        _p.result.error = _error;
        _p.result.message = _message;
        __firmata_defer(_p.callback, _p.result);
    }

    static __abort_all = function(_error, _message)
    {
        var _list = __pending;
        __pending = [];
        for (var _i = 0; _i < array_length(_list); _i++) __abort(_list[_i], _error, _message);
        __streams = [];
    }

    // --- life cycle ---

    static __on_opened = function()
    {
        if (state != FirmataState.Opening) return;
        state = FirmataState.Handshake;
        __ask();
    }

    static __on_failed = function(_error, _message)
    {
        if (state == FirmataState.Closed) return;
        if (state == FirmataState.Ready) { __on_lost(_message); return; }
        __release(_error, _message);
        __firmata_fail(_error, _message);
        var _ev = new FirmataEvent(FirmataEventType.Error, self);
        _ev.error = _error;
        _ev.message = _message;
        __firmata_defer(callback, _ev); // it may happen inside firmata_open itself
    }

    static __on_lost = function(_message)
    {
        if (state == FirmataState.Closed) return;
        if (state != FirmataState.Ready)
        {
            __on_failed(FirmataError.NotConnected, "the connection closed before the board answered" + (_message != "" ? ": " + _message : ""));
            return;
        }
        __release(FirmataError.NotConnected, "the board was disconnected");
        var _ev = new FirmataEvent(FirmataEventType.Closed, self);
        _ev.error = FirmataError.NotConnected;
        _ev.message = _message;
        __emit(_ev);
    }

    static __release = function(_error, _message)
    {
        state = FirmataState.Closed;
        __abort_all(_error, _message);
        transport.stop();
        buffer_delete(__tx);
        var _list = global.__firmata.boards;
        for (var _i = array_length(_list) - 1; _i >= 0; _i--) if (_list[_i] == self) array_delete(_list, _i, 1);
    }

    /// Everything the firmware forgets when it resets
    static __forget_pins = function()
    {
        for (var _i = 0; _i < array_length(pins); _i++) __set_local_mode(_i, FirmataPinMode.Unknown);
        __i2c_ready = false;
        __encoders = [];
    }

    /// Our side of a mode change: nothing known about the pin's value, nobody watching it
    static __set_local_mode = function(_pin, _mode)
    {
        var _p = pins[_pin];
        _p.mode = _mode;
        _p.value = -1;
        _p.out = -1;
        _p.told = -1;
        _p.watched = false;
        _p.on_change = undefined;
    }

    // --- handshake: one question at a time, asked again until it is answered ---

    static __ask = function()
    {
        __step_at = current_time;
        __step_tries++;
        switch (__step)
        {
            case 0: __send([0xF9]); break;
            case 1: __firmware_asked = current_time; __send([__FIRMATA_SYSEX_START, 0x79, __FIRMATA_SYSEX_END]); break;
            case 2: __send([__FIRMATA_SYSEX_START, 0x6B, __FIRMATA_SYSEX_END]); break;
            case 3: __send([__FIRMATA_SYSEX_START, 0x69, __FIRMATA_SYSEX_END]); break;
        }
    }

    static __next_step = function(_answered)
    {
        if (state != FirmataState.Handshake || __step != _answered) return;
        __step++;
        __step_tries = 0;
        if (__step <= 3) { __ask(); return; }
        state = FirmataState.Ready;
        __emit(new FirmataEvent(FirmataEventType.Ready, self));
    }

    static __tick = function()
    {
        if (state == FirmataState.Closed) return;
        var _now = current_time;
        if (state != FirmataState.Ready)
        {
            if (_now - __opened_at >= options.handshake_timeout_ms)
            {
                var _what = ["did not answer: is StandardFirmata on it, at this baud rate?", "did not name its firmware",
                             "did not list its pins: upload StandardFirmata or ConfigurableFirmata", "did not list its analog pins"];
                __on_failed(FirmataError.Timeout, state == FirmataState.Opening ? "the connection did not open in time" : "the board " + _what[__step]);
                return;
            }
            if (state == FirmataState.Handshake && _now - __step_at >= options.retry_ms)
            {
                if (__step == 1 && __step_tries >= 2) __next_step(1); // its name is not essential
                else __ask();
            }
            return;
        }
        for (var _i = array_length(__pending) - 1; _i >= 0; _i--)
        {
            var _p = __pending[_i];
            if (_p.deadline < 0 || _now < _p.deadline) continue;
            array_delete(__pending, _i, 1);
            __abort(_p, FirmataError.Timeout, "the board did not answer in time");
        }
    }

    // --- receiving ---

    static __on_received = function(_buffer, _size)
    {
        if (state == FirmataState.Closed) return;
        // Copied first: a callback below may close the board and free the transport's buffer
        var _bytes = array_create(_size);
        buffer_seek(_buffer, buffer_seek_start, 0);
        for (var _i = 0; _i < _size; _i++) _bytes[_i] = buffer_read(_buffer, buffer_u8);
        bytes_received += _size;
        for (var _i = 0; _i < _size && state != FirmataState.Closed; _i++) __parse(_bytes[_i]);
    }

    static __parse = function(_b)
    {
        if (_b >= 0x80)
        {
            var _message = __args, _whole = __in_sysex && _b == __FIRMATA_SYSEX_END;
            // Any command byte ends what was arriving (bytes were lost, or the board restarted in the middle)
            __in_sysex = _b == __FIRMATA_SYSEX_START;
            __args = [];
            var _high = _b & 0xF0;
            __cmd = (_high == 0xE0 || _high == 0x90 || _b == 0xF9) ? _b : 0; // the ones a board sends: 2 bytes each
            if (_whole && array_length(_message) > 0) __on_sysex(_message);
            return;
        }
        if (__in_sysex)
        {
            array_push(__args, _b);
            if (array_length(__args) > __FIRMATA_RX_SYSEX_MAX) { __in_sysex = false; __args = []; }
            return;
        }
        if (__cmd == 0) return; // noise (a bootloader's chatter, a wrong baud rate)
        array_push(__args, _b);
        if (array_length(__args) < 2) return;
        var _c = __cmd, _a = __args;
        __cmd = 0;
        __args = [];
        if (_c == 0xF9) __on_version(_a[0], _a[1]);
        else if ((_c & 0xF0) == 0xE0) __on_analog(_c mod 16, _a[0] + _a[1] * 128);
        else __on_port(_c mod 16, _a[0] + _a[1] * 128);
    }

    static __on_version = function(_major, _minor)
    {
        protocol_major = _major;
        protocol_minor = _minor;
        __next_step(0);
    }

    static __on_analog = function(_channel, _value)
    {
        if (state != FirmataState.Ready || _channel >= array_length(channels) || channels[_channel] < 0) return;
        var _pin = channels[_channel], _p = pins[_pin];
        if (!_p.watched || _p.mode != FirmataPinMode.Analog) return;
        _p.value = _value;
        if (_p.told >= 0 && abs(_value - _p.told) < _p.threshold) return;
        _p.told = _value;
        var _ev = new FirmataEvent(FirmataEventType.Analog, self);
        _ev.pin = _pin;
        _ev.channel = _channel;
        _ev.value = _value;
        __firmata_call(_p.on_change, _ev);
        if (state == FirmataState.Ready) __emit(_ev);
    }

    static __on_port = function(_port, _mask)
    {
        for (var _i = 0; _i < 8; _i++)
        {
            var _pin = _port * 8 + _i;
            if (state != FirmataState.Ready || _pin >= array_length(pins)) return;
            var _p = pins[_pin], _v = real((_mask >> _i) & 1);
            if (!_p.watched || _p.mode == FirmataPinMode.Analog || _p.value == _v) continue;
            _p.value = _v;
            var _ev = new FirmataEvent(FirmataEventType.Digital, self);
            _ev.pin = _pin;
            _ev.value = _v;
            __firmata_call(_p.on_change, _ev);
            if (state == FirmataState.Ready) __emit(_ev);
        }
    }

    static __on_sysex = function(_m)
    {
        switch (_m[0])
        {
            case 0x79: __on_firmware(_m); return;
            case 0x6C: __on_capabilities(_m); return;
            case 0x6A: __on_mapping(_m); return;
        }
        if (state != FirmataState.Ready) return;
        var _n = array_length(_m);
        var _ev = new FirmataEvent(FirmataEventType.Sysex, self);
        _ev.command = _m[0];
        for (var _i = 0; _i < array_length(__sysex_handlers); _i++)
        {
            if (__sysex_handlers[_i].command != _m[0]) continue;
            array_copy(_ev.data, 0, _m, 1, _n - 1);
            __firmata_call(__sysex_handlers[_i].callback, _ev);
            return;
        }
        switch (_m[0])
        {
            case 0x71:
                _ev.type = FirmataEventType.Text;
                _ev.text = __firmata_bytes_to_string(firmata_decode_pairs(_m, 1));
                break;
            case 0x6F: // analog channels over 15
                if (_n >= 3) __on_analog(_m[1], __firmata_number(_m, 2, _n - 2));
                return;
            case 0x6E: __on_pin_state(_m); return;
            case 0x77: __on_i2c(_m); return;
            case 0x73: __on_onewire(_m); return;
            case 0x62: __on_stepper(_m); return;
            case 0x61: __on_encoder(_m); return;
            default: array_copy(_ev.data, 0, _m, 1, _n - 1);
        }
        __emit(_ev);
    }

    static __on_firmware = function(_m)
    {
        if (array_length(_m) < 3) return;
        firmware_major = _m[1];
        firmware_minor = _m[2];
        firmware_name = __firmata_bytes_to_string(firmata_decode_pairs(_m, 3));
        if (state != FirmataState.Ready) { __next_step(1); return; }
        // Nobody asked: the sketch sends it when it starts, so the board has just restarted
        if (current_time - __firmware_asked < 2000) return;
        __abort_all(FirmataError.Cancelled, "the board restarted");
        __forget_pins();
        sampling_ms = 19;
        __emit(new FirmataEvent(FirmataEventType.Restarted, self));
    }

    static __on_capabilities = function(_m)
    {
        if (state != FirmataState.Handshake || __step != 2) return;
        pins = [];
        var _n = array_length(_m), _i = 1, _p = __firmata_new_pin();
        while (_i < _n)
        {
            if (_m[_i] == 0x7F) { array_push(pins, _p); _p = __firmata_new_pin(); _i++; continue; }
            if (_i + 1 >= _n) break;
            if (_m[_i] < FirmataPinMode.Count) _p.modes[_m[_i]] = _m[_i + 1]; // newer modes are ignored, as the protocol asks
            _i += 2;
        }
        if (array_length(pins) > 0) __next_step(2);
    }

    static __on_mapping = function(_m)
    {
        if (state != FirmataState.Handshake || __step != 3) return;
        channels = [];
        for (var _i = 0; _i < min(array_length(_m) - 1, array_length(pins)); _i++)
        {
            var _c = _m[_i + 1];
            if (_c == 0x7F) continue;
            while (array_length(channels) <= _c) array_push(channels, -1);
            channels[_c] = _i;
            pins[_i].channel = _c;
        }
        __next_step(3);
    }

    static __on_pin_state = function(_m)
    {
        var _n = array_length(_m);
        if (_n < 3 || _m[1] >= array_length(pins)) return;
        var _p = __take("pin_state", _m[1]);
        if (is_undefined(_p)) return;
        _p.result.mode = _m[2];
        _p.result.value = __firmata_number(_m, 3, _n - 3);
        __finish(_p);
    }

    static __on_i2c = function(_m)
    {
        var _b = firmata_decode_pairs(_m, 1), _n = array_length(_b);
        if (_n < 2) return;
        var _key = _b[0] * 256 + (_b[1] & 0xFF), _data = [];
        array_copy(_data, 0, _b, 2, _n - 2);
        var _p = __take("i2c", _key);
        if (!is_undefined(_p)) { __finish_data(_p, _data, "I2C"); return; }
        for (var _i = 0; _i < array_length(__streams); _i++)
        {
            var _s = __streams[_i];
            if (_s.key != _key) continue;
            var _r = new FirmataResult(self, "i2c");
            _r.device = _s.address;
            _r.reg = _s.reg;
            __finish_data({ result: _r, callback: _s.callback, want: _s.want }, _data, "I2C");
            return;
        }
    }

    static __on_onewire = function(_m)
    {
        if (array_length(_m) < 3) return;
        var _sub = _m[1], _pin = _m[2], _b = firmata_decode_packed(_m, 3), _p;
        if (_sub == 0x42 || _sub == 0x45)
        {
            _p = __take("onewire_search", _pin * 2 + (_sub == 0x45));
            if (is_undefined(_p)) return;
            for (var _i = 0; _i + 8 <= array_length(_b); _i += 8)
            {
                var _rom = [];
                array_copy(_rom, 0, _b, _i, 8);
                array_push(_p.result.addresses, _rom);
            }
            __finish(_p);
        }
        else if (_sub == 0x43 && array_length(_b) >= 2)
        {
            _p = __take("onewire", _pin * 65536 + _b[0] + _b[1] * 256);
            if (is_undefined(_p)) return;
            var _data = [];
            array_copy(_data, 0, _b, 2, array_length(_b) - 2);
            __finish_data(_p, _data, "OneWire");
        }
    }

    static __on_stepper = function(_m)
    {
        var _n = array_length(_m), _p = undefined;
        if (_n < 3) return;
        switch (_m[1])
        {
            case 0x06: _p = __take("stepper_position", _m[2]); break;
            case 0x0A: _p = __take("stepper", _m[2]); break;
            case 0x24: _p = __take("stepper_group", _m[2]); break;
        }
        if (is_undefined(_p)) return;
        if (_n >= 8) _p.result.value = __firmata_decode_i32(_m, 3);
        __finish(_p);
    }

    static __on_encoder = function(_m)
    {
        for (var _i = 1; _i + 5 <= array_length(_m) && state == FirmataState.Ready; _i += 5)
        {
            var _id = _m[_i] mod 64, _pos = __firmata_number(_m, _i + 1, 4) * ((_m[_i] & 0x40) ? -1 : 1);
            var _p = __take("encoder", _id);
            if (!is_undefined(_p)) { _p.result.value = _pos; __finish(_p); continue; }
            if (_id >= array_length(__encoders) || is_undefined(__encoders[_id])) continue;
            var _e = __encoders[_id];
            if (_e.position == _pos) continue; // automatic reports repeat the position
            _e.position = _pos;
            var _r = new FirmataResult(self, "encoder");
            _r.device = _id;
            _r.value = _pos;
            _r.success = true;
            __firmata_call(_e.callback, _r);
        }
    }
}

/// @ignore
function __firmata_new_pin()
{
    return {
        modes: array_create(FirmataPinMode.Count, -1), channel: -1, mode: FirmataPinMode.Unknown,
        value: -1,          // last input value (-1: none yet)
        out: -1,            // last value written (-1: none)
        watched: false, on_change: undefined, threshold: 1,
        told: -1            // the analog value of the last event
    };
}

/// @desc Opens a board through a transport (firmata_serial_open and friends call this). Returns the board at once;
///       the callback gets exactly one Ready or Error, then the board's other events.
/// @param {struct} _transport firmata_transport_serial(...), firmata_transport_sim(...) or your own
/// @param {function} [_callback] function(FirmataEvent)
/// @param {struct.FirmataOptions} [_options]
/// @returns {struct.FirmataBoard}
function firmata_open(_transport, _callback = undefined, _options = undefined)
{
    var _board = new FirmataBoard(_transport, _callback, is_undefined(_options) ? new FirmataOptions() : _options);
    array_push(global.__firmata.boards, _board);
    __firmata_wake();
    _transport.start(_board.__link);
    return _board;
}

/// @desc Closes the board. Requests still waiting answer Cancelled; the board's callback gets nothing more. Outputs keep
///       their last value: call firmata_reset first to let go of them.
function firmata_close(_board)
{
    if (!__firmata_is_board(_board)) return __firmata_fail(FirmataError.InvalidBoard, "not a Firmata board");
    if (_board.state != FirmataState.Closed) _board.__release(FirmataError.Cancelled, "the board was closed");
    return FirmataError.Ok;
}

/// @returns {bool} true from the Ready event until the board is closed or unplugged
function firmata_is_ready(_board)
{
    return __firmata_is_board(_board) && _board.state == FirmataState.Ready;
}

/// @returns {enum.FirmataState} Closed for anything that is not a board
function firmata_get_state(_board)
{
    return __firmata_is_board(_board) ? _board.state : FirmataState.Closed;
}

/// @desc What the board is, or undefined when _board is not one
/// @returns {struct}
function firmata_get_info(_board)
{
    if (!__firmata_is_board(_board)) return undefined;
    return {
        state: _board.state,
        transport: _board.transport.name,
        protocol: string(_board.protocol_major) + "." + string(_board.protocol_minor),
        firmware: _board.firmware_name,
        firmware_version: string(_board.firmware_major) + "." + string(_board.firmware_minor),
        pin_count: array_length(_board.pins),
        analog_count: array_length(_board.channels),
        sampling_ms: _board.sampling_ms,
        bytes_received: _board.bytes_received,
        bytes_sent: _board.bytes_sent
    };
}

/// @desc Resets the firmware's state: outputs off, servos released, watches and continuous reads stopped
function firmata_reset(_board)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok) return _e;
    _board.__abort_all(FirmataError.Cancelled, "the board was reset");
    _board.__forget_pins();
    return _board.__send([0xFF]);
}

/// @desc How often the board sends watched analog pins and continuous I2C reads (every 19 ms unless you change it)
/// @param {struct.FirmataBoard} _board
/// @param {real} _ms 1 to 16383. Short intervals with many pins can fill a 57600 baud line
function firmata_set_sampling_interval(_board, _ms)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok) return _e;
    if (!__firmata_is_int(_ms, 1, 16383)) return __firmata_fail(FirmataError.InvalidArgument, "the sampling interval must be 1 to 16383 ms");
    _board.sampling_ms = _ms;
    return _board.__send_sysex(0x7A, [_ms & 0x7F, _ms >> 7]);
}

// ---------------------------------------------------------------------------------------------------------------------
// Pins
// ---------------------------------------------------------------------------------------------------------------------

/// @returns {real} how many pins the board has (0 before Ready)
function firmata_pin_count(_board)
{
    return __firmata_is_board(_board) ? array_length(_board.pins) : 0;
}

/// @desc The pin number of an analog input: firmata_analog_pin(board, 0) is A0
/// @returns {real} the pin, or -1 when the board does not have that channel
function firmata_analog_pin(_board, _channel)
{
    if (!__firmata_is_board(_board) || !__firmata_is_int(_channel, 0, array_length(_board.channels) - 1)) return -1;
    return _board.channels[_channel];
}

/// @returns {bool} whether the pin can be used in a FirmataPinMode
function firmata_pin_supports(_board, _pin, _mode)
{
    return __firmata_check(_board, _pin, _mode) == FirmataError.Ok;
}

/// @returns {real} the mode's resolution in bits on that pin (10 = 0 to 1023), or -1 when the pin cannot do it
function firmata_pin_resolution(_board, _pin, _mode)
{
    return __firmata_check(_board, _pin, _mode) == FirmataError.Ok ? _board.pins[_pin].modes[_mode] : -1;
}

/// @returns {enum.FirmataPinMode} the mode it was last set to (Unknown before that)
function firmata_pin_get_mode(_board, _pin)
{
    return __firmata_check(_board, _pin) == FirmataError.Ok ? _board.pins[_pin].mode : FirmataPinMode.Unknown;
}

/// @desc Sets what a pin does and ends its watch. Rarely needed: the write and watch functions set the mode themselves.
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {enum.FirmataPinMode} _mode
function firmata_pin_set_mode(_board, _pin, _mode)
{
    var _e = __firmata_check(_board, _pin, _mode);
    if (_e == FirmataError.Ok) _e = _board.__send([0xF4, _pin, _mode]);
    if (_e == FirmataError.Ok) _board.__set_local_mode(_pin, _mode);
    return _e;
}

/// @desc A FirmataPinMode in words
function firmata_pin_mode_name(_mode)
{
    static _names = ["input", "output", "analog", "PWM", "servo", "shift", "I2C", "OneWire", "stepper", "encoder", "serial", "input pull-up", "SPI", "sonar", "tone", "DHT"];
    return __firmata_is_int(_mode, 0, array_length(_names) - 1) ? _names[_mode] : "unknown";
}

/// @desc Asks the board what mode a pin is in and its state: the value written to an output, 1 = pull-up on for an input
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {function} _callback function(FirmataResult): mode, value
function firmata_pin_query(_board, _pin, _callback)
{
    var _r = new FirmataResult(_board, "pin_state");
    _r.pin = _pin;
    var _e = __firmata_check(_board, _pin);
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x6D, [_pin]);
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    return _board.__expect(_r, _callback, _pin, _board.options.reply_timeout_ms);
}

/// @desc Turns an output pin on or off
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {bool} _on
function firmata_digital_write(_board, _pin, _on)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.Output);
    if (_e != FirmataError.Ok) return _e;
    var _p = _board.pins[_pin], _v = _on ? 1 : 0;
    if (_p.mode != FirmataPinMode.Output)
    {
        _e = firmata_pin_set_mode(_board, _pin, FirmataPinMode.Output);
        if (_e != FirmataError.Ok) return _e;
    }
    else if (_p.out == _v && _board.options.skip_unchanged) return FirmataError.Ok;
    _p.out = _v;
    if (_board.protocol_major > 2 || (_board.protocol_major == 2 && _board.protocol_minor >= 5)) return _board.__send([0xF5, _pin, _v]);
    // Older firmware: the whole port (8 pins) at once
    var _port = _pin div 8, _mask = 0;
    for (var _i = 0; _i < 8; _i++)
    {
        var _n = _port * 8 + _i;
        if (_n < array_length(_board.pins) && _board.pins[_n].mode == FirmataPinMode.Output && _board.pins[_n].out == 1) _mask |= 1 << _i;
    }
    return _board.__send([0x90 | _port, _mask & 0x7F, _mask >> 7]);
}

/// @desc Starts reading a digital pin: the board sends its value now and whenever it changes. Read it with
///       firmata_digital_read, or from the callback / the board's Digital events.
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {function} [_callback] function(FirmataEvent): pin, value (0 / 1)
/// @param {enum.FirmataPinMode} [_mode] InputPullup for a button between the pin and GND (pressed = 0), else Input
function firmata_digital_watch(_board, _pin, _callback = undefined, _mode = FirmataPinMode.Input)
{
    if (_mode != FirmataPinMode.Input && _mode != FirmataPinMode.InputPullup) return __firmata_fail(FirmataError.InvalidArgument, "a watched pin is Input or InputPullup");
    var _e = __firmata_check(_board, _pin, _mode);
    if (_e != FirmataError.Ok) return _e;
    if (_board.pins[_pin].mode != _mode)
    {
        _e = firmata_pin_set_mode(_board, _pin, _mode);
        if (_e != FirmataError.Ok) return _e;
    }
    var _p = _board.pins[_pin];
    _p.watched = true;
    _p.on_change = _callback;
    _p.value = -1;
    return _board.__send([0xD0 | (_pin div 8), 1]);
}

/// @desc Stops reading a digital pin
function firmata_digital_unwatch(_board, _pin)
{
    var _e = __firmata_check(_board, _pin);
    if (_e != FirmataError.Ok) return _e;
    var _p = _board.pins[_pin], _port = _pin div 8;
    if (!_p.watched || _p.mode == FirmataPinMode.Analog) return FirmataError.Ok;
    _p.watched = false;
    _p.on_change = undefined;
    for (var _i = _port * 8; _i < min(_port * 8 + 8, array_length(_board.pins)); _i++)
        if (_board.pins[_i].watched && _board.pins[_i].mode != FirmataPinMode.Analog) return FirmataError.Ok; // the board reports 8 pins together
    return _board.__send([0xD0 | _port, 0]);
}

/// @desc The last value of a watched digital pin: 0 or 1 (0 until the first one arrives)
function firmata_digital_read(_board, _pin)
{
    if (__firmata_check(_board, _pin) != FirmataError.Ok || _board.pins[_pin].mode == FirmataPinMode.Analog) return 0;
    return max(0, _board.pins[_pin].value);
}

/// @desc PWM: how strong an output pin is (LED brightness, motor speed)
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {real} _value 0 to 255 on most boards (2^firmata_pin_resolution(board, pin, FirmataPinMode.Pwm) - 1); clamped and rounded
function firmata_analog_write(_board, _pin, _value)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.Pwm);
    if (_e != FirmataError.Ok) return _e;
    return __firmata_write_value(_board, _pin, FirmataPinMode.Pwm, clamp(round(_value), 0, power(2, _board.pins[_pin].modes[FirmataPinMode.Pwm]) - 1));
}

/// @ignore PWM and servos share the analog message
function __firmata_write_value(_board, _pin, _mode, _v)
{
    var _p = _board.pins[_pin];
    if (_p.mode != _mode)
    {
        var _e = firmata_pin_set_mode(_board, _pin, _mode);
        if (_e != FirmataError.Ok) return _e;
    }
    else if (_p.out == _v && _board.options.skip_unchanged) return FirmataError.Ok;
    _p.out = _v;
    if (_pin < 16 && _v < 16384) return _board.__send([0xE0 | _pin, _v & 0x7F, _v >> 7]);
    var _m = [_pin, _v mod 128, (_v div 128) mod 128];
    for (var _rest = _v div 16384; _rest > 0; _rest = _rest div 128) array_push(_m, _rest mod 128);
    return _board.__send_sysex(0x6F, _m);
}

/// @desc Starts reading an analog pin: the board sends it every sampling interval. Read it with firmata_analog_read, or
///       from the callback / the board's Analog events.
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin the pin number: firmata_analog_pin(board, 0) for A0
/// @param {function} [_callback] function(FirmataEvent): pin, channel, value
/// @param {real} [_threshold] events come only when the value moved at least this much (analog inputs flicker by 1 or 2)
function firmata_analog_watch(_board, _pin, _callback = undefined, _threshold = 1)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.Analog);
    if (_e != FirmataError.Ok) return _e;
    var _p = _board.pins[_pin];
    if (_p.channel < 0) return __firmata_fail(FirmataError.Unsupported, "pin " + string(_pin) + " has no analog channel");
    if (_p.mode != FirmataPinMode.Analog)
    {
        _e = firmata_pin_set_mode(_board, _pin, FirmataPinMode.Analog);
        if (_e != FirmataError.Ok) return _e;
    }
    _p.watched = true;
    _p.on_change = _callback;
    _p.threshold = _threshold;
    _p.told = -1;
    return __firmata_report_analog(_board, _p.channel, 1);
}

/// @ignore Channels over 15 do not fit the short message
function __firmata_report_analog(_board, _channel, _on)
{
    return _channel > 15 ? _board.__send_sysex(0x64, [_channel, _on]) : _board.__send([0xC0 | _channel, _on]);
}

/// @desc Stops reading an analog pin
function firmata_analog_unwatch(_board, _pin)
{
    var _e = __firmata_check(_board, _pin);
    if (_e != FirmataError.Ok) return _e;
    var _p = _board.pins[_pin];
    if (!_p.watched || _p.mode != FirmataPinMode.Analog) return FirmataError.Ok;
    _p.watched = false;
    _p.on_change = undefined;
    return __firmata_report_analog(_board, _p.channel, 0);
}

/// @desc The last value of a watched analog pin, as the board sends it: 0 to 1023 on most (0 until the first one arrives)
function firmata_analog_read(_board, _pin)
{
    if (__firmata_check(_board, _pin) != FirmataError.Ok || _board.pins[_pin].mode != FirmataPinMode.Analog) return 0;
    return max(0, _board.pins[_pin].value);
}

/// @desc The last value of a watched analog pin from 0 to 1, whatever the board's resolution
function firmata_analog_read_unit(_board, _pin)
{
    var _v = firmata_analog_read(_board, _pin);
    return _v == 0 ? 0 : min(1, _v / (power(2, _board.pins[_pin].modes[FirmataPinMode.Analog]) - 1));
}

// ---------------------------------------------------------------------------------------------------------------------
// Servos
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Moves a servo
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {real} _angle 0 to 180 degrees; clamped and rounded. (A continuous servo: 90 = stop)
function firmata_servo_write(_board, _pin, _angle)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.Servo);
    if (_e != FirmataError.Ok) return _e;
    return __firmata_write_value(_board, _pin, FirmataPinMode.Servo, clamp(round(_angle), 0, 180));
}

/// @desc Moves a servo by pulse width, finer than degrees
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {real} _microseconds 544 to 2400 (smaller values would be read as degrees); clamped and rounded
function firmata_servo_write_us(_board, _pin, _microseconds)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.Servo);
    if (_e != FirmataError.Ok) return _e;
    return __firmata_write_value(_board, _pin, FirmataPinMode.Servo, clamp(round(_microseconds), 544, 2400));
}

/// @desc Sets the pulse widths of 0 and 180 degrees, for a servo that does not turn all the way (Arduino's: 544 and 2400)
function firmata_servo_config(_board, _pin, _min_us, _max_us)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.Servo);
    if (_e != FirmataError.Ok) return _e;
    if (!__firmata_is_int(_min_us, 1, 16383) || !__firmata_is_int(_max_us, _min_us + 1, 16383))
        return __firmata_fail(FirmataError.InvalidArgument, "the pulses must be whole microseconds, the smaller first");
    _e = _board.__send_sysex(0x70, [_pin, _min_us & 0x7F, _min_us >> 7, _max_us & 0x7F, _max_us >> 7]);
    if (_e == FirmataError.Ok) _board.__set_local_mode(_pin, FirmataPinMode.Servo); // the firmware attaches the servo itself
    return _e;
}

// ---------------------------------------------------------------------------------------------------------------------
// I2C
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Turns I2C on. The other firmata_i2c_* calls do it by themselves; call it to set a delay.
/// @param {struct.FirmataBoard} _board
/// @param {real} [_delay_us] how long the board waits between naming a register and reading it (slow sensors)
function firmata_i2c_config(_board, _delay_us = 0)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok) return _e;
    if (!__firmata_is_int(_delay_us, 0, 16383)) return __firmata_fail(FirmataError.InvalidArgument, "the I2C delay must be 0 to 16383 microseconds");
    var _i2c_pins = [];
    for (var _i = 0; _i < array_length(_board.pins); _i++) if (_board.pins[_i].modes[FirmataPinMode.I2c] >= 0) array_push(_i2c_pins, _i);
    if (array_length(_i2c_pins) == 0) return __firmata_fail(FirmataError.Unsupported, "the board's firmware has no I2C");
    _e = _board.__send_sysex(0x78, [_delay_us & 0x7F, _delay_us >> 7]);
    if (_e != FirmataError.Ok) return _e;
    for (var _i = 0; _i < array_length(_i2c_pins); _i++) _board.__set_local_mode(_i2c_pins[_i], FirmataPinMode.I2c);
    _board.__i2c_ready = true;
    return FirmataError.Ok;
}

/// @ignore Checks the address and turns I2C on
function __firmata_i2c_begin(_board, _address)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok) return _e;
    if (!__firmata_is_int(_address, 0, 1023)) return __firmata_fail(FirmataError.InvalidArgument, "an I2C address is 0 to 127 (10-bit: to 1023)");
    return _board.__i2c_ready ? FirmataError.Ok : firmata_i2c_config(_board);
}

/// @ignore [address, flags]: addresses over 127 use the 10-bit form
function __firmata_i2c_head(_address, _flags)
{
    return _address > 127 ? [_address & 0x7F, (_address >> 7) | 0x20 | _flags] : [_address, _flags];
}

/// @desc Writes bytes to an I2C device (up to 30 with the stock firmware)
/// @param {struct.FirmataBoard} _board
/// @param {real} _address 7-bit (0x3C, 0x68...)
/// @param {array<real>|string|id.buffer} _bytes usually the register first: [0x6B, 0]
function firmata_i2c_write(_board, _address, _bytes)
{
    var _e = __firmata_i2c_begin(_board, _address);
    if (_e != FirmataError.Ok) return _e;
    var _data = __firmata_to_bytes(_bytes);
    if (is_undefined(_data)) return __firmata_fail(FirmataError.InvalidArgument, "the data must be an array of bytes (0 to 255), a string or a buffer");
    return _board.__send_sysex(0x76, array_concat(__firmata_i2c_head(_address, 0), firmata_encode_pairs(_data)));
}

/// @ignore
function __firmata_i2c_read(_board, _address, _register, _count, _flags)
{
    var _e = __firmata_i2c_begin(_board, _address);
    if (_e != FirmataError.Ok) return _e;
    if (!__firmata_is_int(_register, -1, 255)) return __firmata_fail(FirmataError.InvalidArgument, "an I2C register is 0 to 255, or -1 for none (write a 16-bit register first, then read with -1)");
    if (!__firmata_is_int(_count, 1, 62)) return __firmata_fail(FirmataError.InvalidArgument, "the firmware can read 1 to 62 bytes at a time");
    var _m = __firmata_i2c_head(_address, _flags);
    if (_register >= 0) array_push(_m, _register & 0x7F, _register >> 7);
    array_push(_m, _count & 0x7F, _count >> 7);
    return _board.__send_sysex(0x76, _m);
}

/// @desc Reads from an I2C device once
/// @param {struct.FirmataBoard} _board
/// @param {real} _address
/// @param {real} _register where to start reading, or -1 for a device without registers
/// @param {real} _count bytes to read, 1 to 62
/// @param {function} _callback function(FirmataResult): data; Incomplete when the device sent less (not there: 0 bytes)
/// @param {bool} [_restart] keep the bus between naming the register and reading (some sensors need it)
function firmata_i2c_read(_board, _address, _register, _count, _callback, _restart = false)
{
    var _r = new FirmataResult(_board, "i2c");
    _r.device = _address;
    _r.reg = _register;
    var _e = __firmata_i2c_read(_board, _address, _register, _count, 0x08 | (_restart ? 0x40 : 0));
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    return _board.__expect(_r, _callback, _address * 256 + max(0, _register), _board.options.reply_timeout_ms, _count);
}

/// @desc Reads from an I2C device again and again, every sampling interval, until firmata_i2c_stop (the firmware keeps
///       up to 8 of these). The callback gets every reading.
/// @param {struct.FirmataBoard} _board
/// @param {real} _address
/// @param {real} _register
/// @param {real} _count
/// @param {function} _callback function(FirmataResult), many times
/// @param {bool} [_restart]
function firmata_i2c_read_continuous(_board, _address, _register, _count, _callback, _restart = false)
{
    var _e = __firmata_i2c_read(_board, _address, _register, _count, 0x10 | (_restart ? 0x40 : 0));
    if (_e != FirmataError.Ok) return _e;
    array_push(_board.__streams, { address: _address, reg: _register, key: _address * 256 + max(0, _register), want: _count, callback: _callback });
    return FirmataError.Ok;
}

/// @desc Stops every continuous read of an I2C device
function firmata_i2c_stop(_board, _address)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok) return _e;
    // One stop per read: the firmware drops them one at a time, and an extra stop would end another device's
    for (var _i = array_length(_board.__streams) - 1; _i >= 0; _i--)
    {
        if (_board.__streams[_i].address != _address) continue;
        array_delete(_board.__streams, _i, 1);
        _e = _board.__send_sysex(0x76, __firmata_i2c_head(_address, 0x18));
        if (_e != FirmataError.Ok) return _e;
    }
    return FirmataError.Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// OneWire (ConfigurableFirmata)
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Sets a pin up for OneWire. The other firmata_onewire_* calls do it by themselves, with power left on.
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {bool} [_power] keep the line powered after a write, for devices without their own supply ("parasitic" DS18B20)
function firmata_onewire_config(_board, _pin, _power = true)
{
    var _e = firmata_pin_set_mode(_board, _pin, FirmataPinMode.OneWire);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x73, [0x41, _pin, _power ? 1 : 0]);
}

/// @ignore
function __firmata_onewire_begin(_board, _pin)
{
    var _e = __firmata_check(_board, _pin, FirmataPinMode.OneWire);
    if (_e != FirmataError.Ok || _board.pins[_pin].mode == FirmataPinMode.OneWire) return _e;
    return firmata_onewire_config(_board, _pin);
}

/// @desc Finds the devices on a OneWire pin
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {function} _callback function(FirmataResult): addresses = an array of 8 bytes per device (the first is its
///        family, 0x28 = DS18B20; the last a checksum, see firmata_onewire_crc8)
/// @param {bool} [_alarms] only the devices in alarm
function firmata_onewire_search(_board, _pin, _callback, _alarms = false)
{
    var _r = new FirmataResult(_board, "onewire_search");
    _r.pin = _pin;
    var _e = __firmata_onewire_begin(_board, _pin);
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x73, [_alarms ? 0x44 : 0x40, _pin]);
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    return _board.__expect(_r, _callback, _pin * 2 + (_alarms ? 1 : 0), _board.options.reply_timeout_ms);
}

/// @desc One exchange with a OneWire device: reset, select, write, read, delay (each part optional)
/// @param {struct.FirmataBoard} _board
/// @param {real} _pin
/// @param {struct.FirmataOneWireRequest} _request
/// @param {function} [_callback] function(FirmataResult): data = the bytes read. Without a read it is called once sent
function firmata_onewire_transfer(_board, _pin, _request, _callback = undefined)
{
    var _r = new FirmataResult(_board, "onewire");
    _r.pin = _pin;
    var _e = __firmata_onewire_begin(_board, _pin);
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);

    var _every = is_undefined(_request.address), _rom = _every ? [] : __firmata_to_bytes(_request.address), _write = __firmata_to_bytes(_request.write);
    if (is_undefined(_write) || is_undefined(_rom) || (!_every && array_length(_rom) != 8)
        || !__firmata_is_int(_request.read, 0, 1024) || !__firmata_is_int(_request.delay_ms, 0, 0x7FFFFFFF))
        return __firmata_refuse(_callback, _r, __firmata_fail(FirmataError.InvalidArgument, "a bad OneWire request: an address has 8 bytes, data bytes are 0 to 255"));

    var _flags = _request.reset ? 0x01 : 0, _b = [];
    if (_request.select)
    {
        _flags |= _every ? 0x02 : 0x04;
        _b = _rom;
    }
    var _id = 0;
    if (_request.read > 0)
    {
        _id = (_board.__onewire_id + 1) & 0xFFFF; // the answer carries it
        _board.__onewire_id = _id;
        _flags |= 0x08;
        _b = array_concat(_b, [_request.read & 0xFF, _request.read >> 8, _id & 0xFF, _id >> 8]);
    }
    if (_request.delay_ms > 0)
    {
        _flags |= 0x10;
        var _d = _request.delay_ms;
        _b = array_concat(_b, [_d & 0xFF, (_d >> 8) & 0xFF, (_d >> 16) & 0xFF, (_d >> 24) & 0xFF]);
    }
    if (array_length(_write) > 0)
    {
        _flags |= 0x20;
        _b = array_concat(_b, _write);
    }
    _e = _board.__send_sysex(0x73, array_concat([_flags, _pin], firmata_encode_packed(_b)));
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    if (_request.read > 0) return _board.__expect(_r, _callback, _pin * 65536 + _id, _board.options.reply_timeout_ms + _request.delay_ms, _request.read);
    _r.success = true;
    __firmata_defer(_callback, _r);
    return FirmataError.Ok;
}

/// @desc The Dallas / Maxim checksum of bytes 0 .. _count-1. A good address or DS18B20 reading has it as its last byte
function firmata_onewire_crc8(_bytes, _count)
{
    var _crc = 0;
    for (var _i = 0; _i < _count; _i++)
    {
        _crc ^= _bytes[_i];
        repeat (8) _crc = (_crc & 1) ? ((_crc >> 1) ^ 0x8C) : (_crc >> 1);
    }
    return real(_crc);
}

// ---------------------------------------------------------------------------------------------------------------------
// Stepper motors (ConfigurableFirmata: AccelStepper)
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore Ready, with a stepper number from 0 to 9
function __firmata_stepper_check(_board, _stepper)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok || __firmata_is_int(_stepper, 0, 9)) return _e;
    return __firmata_fail(FirmataError.InvalidArgument, "a stepper is number 0 to 9");
}

/// @desc Sets a stepper motor up. Call it before anything else on that stepper, then set its speed.
/// @param {struct.FirmataBoard} _board
/// @param {real} _stepper a number you choose, 0 to 9
/// @param {struct.FirmataStepperConfig} _config
function firmata_stepper_config(_board, _stepper, _config)
{
    var _e = __firmata_stepper_check(_board, _stepper);
    if (_e != FirmataError.Ok) return _e;
    if (!__firmata_is_int(_config.wires, 1, 4) || !__firmata_is_int(_config.step_size, 0, 7) || !__firmata_is_int(_config.invert, 0, 31)
        || array_length(_config.pins) != max(2, _config.wires))
        return __firmata_fail(FirmataError.InvalidArgument, "a bad stepper configuration: a driver has 2 pins (step, direction), the others one per wire");
    var _all = __firmata_copy(_config.pins), _enable = _config.enable_pin >= 0;
    if (_enable) array_push(_all, _config.enable_pin);
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        _e = __firmata_check(_board, _all[_i], FirmataPinMode.Stepper);
        if (_e != FirmataError.Ok) return _e;
    }
    var _interface = (_config.wires << 4) | (_config.step_size << 1) | (_enable ? 1 : 0);
    _e = _board.__send_sysex(0x62, array_concat([0x00, _stepper, _interface], _all, [_config.invert]));
    if (_e != FirmataError.Ok) return _e;
    for (var _i = 0; _i < array_length(_all); _i++) _board.__set_local_mode(_all[_i], FirmataPinMode.Stepper);
    return FirmataError.Ok;
}

/// @desc The stepper's speed (its top speed when it accelerates), in steps per second
function firmata_stepper_set_speed(_board, _stepper, _speed)
{
    var _e = __firmata_stepper_check(_board, _stepper);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x62, array_concat([0x09, _stepper], __firmata_encode_float(_speed)));
}

/// @desc The stepper's acceleration and deceleration, in steps per second per second; 0 = none (full speed at once)
function firmata_stepper_set_acceleration(_board, _stepper, _acceleration)
{
    var _e = __firmata_stepper_check(_board, _stepper);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x62, array_concat([0x08, _stepper], __firmata_encode_float(_acceleration)));
}

/// @ignore
function __firmata_stepper_move(_board, _stepper, _command, _value, _callback)
{
    var _r = new FirmataResult(_board, "stepper");
    _r.device = _stepper;
    var _e = __firmata_stepper_check(_board, _stepper);
    if (_e == FirmataError.Ok && !__firmata_is_int(_value, -268435455, 268435455)) _e = __firmata_fail(FirmataError.InvalidArgument, "steps are whole numbers up to 268435455");
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x62, array_concat([_command, _stepper], __firmata_encode_i32(_value)));
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    var _old = _board.__take("stepper", _stepper);
    if (!is_undefined(_old)) _board.__abort(_old, FirmataError.Cancelled, "a newer move replaced it");
    return _board.__expect(_r, _callback, _stepper, -1); // as long as the move takes
}

/// @desc Turns the stepper by a number of steps (negative = the other way)
/// @param {struct.FirmataBoard} _board
/// @param {real} _stepper
/// @param {real} _steps
/// @param {function} [_callback] function(FirmataResult) when it gets there: value = the position. Cancelled when another
///        move of this stepper replaces it
function firmata_stepper_move(_board, _stepper, _steps, _callback = undefined)
{
    return __firmata_stepper_move(_board, _stepper, 0x02, _steps, _callback);
}

/// @desc Turns the stepper to a position, in steps from where it started (or from firmata_stepper_zero)
function firmata_stepper_move_to(_board, _stepper, _position, _callback = undefined)
{
    return __firmata_stepper_move(_board, _stepper, 0x03, _position, _callback);
}

/// @desc Stops the stepper (it slows down when it has an acceleration). The move's callback is called when it stands still
function firmata_stepper_stop(_board, _stepper)
{
    var _e = __firmata_stepper_check(_board, _stepper);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x62, [0x05, _stepper]);
}

/// @desc Makes where the stepper stands position 0
function firmata_stepper_zero(_board, _stepper)
{
    var _e = __firmata_stepper_check(_board, _stepper);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x62, [0x01, _stepper]);
}

/// @desc Powers the motor (it holds its position) or lets it turn freely. Needs FirmataStepperConfig.enable_pin
function firmata_stepper_enable(_board, _stepper, _on)
{
    var _e = __firmata_stepper_check(_board, _stepper);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x62, [0x04, _stepper, _on ? 1 : 0]);
}

/// @desc Asks where the stepper is
/// @param {struct.FirmataBoard} _board
/// @param {real} _stepper
/// @param {function} _callback function(FirmataResult): value = the position
function firmata_stepper_get_position(_board, _stepper, _callback)
{
    var _r = new FirmataResult(_board, "stepper_position");
    _r.device = _stepper;
    var _e = __firmata_stepper_check(_board, _stepper);
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x62, [0x06, _stepper]);
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    return _board.__expect(_r, _callback, _stepper, _board.options.reply_timeout_ms);
}

/// @ignore Ready, with a group number from 0 to 4
function __firmata_group_check(_board, _group)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok || __firmata_is_int(_group, 0, 4)) return _e;
    return __firmata_fail(FirmataError.InvalidArgument, "a stepper group is number 0 to 4");
}

/// @desc Makes a group of steppers that move together and arrive at the same time (no acceleration)
/// @param {struct.FirmataBoard} _board
/// @param {real} _group a number you choose, 0 to 4
/// @param {array<real>} _steppers 2 to 10 stepper numbers, already configured
function firmata_stepper_group_config(_board, _group, _steppers)
{
    var _e = __firmata_group_check(_board, _group);
    if (_e != FirmataError.Ok) return _e;
    var _ok = is_array(_steppers) && __firmata_is_int(array_length(_steppers), 2, 10);
    for (var _i = 0; _ok && _i < array_length(_steppers); _i++) _ok = __firmata_is_int(_steppers[_i], 0, 9);
    if (!_ok) return __firmata_fail(FirmataError.InvalidArgument, "a group has 2 to 10 steppers (0 to 9)");
    return _board.__send_sysex(0x62, array_concat([0x20, _group], _steppers));
}

/// @desc Moves a group to positions, one per stepper in the group's order
/// @param {struct.FirmataBoard} _board
/// @param {real} _group
/// @param {array<real>} _positions
/// @param {function} [_callback] function(FirmataResult) when all of them are there
function firmata_stepper_group_move_to(_board, _group, _positions, _callback = undefined)
{
    var _r = new FirmataResult(_board, "stepper_group");
    _r.device = _group;
    var _e = __firmata_group_check(_board, _group);
    if (_e == FirmataError.Ok)
    {
        var _m = [0x21, _group], _ok = is_array(_positions) && __firmata_is_int(array_length(_positions), 2, 10);
        for (var _i = 0; _ok && _i < array_length(_positions); _i++)
        {
            _ok = __firmata_is_int(_positions[_i], -268435455, 268435455);
            if (_ok) _m = array_concat(_m, __firmata_encode_i32(_positions[_i]));
        }
        _e = _ok ? _board.__send_sysex(0x62, _m) : __firmata_fail(FirmataError.InvalidArgument, "a group moves to 2 to 10 whole positions");
    }
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    var _old = _board.__take("stepper_group", _group);
    if (!is_undefined(_old)) _board.__abort(_old, FirmataError.Cancelled, "a newer move replaced it");
    return _board.__expect(_r, _callback, _group, -1);
}

/// @desc Stops a group at once. The move's callback gets Cancelled
function firmata_stepper_group_stop(_board, _group)
{
    var _e = __firmata_group_check(_board, _group);
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x62, [0x23, _group]);
    if (_e != FirmataError.Ok) return _e;
    var _old = _board.__take("stepper_group", _group); // the protocol promises no answer to a group stop
    if (!is_undefined(_old)) _board.__abort(_old, FirmataError.Cancelled, "the group was stopped");
    return FirmataError.Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// Rotary encoders (ConfigurableFirmata)
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore Ready, with an encoder number from 0 to 4
function __firmata_encoder_check(_board, _encoder)
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok || __firmata_is_int(_encoder, 0, 4)) return _e;
    return __firmata_fail(FirmataError.InvalidArgument, "an encoder is number 0 to 4");
}

/// @desc Attaches a rotary encoder
/// @param {struct.FirmataBoard} _board
/// @param {real} _encoder a number you choose, 0 to 4
/// @param {real} _pin_a interrupt pins work best (2 and 3 on an Uno)
/// @param {real} _pin_b
/// @param {function} [_callback] function(FirmataResult): value = the position, every time it changes
function firmata_encoder_attach(_board, _encoder, _pin_a, _pin_b, _callback = undefined)
{
    var _e = __firmata_encoder_check(_board, _encoder);
    if (_e == FirmataError.Ok) _e = __firmata_check(_board, _pin_a, FirmataPinMode.Encoder);
    if (_e == FirmataError.Ok) _e = __firmata_check(_board, _pin_b, FirmataPinMode.Encoder);
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x61, [0x00, _encoder, _pin_a, _pin_b]);
    if (_e != FirmataError.Ok) return _e;
    _board.__set_local_mode(_pin_a, FirmataPinMode.Encoder);
    _board.__set_local_mode(_pin_b, FirmataPinMode.Encoder);
    while (array_length(_board.__encoders) <= _encoder) array_push(_board.__encoders, undefined);
    _board.__encoders[_encoder] = { callback: _callback, position: 0 };
    return is_undefined(_callback) ? FirmataError.Ok : _board.__send_sysex(0x61, [0x04, 1]); // automatic reports on
}

/// @desc Asks for an encoder's position once
/// @param {struct.FirmataBoard} _board
/// @param {real} _encoder
/// @param {function} _callback function(FirmataResult): value = the position
function firmata_encoder_get_position(_board, _encoder, _callback)
{
    var _r = new FirmataResult(_board, "encoder");
    _r.device = _encoder;
    var _e = __firmata_encoder_check(_board, _encoder);
    if (_e == FirmataError.Ok) _e = _board.__send_sysex(0x61, [0x01, _encoder]);
    if (_e != FirmataError.Ok) return __firmata_refuse(_callback, _r, _e);
    return _board.__expect(_r, _callback, _encoder, _board.options.reply_timeout_ms);
}

/// @desc Makes the encoder's position 0
function firmata_encoder_zero(_board, _encoder)
{
    var _e = __firmata_encoder_check(_board, _encoder);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x61, [0x03, _encoder]);
}

/// @desc Detaches an encoder
function firmata_encoder_detach(_board, _encoder)
{
    var _e = __firmata_encoder_check(_board, _encoder);
    if (_e != FirmataError.Ok) return _e;
    if (_encoder < array_length(_board.__encoders)) _board.__encoders[_encoder] = undefined;
    return _board.__send_sysex(0x61, [0x05, _encoder]);
}

// ---------------------------------------------------------------------------------------------------------------------
// Strings and your own messages
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Sends a string to the sketch (up to 31 bytes with the stock buffer). StandardFirmata ignores it; your own sketch
///       gets it in the callback attached to STRING_DATA. Strings from the board arrive as Text events.
function firmata_send_string(_board, _text)
{
    var _e = __firmata_check(_board);
    return _e != FirmataError.Ok ? _e : _board.__send_sysex(0x71, firmata_encode_pairs(__firmata_to_bytes(string(_text))));
}

/// @desc Sends a sysex message: for your own sketch's commands, or Firmata features GMFirmata has no function for
/// @param {struct.FirmataBoard} _board
/// @param {real} _command its id. 0x01 to 0x0F are free for your own
/// @param {array<real>} [_data] 7-bit bytes (0 to 127): pack bigger ones with firmata_encode_pairs / firmata_encode_packed
function firmata_send_sysex(_board, _command, _data = [])
{
    var _e = __firmata_check(_board);
    if (_e != FirmataError.Ok) return _e;
    var _ok = __firmata_is_int(_command, 0, 127) && is_array(_data);
    for (var _i = 0; _ok && _i < array_length(_data); _i++) _ok = __firmata_is_int(_data[_i], 0, 127);
    if (!_ok) return __firmata_fail(FirmataError.InvalidArgument, "a sysex id and its data are 0 to 127");
    return _board.__send_sysex(_command, _data);
}

/// @desc Gets every sysex message with one id; they no longer reach the board's callback or GMFirmata's own code (the
///       handshake's answers 0x79, 0x6C and 0x6A cannot be taken)
/// @param {struct.FirmataBoard} _board
/// @param {real} _command
/// @param {function} _callback function(FirmataEvent): command, data. undefined removes it
function firmata_on_sysex(_board, _command, _callback)
{
    if (!__firmata_is_board(_board)) return __firmata_fail(FirmataError.InvalidBoard, "not a Firmata board");
    if (!__firmata_is_int(_command, 0, 127)) return __firmata_fail(FirmataError.InvalidArgument, "a sysex id is 0 to 127");
    var _h = _board.__sysex_handlers;
    for (var _i = array_length(_h) - 1; _i >= 0; _i--) if (_h[_i].command == _command) array_delete(_h, _i, 1);
    if (!is_undefined(_callback)) array_push(_h, { command: _command, callback: _callback });
    return FirmataError.Ok;
}

/// @desc Bytes (0 to 255) -> Firmata's usual form: two 7-bit bytes each, the low 7 bits first
/// @param {array<real>} _bytes
/// @returns {array<real>}
function firmata_encode_pairs(_bytes)
{
    var _n = array_length(_bytes), _out = array_create(_n * 2);
    for (var _i = 0; _i < _n; _i++)
    {
        _out[_i * 2] = _bytes[_i] mod 128;
        _out[_i * 2 + 1] = (_bytes[_i] div 128) mod 128;
    }
    return _out;
}

/// @desc The reverse of firmata_encode_pairs, from _offset to the end. Each value can be up to 14 bits
function firmata_decode_pairs(_data, _offset = 0)
{
    var _out = [];
    for (var _i = _offset; _i + 1 < array_length(_data); _i += 2) array_push(_out, _data[_i] + _data[_i + 1] * 128);
    return _out;
}

/// @desc Bytes -> Firmata's dense form (OneWire): the bits in a row, cut into 7-bit bytes (7 bytes become 8)
function firmata_encode_packed(_bytes)
{
    var _out = [], _bits = 0, _have = 0;
    for (var _i = 0; _i < array_length(_bytes); _i++)
    {
        _bits |= _bytes[_i] << _have;
        _have += 8;
        while (_have >= 7)
        {
            array_push(_out, real(_bits & 0x7F));
            _bits = _bits >> 7;
            _have -= 7;
        }
    }
    if (_have > 0) array_push(_out, real(_bits & 0x7F));
    return _out;
}

/// @desc The reverse of firmata_encode_packed, from _offset to the end
function firmata_decode_packed(_data, _offset = 0)
{
    var _out = [], _bits = 0, _have = 0;
    for (var _i = _offset; _i < array_length(_data); _i++)
    {
        _bits |= _data[_i] << _have;
        _have += 7;
        if (_have < 8) continue;
        array_push(_out, real(_bits & 0xFF));
        _bits = _bits >> 8;
        _have -= 8;
    }
    return _out;
}

// ---------------------------------------------------------------------------------------------------------------------
// Internal encodings
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore An unsigned number from _count 7-bit bytes, low first (no shifts: browsers shift only 32 bits)
function __firmata_number(_data, _offset, _count)
{
    var _v = 0;
    for (var _i = _count - 1; _i >= 0; _i--) _v = _v * 128 + _data[_offset + _i];
    return _v;
}

/// @ignore AccelStepper's 32-bit number: 5 bytes, the size in the low 31 bits and the sign in bit 31 (not two's complement)
function __firmata_encode_i32(_value)
{
    var _v = abs(_value), _out = array_create(5);
    for (var _i = 0; _i < 5; _i++) { _out[_i] = _v mod 128; _v = _v div 128; }
    if (_value < 0) _out[4] |= 0x08;
    return _out;
}

/// @ignore
function __firmata_decode_i32(_data, _offset)
{
    var _v = __firmata_number(_data, _offset, 4) + (_data[_offset + 4] mod 8) * 268435456;
    return (_data[_offset + 4] & 0x08) ? -_v : _v;
}

/// @ignore AccelStepper's decimal float in 4 bytes: 23-bit number, 4-bit power of ten (+11), sign in bit 27
function __firmata_encode_float(_value)
{
    var _v = abs(_value), _e = -11;
    while (_e < 4 && _v * power(10, -_e) > 8388607) _e++;
    var _n = min(8388607, round(_v * power(10, -_e)));
    while (_n > 0 && _n mod 10 == 0 && _e < 4) { _n = _n div 10; _e++; }
    return [_n & 0x7F, (_n >> 7) & 0x7F, (_n >> 14) & 0x7F, ((_n >> 21) & 0x03) | ((_e + 11) << 2) | (_value < 0 ? 0x40 : 0)];
}

/// @ignore
function __firmata_decode_float(_data, _offset)
{
    var _d = _data[_offset + 3], _n = __firmata_number(_data, _offset, 3) + (_d mod 4) * 2097152;
    return _n * power(10, (_d div 4) mod 16 - 11) * ((_d & 0x40) ? -1 : 1);
}

/// @ignore An array of bytes, a string (its UTF-8 bytes) or a whole buffer -> an array of bytes; undefined when it is none
function __firmata_to_bytes(_data)
{
    if (is_array(_data))
    {
        for (var _i = 0; _i < array_length(_data); _i++) if (!__firmata_is_int(_data[_i], 0, 255)) return undefined;
        return _data;
    }
    var _out = [];
    if (is_string(_data))
    {
        var _n = string_byte_length(_data), _b = buffer_create(_n + 1, buffer_fixed, 1);
        buffer_write(_b, buffer_string, _data);
        buffer_seek(_b, buffer_seek_start, 0);
        repeat (_n) array_push(_out, buffer_read(_b, buffer_u8));
        buffer_delete(_b);
        return _out;
    }
    if (is_undefined(_data) || is_struct(_data) || !buffer_exists(_data)) return undefined;
    var _was = buffer_tell(_data);
    buffer_seek(_data, buffer_seek_start, 0);
    repeat (buffer_get_size(_data)) array_push(_out, buffer_read(_data, buffer_u8));
    buffer_seek(_data, buffer_seek_start, _was);
    return _out;
}

/// @ignore UTF-8 bytes -> string
function __firmata_bytes_to_string(_bytes)
{
    var _n = array_length(_bytes), _b = buffer_create(_n + 1, buffer_fixed, 1);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_u8, _bytes[_i] & 0xFF);
    buffer_write(_b, buffer_u8, 0);
    buffer_seek(_b, buffer_seek_start, 0);
    var _s = buffer_read(_b, buffer_string);
    buffer_delete(_b);
    return _s;
}
