// A simulated Arduino Uno running Firmata, in GML: build and test a game without the hardware.
//
//   sim = firmata_sim_create();
//   board = firmata_open(firmata_transport_sim(sim), on_board_event);
//   firmata_sim_set_analog(sim, 0, mouse_x / room_width * 1023);   // turn the "potentiometer" on A0
//   if (firmata_sim_get_output(sim, 13) == 1) ...                  // is the "LED" on?
//
// It follows what the real sketches do: StandardFirmata (pins, PWM, servos, I2C) plus ConfigurableFirmata's OneWire,
// AccelStepper and encoders, with their 64-byte message buffer and their quirks. GMFirmata_sim_serial puts it behind a
// real serial port. Optional: a game that ships without a simulator can leave this script out.

/// @desc A simulated board. Change name, boot_ms or silent before opening it.
function FirmataSim() constructor
{
    name = "StandardFirmata.sim";
    boot_ms = 0;            // how long it takes to start after the port opens (a real Uno: about 1500)
    silent = false;         // true: never answers, like a board without Firmata
    protocol_minor = 5;     // 2.5, like StandardFirmata. Below 5 it has no "set one digital pin" message
    max_sysex = 64;

    __link = undefined;     // set by firmata_transport_sim
    __output = undefined;   // function(array of bytes): where the board's bytes go
    __out = [];
    __sysex = undefined;    // the message arriving
    __cmd = 0;
    __args = [];
    __booted = false;
    __boot_at = 0;
    __last_sample = 0;
    __last_time = current_time;
    __i2c = {};             // address -> registers
    __onewire = [];         // { pin, rom, respond, alarm }
    __log = [];             // strings received

    pins = [];
    for (var _i = 0; _i < 20; _i++)
        array_push(pins, { mode: 1, out: 0, drive: -1, pullup: false, report_analog: false, level: 0, servo_min: 544, servo_max: 2400 });

    /// Everything a reset clears. What is wired to the board stays.
    static __reset = function()
    {
        sampling_ms = 19;
        __port_report = [false, false, false];
        __port_last = [0, 0, 0];
        __queries = [];
        __i2c_on = false;
        __steppers = {};
        __groups = {};
        __encoders = {};
        __encoder_report = false;
        for (var _i = 0; _i < array_length(pins); _i++)
        {
            pins[_i].mode = _i >= 14 ? 2 : 1;
            pins[_i].out = 0;
            pins[_i].pullup = false;
            pins[_i].report_analog = false;
        }
    }
    __reset();

    static __is_pwm = function(_pin) { return _pin == 3 || _pin == 5 || _pin == 6 || _pin == 9 || _pin == 10 || _pin == 11; }

    // --- link ---

    /// The port opened: an Uno restarts
    static __connect = function(_output)
    {
        __output = _output;
        __power_on();
        var _tickers = global.__firmata.tickers;
        for (var _i = 0; _i < array_length(_tickers); _i++) if (method_get_self(_tickers[_i]) == self) return;
        array_push(_tickers, method(self, __tick));
        __firmata_wake();
    }

    static __disconnect = function()
    {
        __output = undefined;
        var _tickers = global.__firmata.tickers;
        for (var _i = array_length(_tickers) - 1; _i >= 0; _i--) if (method_get_self(_tickers[_i]) == self) array_delete(_tickers, _i, 1);
    }

    static __power_on = function()
    {
        __reset();
        __out = [];
        __sysex = undefined;
        __cmd = 0;
        __booted = false;
        __boot_at = current_time + boot_ms;
    }

    static __send = function(_bytes)
    {
        __out = array_concat(__out, _bytes);
    }

    static __send_sysex = function(_bytes)
    {
        __send(array_concat([0xF0], _bytes, [0xF7]));
    }

    static __send_firmware = function()
    {
        __send_sysex(array_concat([0x79, 2, protocol_minor], firmata_encode_pairs(__firmata_to_bytes(name))));
    }

    static __tick = function()
    {
        if (is_undefined(__output)) return;
        var _now = current_time, _dt = (_now - __last_time) / 1000;
        __last_time = _now;
        if (!__booted)
        {
            if (_now < __boot_at) return;
            __booted = true;
            if (!silent)
            {
                __send([0xF9, 2, protocol_minor]);
                __send_firmware();
            }
        }
        for (var _port = 0; _port < 3; _port++)
        {
            if (!__port_report[_port]) continue;
            var _mask = __port_value(_port);
            if (_mask != __port_last[_port]) __send_port(_port, _mask);
        }
        __step_motors(_dt);
        if (_now - __last_sample >= sampling_ms)
        {
            __last_sample = _now;
            for (var _c = 0; _c < 6; _c++) if (pins[14 + _c].report_analog && pins[14 + _c].mode == 2) __send_analog(_c);
            for (var _i = 0; _i < array_length(__queries); _i++) __i2c_reply(__queries[_i]);
            if (__encoder_report) __send_encoders(variable_struct_get_names(__encoders));
        }
        if (array_length(__out) == 0) return;
        var _bytes = __out;
        __out = [];
        __output(_bytes);
    }

    // --- receiving: the same rules as Firmata's parser ---

    static __receive = function(_bytes)
    {
        if (!__booted || silent) return; // still in the bootloader: the bytes are lost
        for (var _i = 0; _i < array_length(_bytes); _i++) __parse(_bytes[_i]);
    }

    static __parse = function(_b)
    {
        if (!is_undefined(__sysex))
        {
            if (_b == 0xF7)
            {
                var _m = __sysex;
                __sysex = undefined;
                if (array_length(_m) > 0 && array_length(_m) <= max_sysex) __on_sysex(_m); // a longer one is lost
            }
            else array_push(__sysex, _b);
            return;
        }
        if (__cmd != 0 && _b < 0x80)
        {
            array_push(__args, _b);
            var _high = __cmd & 0xF0;
            if (array_length(__args) < ((_high == 0xC0 || _high == 0xD0) ? 1 : 2)) return;
            var _c = __cmd;
            __cmd = 0;
            __on_command(_c, __args);
            return;
        }
        __cmd = 0;
        __args = [];
        if (_b == 0xF0) __sysex = [];
        else if (_b == 0xFF) __reset();
        else if (_b == 0xF9) __send([0xF9, 2, protocol_minor]);
        else if ((_b >= 0x80 && _b < 0xF0 && ((_b & 0xF0) == 0xE0 || (_b & 0xF0) == 0x90 || (_b & 0xF0) == 0xC0 || (_b & 0xF0) == 0xD0)) || _b == 0xF4 || _b == 0xF5) __cmd = _b;
    }

    static __on_command = function(_c, _a)
    {
        if (_c == 0xF4) { __set_mode(_a[0], _a[1]); return; }
        if (_c == 0xF5)
        {
            if (protocol_minor >= 5 && _a[0] < 20 && pins[_a[0]].mode == 1) pins[_a[0]].out = _a[1];
            return;
        }
        var _low = _c & 0x0F;
        switch (_c & 0xF0)
        {
            case 0xE0: __write_value(_low, _a[0] + _a[1] * 128); break;
            case 0x90:
                var _mask = _a[0] | (_a[1] << 7);
                for (var _i = 0; _i < 8 && _low * 8 + _i < 20; _i++)
                {
                    var _p = pins[_low * 8 + _i], _v = (_mask >> _i) & 1;
                    if (_p.mode == 1) _p.out = _v;
                    else if (_p.mode == 0 && _v) _p.pullup = true; // writing 1 to an input turns its pull-up on
                }
                break;
            case 0xC0:
                if (_low >= 6) break;
                pins[14 + _low].report_analog = _a[0] != 0;
                if (_a[0] != 0) __send_analog(_low);
                break;
            case 0xD0:
                if (_low >= 3) break;
                __port_report[_low] = _a[0] != 0;
                if (_a[0] != 0) __send_port(_low, __port_value(_low));
                break;
        }
    }

    static __set_mode = function(_pin, _mode)
    {
        if (_pin >= 20) return;
        var _p = pins[_pin];
        if (_pin >= 14)
        {
            _p.report_analog = _mode == 2;
            if (_mode == 2) __send_analog(_pin - 14);
        }
        _p.pullup = _mode == 11;
        _p.out = 0;
        if (array_get_index([0, 1, 2, 3, 4, 6, 7, 8, 9, 11], _mode) < 0 || (_mode == 3 && !__is_pwm(_pin)) || (_mode == 2 && _pin < 14))
        {
            __send_text("Unknown pin mode");
            return;
        }
        _p.mode = _mode;
    }

    static __write_value = function(_pin, _value)
    {
        if (_pin < 20 && (pins[_pin].mode == 3 || pins[_pin].mode == 4)) pins[_pin].out = _value;
    }

    static __read_digital = function(_pin)
    {
        var _p = pins[_pin];
        if (_p.mode != 0 && _p.mode != 11) return 0; // a port report shows outputs as 0
        return _p.drive >= 0 ? _p.drive : (_p.pullup ? 1 : 0);
    }

    static __port_value = function(_port)
    {
        var _mask = 0;
        for (var _i = 0; _i < 8 && _port * 8 + _i < 20; _i++) _mask |= __read_digital(_port * 8 + _i) << _i;
        return _mask;
    }

    static __send_port = function(_port, _mask)
    {
        __port_last[_port] = _mask;
        __send([0x90 | _port, _mask & 0x7F, _mask >> 7]);
    }

    static __send_analog = function(_channel)
    {
        var _v = pins[14 + _channel].level;
        __send([0xE0 | _channel, _v & 0x7F, _v >> 7]);
    }

    static __send_text = function(_text)
    {
        __send_sysex(array_concat([0x71], firmata_encode_pairs(__firmata_to_bytes(_text))));
    }

    // --- sysex ---

    static __on_sysex = function(_m)
    {
        var _n = array_length(_m);
        switch (_m[0])
        {
            case 0x79: __send_firmware(); break;
            case 0x6B:
                var _caps = [0x6C];
                for (var _pin = 0; _pin < 20; _pin++)
                {
                    if (_pin > 1) // 0 and 1 are the serial line
                    {
                        array_push(_caps, 0, 1, 11, 1, 1, 1);
                        if (_pin >= 14) array_push(_caps, 2, 10);
                        if (__is_pwm(_pin)) array_push(_caps, 3, 8);
                        array_push(_caps, 4, 14);
                        if (_pin >= 18) array_push(_caps, 6, 1);
                        array_push(_caps, 7, 1, 8, 21, 9, 28);
                    }
                    array_push(_caps, 0x7F);
                }
                __send_sysex(_caps);
                break;
            case 0x69:
                var _map = [0x6A];
                for (var _pin = 0; _pin < 20; _pin++) array_push(_map, _pin >= 14 ? _pin - 14 : 0x7F);
                __send_sysex(_map);
                break;
            case 0x6D:
                if (_n < 2 || _m[1] >= 20) break;
                var _p = pins[_m[1]], _state = _p.mode == 11 ? 1 : ((_p.mode == 0 && _p.pullup) ? 1 : _p.out);
                var _r = [0x6E, _m[1], _p.mode, _state & 0x7F];
                if (_state >= 128) array_push(_r, (_state >> 7) & 0x7F);
                __send_sysex(_r);
                break;
            case 0x6F: if (_n >= 3) __write_value(_m[1], __firmata_number(_m, 2, _n - 2)); break;
            case 0x7A: if (_n >= 3) sampling_ms = max(1, _m[1] + _m[2] * 128); break;
            case 0x70:
                if (_n < 6 || _m[1] >= 20) break;
                pins[_m[1]].mode = 4;
                pins[_m[1]].servo_min = _m[2] + _m[3] * 128;
                pins[_m[1]].servo_max = _m[4] + _m[5] * 128;
                break;
            case 0x71: array_push(__log, __firmata_bytes_to_string(firmata_decode_pairs(_m, 1))); break;
            case 0x78: __i2c_on = true; pins[18].mode = 6; pins[19].mode = 6; break;
            case 0x76: __on_i2c(_m); break;
            case 0x73: __on_onewire(_m); break;
            case 0x62: __on_stepper(_m); break;
            case 0x61: __on_encoder(_m); break;
            case 0x0F: __send_sysex(_m); break; // not Firmata: an echo, to test your own messages
        }
    }

    // --- I2C: devices are register files with a pointer that moves on ---

    static __on_i2c = function(_m)
    {
        var _n = array_length(_m);
        if (!__i2c_on || _n < 3) return;
        if (_m[2] & 0x20) { __send_text("10-bit addressing not supported"); return; }
        var _address = _m[1], _mode = _m[2] & 0x18;
        if (_mode == 0x18)
        {
            // As StandardFirmata does it: the first read of that address, or the very first when there is none
            var _at = 0;
            for (var _i = array_length(__queries) - 1; _i >= 0; _i--) if (__queries[_i].address == _address) _at = _i;
            if (array_length(__queries) > 0) array_delete(__queries, _at, 1);
            return;
        }
        if (_mode == 0)
        {
            var _data = firmata_decode_pairs(_m, 3), _d = __i2c[$ string(_address)];
            if (is_undefined(_d) || array_length(_data) == 0) return;
            _d.at = _data[0];
            for (var _i = 1; _i < array_length(_data); _i++) { _d.registers[_d.at] = _data[_i]; _d.at = (_d.at + 1) & 0xFF; }
            return;
        }
        var _v = firmata_decode_pairs(_m, 3);
        if (array_length(_v) < 1) return;
        var _q = { address: _address, reg: array_length(_v) > 1 ? _v[0] : -1, count: array_length(_v) > 1 ? _v[1] : _v[0] };
        if (_mode == 0x08) { __i2c_reply(_q); return; }
        if (array_length(__queries) >= 8) __send_text("too many queries");
        else array_push(__queries, _q);
    }

    static __i2c_reply = function(_q)
    {
        var _d = __i2c[$ string(_q.address)], _bytes = [_q.address, max(0, _q.reg)];
        if (is_undefined(_d)) __send_text("I2C: Too few bytes received");
        else
        {
            if (_q.reg >= 0) _d.at = _q.reg;
            repeat (_q.count) { array_push(_bytes, _d.registers[_d.at]); _d.at = (_d.at + 1) & 0xFF; }
        }
        __send_sysex(array_concat([0x77], firmata_encode_pairs(_bytes)));
    }

    // --- OneWire ---

    static __on_onewire = function(_m)
    {
        if (array_length(_m) < 3) return;
        var _sub = _m[1], _pin = _m[2];
        if (_sub == 0x41) { __set_mode(_pin, 7); return; }
        if (_pin >= 20 || pins[_pin].mode != 7) return;
        if (_sub == 0x40 || _sub == 0x44)
        {
            var _roms = [];
            for (var _i = 0; _i < array_length(__onewire); _i++)
                if (__onewire[_i].pin == _pin && (_sub == 0x40 || __onewire[_i].alarm)) _roms = array_concat(_roms, __onewire[_i].rom);
            __send_sysex(array_concat([0x73, _sub == 0x40 ? 0x42 : 0x45, _pin], firmata_encode_packed(_roms)));
            return;
        }
        var _b = firmata_decode_packed(_m, 3), _at = 0, _device = undefined, _count = 0, _id = [0, 0], _write = [];
        if (_sub & 0x04)
        {
            for (var _i = 0; _i < array_length(__onewire); _i++)
            {
                var _same = __onewire[_i].pin == _pin;
                for (var _k = 0; _k < 8 && _same; _k++) _same = __onewire[_i].rom[_k] == _b[_k];
                if (_same) _device = __onewire[_i];
            }
            _at = 8;
        }
        else for (var _i = array_length(__onewire) - 1; _i >= 0; _i--) if (__onewire[_i].pin == _pin) _device = __onewire[_i];
        if (_sub & 0x08) { _count = _b[_at] | (_b[_at + 1] << 8); _id = [_b[_at + 2], _b[_at + 3]]; _at += 4; }
        if (_sub & 0x10) _at += 4; // the delay: nothing to wait for here
        if (_sub & 0x20) array_copy(_write, 0, _b, _at, array_length(_b) - _at);
        var _read = is_undefined(_device) ? [] : _device.respond(_write, _count);
        if (_count == 0) return;
        while (array_length(_read) < _count) array_push(_read, 0xFF); // nobody pulls the line down: all ones
        array_resize(_read, _count);
        __send_sysex(array_concat([0x73, 0x43, _pin], firmata_encode_packed(array_concat(_id, _read))));
    }

    // --- AccelStepper (without the acceleration ramp) ---

    static __on_stepper = function(_m)
    {
        var _n = array_length(_m);
        if (_n < 3) return;
        var _key = string(_m[2]), _s = __steppers[$ _key];
        switch (_m[1])
        {
            case 0x00:
                __steppers[$ _key] = { number: _m[2], wiring: _m[3], config: _m, position: 0, target: 0, rate: 100, acceleration: 0, enabled: true, moving: false };
                var _used = max(2, _m[3] >> 4) + (_m[3] & 1);
                for (var _i = 0; _i < _used && 4 + _i < _n; _i++) if (_m[4 + _i] < 20) pins[_m[4 + _i]].mode = 8;
                return;
            case 0x20:
                var _members = [];
                array_copy(_members, 0, _m, 3, _n - 3);
                __groups[$ _key] = { number: _m[2], members: _members, moving: false };
                return;
            case 0x21:
                var _g = __groups[$ _key];
                if (is_undefined(_g)) return;
                for (var _i = 0; _i < array_length(_g.members) && 3 + _i * 5 + 5 <= _n; _i++)
                {
                    var _member = __steppers[$ string(_g.members[_i])];
                    if (!is_undefined(_member)) _member.target = __firmata_decode_i32(_m, 3 + _i * 5);
                }
                _g.moving = true;
                return;
            case 0x23:
                var _stop = __groups[$ _key];
                if (is_undefined(_stop)) return;
                for (var _i = 0; _i < array_length(_stop.members); _i++)
                {
                    var _one = __steppers[$ string(_stop.members[_i])];
                    if (!is_undefined(_one)) _one.target = round(_one.position);
                }
                _stop.moving = false;
                return;
        }
        if (is_undefined(_s)) return;
        switch (_m[1])
        {
            case 0x01: _s.position = 0; _s.target = 0; break;
            case 0x02: _s.target = round(_s.position) + __firmata_decode_i32(_m, 3); _s.moving = true; break;
            case 0x03: _s.target = __firmata_decode_i32(_m, 3); _s.moving = true; break;
            case 0x04: _s.enabled = _m[3] != 0; break;
            case 0x05: _s.target = round(_s.position); _s.moving = true; break;
            case 0x06: __send_sysex(array_concat([0x62, 0x06, _s.number], __firmata_encode_i32(round(_s.position)))); break;
            case 0x08: _s.acceleration = __firmata_decode_float(_m, 3); break;
            case 0x09: _s.rate = __firmata_decode_float(_m, 3); break;
        }
    }

    static __step_motors = function(_dt)
    {
        var _names = variable_struct_get_names(__steppers);
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            var _s = __steppers[$ _names[_i]], _far = _s.target - _s.position;
            _s.position += clamp(_far, -_s.rate * _dt, _s.rate * _dt);
            if (!_s.moving || _s.position != _s.target) continue;
            _s.moving = false;
            __send_sysex(array_concat([0x62, 0x0A, _s.number], __firmata_encode_i32(_s.position)));
        }
        _names = variable_struct_get_names(__groups);
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            var _g = __groups[$ _names[_i]], _there = _g.moving;
            for (var _k = 0; _k < array_length(_g.members) && _there; _k++)
            {
                var _member = __steppers[$ string(_g.members[_k])];
                _there = is_undefined(_member) || _member.position == _member.target;
            }
            if (!_there) continue;
            _g.moving = false;
            __send_sysex([0x62, 0x24, _g.number]);
        }
    }

    // --- encoders ---

    static __on_encoder = function(_m)
    {
        var _n = array_length(_m), _key = _n > 2 ? string(_m[2]) : "";
        switch (_n > 1 ? _m[1] : -1)
        {
            case 0x00:
                if (_n < 5) break;
                __encoders[$ _key] = { number: _m[2], position: 0 };
                pins[_m[3]].mode = 9;
                pins[_m[4]].mode = 9;
                break;
            case 0x01: __send_encoders([_key]); break;
            case 0x02: __send_encoders(variable_struct_get_names(__encoders)); break;
            case 0x03: if (variable_struct_exists(__encoders, _key)) __encoders[$ _key].position = 0; break;
            case 0x04: __encoder_report = _n > 2 && _m[2] != 0; break;
            case 0x05: if (variable_struct_exists(__encoders, _key)) variable_struct_remove(__encoders, _key); break;
        }
    }

    static __send_encoders = function(_keys)
    {
        var _out = [0x61];
        for (var _i = 0; _i < array_length(_keys); _i++)
        {
            var _e = __encoders[$ _keys[_i]];
            if (is_undefined(_e)) continue;
            var _v = abs(_e.position);
            array_push(_out, _e.number | (_e.position < 0 ? 0x40 : 0), _v & 0x7F, (_v >> 7) & 0x7F, (_v >> 14) & 0x7F, (_v >> 21) & 0x7F);
        }
        if (array_length(_out) > 1) __send_sysex(_out);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Functions
// ---------------------------------------------------------------------------------------------------------------------

/// @desc Makes a simulated Uno: 20 pins, PWM on 3 5 6 9 10 11, A0 to A5 on pins 14 to 19, I2C on 18 and 19
/// @returns {struct.FirmataSim}
function firmata_sim_create()
{
    return new FirmataSim();
}

/// @desc A transport straight to a simulated board, inside the game: works on every platform
/// @param {struct.FirmataSim} _sim
function firmata_transport_sim(_sim)
{
    return {
        name: "simulated board", sim: _sim, link: undefined, rx: undefined,
        start: function(_link)
        {
            link = _link;
            rx = buffer_create(256, buffer_grow, 1);
            sim.__link = _link; // firmata_sim_unplug
            sim.__connect(method(self, function(_bytes)
            {
                buffer_seek(rx, buffer_seek_start, 0);
                for (var _i = 0; _i < array_length(_bytes); _i++) buffer_write(rx, buffer_u8, _bytes[_i]);
                link.received(rx, array_length(_bytes));
            }));
            _link.opened();
        },
        write: function(_buffer, _size)
        {
            var _bytes = array_create(_size);
            buffer_seek(_buffer, buffer_seek_start, 0);
            for (var _i = 0; _i < _size; _i++) _bytes[_i] = buffer_read(_buffer, buffer_u8);
            sim.__receive(_bytes);
            return _size;
        },
        stop: function()
        {
            sim.__disconnect();
            sim.__link = undefined;
            if (!is_undefined(rx)) buffer_delete(rx);
            rx = undefined;
        }
    };
}

/// @desc Connects something to a digital pin: 0 (GND), 1 (5 V), or -1 = nothing (0, or 1 with the pull-up on)
function firmata_sim_set_digital(_sim, _pin, _level)
{
    _sim.pins[_pin].drive = _level;
}

/// @desc Sets the voltage on an analog input
/// @param {struct.FirmataSim} _sim
/// @param {real} _channel 0 = A0
/// @param {real} _value 0 to 1023
function firmata_sim_set_analog(_sim, _channel, _value)
{
    _sim.pins[14 + _channel].level = clamp(round(_value), 0, 1023);
}

/// @desc What the board puts on a pin: 0 / 1 for an output, the PWM value, or a servo's angle (or microseconds)
function firmata_sim_get_output(_sim, _pin)
{
    return _sim.pins[_pin].out;
}

/// @desc The mode the board has the pin in
/// @returns {enum.FirmataPinMode}
function firmata_sim_get_mode(_sim, _pin)
{
    return _sim.pins[_pin].mode;
}

/// @desc Puts an I2C device with 256 registers on the board and returns them: change the array to change what it answers
/// @returns {array<real>}
function firmata_sim_add_i2c(_sim, _address)
{
    var _registers = array_create(256, 0);
    _sim.__i2c[$ string(_address)] = { registers: _registers, at: 0 };
    return _registers;
}

/// @desc Puts a DS18B20 thermometer on a OneWire pin. Returns a struct: celsius (change it), rom (its address), alarm
function firmata_sim_add_ds18b20(_sim, _pin, _celsius)
{
    var _n = array_length(_sim.__onewire) + 1;
    var _rom = [0x28, 0xFF, 0x64, 0x1E, 0x0F, _n, 0x80];
    array_push(_rom, firmata_onewire_crc8(_rom, 7));
    var _device = {
        pin: _pin, rom: _rom, alarm: false, celsius: _celsius, converted: 85, // what a real one shows before the first conversion
        respond: function(_write, _count)
        {
            var _out = [];
            for (var _i = 0; _i < array_length(_write); _i++)
            {
                if (_write[_i] == 0x44) converted = celsius;
                if (_write[_i] != 0xBE) continue;
                var _t = round(converted * 16) & 0xFFFF;
                _out = [_t & 0xFF, _t >> 8, 0x4B, 0x46, 0x7F, 0xFF, 0x0C, 0x10];
                array_push(_out, firmata_onewire_crc8(_out, 8));
            }
            return _out;
        }
    };
    array_push(_sim.__onewire, _device);
    return _device;
}

/// @desc Where a simulated stepper is, or undefined when it was not configured
function firmata_sim_get_stepper(_sim, _stepper)
{
    var _s = _sim.__steppers[$ string(_stepper)];
    return is_undefined(_s) ? undefined : _s.position;
}

/// @desc Turns a simulated encoder by some steps
function firmata_sim_turn_encoder(_sim, _encoder, _steps)
{
    var _e = _sim.__encoders[$ string(_encoder)];
    if (!is_undefined(_e)) _e.position += _steps;
}

/// @desc The board sends a string
function firmata_sim_send_string(_sim, _text)
{
    _sim.__send_text(_text);
}

/// @desc Presses the board's reset button
function firmata_sim_restart(_sim)
{
    _sim.__power_on();
}

/// @desc Pulls the cable out (only for firmata_transport_sim)
function firmata_sim_unplug(_sim)
{
    if (!is_undefined(_sim.__link)) _sim.__link.closed("unplugged");
}
