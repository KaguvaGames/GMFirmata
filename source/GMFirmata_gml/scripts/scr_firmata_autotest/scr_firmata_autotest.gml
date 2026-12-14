// GMFirmata unattended autotest (GMFIRMATA_AUTOTEST=1, the argument -firmata_autotest, or ?firmata_autotest=1 in a browser).
//
// "wire":       the exact bytes of every message, against the protocol's documents (no board involved)
// "in-game":    every feature against the simulated board
// "serial":     the same over a real serial port, with the simulated board behind the other end: the com0com pair
//               COM40 / COM41 on Windows (or GMFIRMATA_SERIAL_PAIR="COM5,COM6"), a virtual port on macOS / Linux / browsers,
//               and the test page's Web Serial pair in browsers
// "TCP":        the same through a TCP server on this computer (not in browsers)
// "failures":   no port, no answer, noise, unplugged cables, old firmware
// "hardware":   GMFIRMATA_PORT="COM3" (or GMFIRMATA_PORT=auto): a real Arduino with StandardFirmata, nothing wired to it.
//               GMFIRMATA_PORT=sim rehearses it on the simulated board
// Then it visits every demo room, saves a screenshot of each and quits.
// Output: gmfirmata_autotest_log.txt in the save folder ("done pass=N fail=M" last) + gmfirmata_autotest_*.png

function at_web() { return os_browser != browser_not_a_browser; }

function at_log(_line)
{
    show_debug_message("[GMFirmata autotest] " + _line);
    var _f = file_text_open_append("gmfirmata_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
}

function at_check(_name, _ok, _detail = "")
{
    if (_ok) global.at.pass++; else global.at.fail++;
    at_log((_ok ? "PASS " : "FAIL ") + global.at.suite + ": " + _name + (_detail != "" ? "  (" + string(_detail) + ")" : "")
        + (_ok ? "" : "  last_error='" + firmata_last_error() + "'"));
}

function at_equal(_name, _got, _want)
{
    var _g = string(_got), _w = string(_want);
    at_check(_name, _g == _w, _g == _w ? "" : "got " + _g + ", expected " + _w);
}

/// One step: run() once, then wait until until() is true (a FAIL after _ms)
function at_step(_name, _run, _until = undefined, _ms = 4000)
{
    return { name: _name, run: _run, till: _until, ms: _ms };
}

/// A wait in which nothing must happen: check() is tested at the end
function at_quiet(_name, _run, _ms, _check)
{
    return { name: _name, run: _run, till: undefined, ms: _ms, check: _check };
}

function firmata_autotest_begin()
{
    if (file_exists("gmfirmata_autotest_log.txt")) file_delete("gmfirmata_autotest_log.txt");
    exception_unhandled_handler(function(_x)
    {
        at_log("FAIL unhandled exception: " + string(_x.longMessage));
        at_log("done pass=" + string(global.at.pass) + " fail=" + string(global.at.fail + 1));
        return 1;
    });
    global.at = { pass: 0, fail: 0, suite: "", odd: "", suites: [], index: -1, steps: [], step: -1, c: undefined, started: 0, waiting: false, rooms: [rm_firmata_connect, rm_firmata_blink, rm_firmata_pot, rm_firmata_servo], room_index: -1, room_at: 0, t0: current_time };
    var _os = at_web() ? "html5" : (os_type == os_windows ? "windows" : (os_type == os_macosx ? "macos" : string(os_type)));
    at_log(firmata_get_version() + " autotest on " + _os + ", " + string(asio_get_version()));

    var _s = global.at.suites;
    var _port = at_web() ? "" : environment_get_variable("GMFIRMATA_PORT");
    if (_port != "") { array_push(_s, at_suite_hardware(_port)); return; }
    array_push(_s, at_suite_wire(), at_suite_board("in-game", new AtInGame()));
    if (at_web() || os_type != os_windows) array_push(_s, at_suite_board("virtual serial port", new AtVirtualPort()));
    var _pair = at_serial_pair();
    if (array_length(_pair) == 2) array_push(_s, at_suite_board("serial " + _pair[0] + " <-> " + _pair[1], new AtSerialPair(_pair[0], _pair[1])));
    else at_log("SKIP serial pair: none here");
    if (!at_web()) array_push(_s, at_suite_board("TCP", new AtTcp())); // browsers have no TCP
    array_push(_s, at_suite_failures());
    if (variable_global_exists("at_extra_suites")) global.at_extra_suites(_s); // tools/test_fakes: the Android adapter
}

function at_serial_pair()
{
    var _env = at_web() ? "" : environment_get_variable("GMFIRMATA_SERIAL_PAIR");
    if (_env != "") return string_split(_env, ",");
    var _list = asio_serial_list(), _found = [];
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        var _n = _list[_i].name;
        if (_n == "COM40" || _n == "COM41" || (at_web() && string_pos("web:", _n) == 1)) array_push(_found, _n);
    }
    return _found;
}

function firmata_autotest_step()
{
    var _a = global.at;
    if (_a.index < array_length(_a.suites))
    {
        if (_a.step + 1 >= array_length(_a.steps) && !_a.waiting)
        {
            _a.index++;
            if (_a.index >= array_length(_a.suites)) return;
            _a.suite = _a.suites[_a.index].name;
            _a.steps = _a.suites[_a.index].steps;
            _a.c = _a.suites[_a.index].c;
            _a.step = -1;
            at_log("-- " + _a.suite);
        }
        if (!_a.waiting)
        {
            _a.step++;
            _a.started = current_time;
            _a.waiting = true;
            if (!is_undefined(_a.steps[_a.step].run)) method(_a.c, _a.steps[_a.step].run)();
            if (is_undefined(_a.steps[_a.step].till) && !variable_struct_exists(_a.steps[_a.step], "check")) _a.waiting = false;
            return;
        }
        var _s = _a.steps[_a.step], _late = current_time - _a.started >= _s.ms;
        if (variable_struct_exists(_s, "check"))
        {
            if (!_late) return;
            at_check(_s.name, method(_a.c, _s.check)());
            _a.waiting = false;
            return;
        }
        var _ok = method(_a.c, _s.till)();
        if (!_ok && !_late) return;
        at_check(_s.name, _ok, _ok ? "" : "not after " + string(_s.ms) + " ms");
        _a.waiting = false;
        return;
    }
    // The demo rooms
    _a.suite = "demo";
    if (current_time < _a.room_at) return;
    if (_a.room_index >= 0)
    {
        var _name = room_get_name(room);
        if (!at_web()) screen_save("gmfirmata_autotest_" + _name + ".png");
        at_check(_name + " runs", firmata_is_ready(global.fd.board));
    }
    else fd_connect_sim();
    _a.room_index++;
    if (_a.room_index < array_length(_a.rooms))
    {
        room_goto(_a.rooms[_a.room_index]);
        _a.room_at = current_time + 2500;
        return;
    }
    at_check("every number the callbacks got is a plain one", _a.odd == "", _a.odd);
    at_log("done pass=" + string(_a.pass) + " fail=" + string(_a.fail) + " seconds=" + string((current_time - _a.t0) / 1000));
    _a.room_at = current_time + 1000000000;
    game_end();
}

// ---------------------------------------------------------------------------------------------------------------------
// Ways to reach a simulated board: open(callback, options) -> board, close()
// ---------------------------------------------------------------------------------------------------------------------

function AtInGame() constructor
{
    sim = firmata_sim_create();
    static open = function(_callback, _options) { return firmata_open(firmata_transport_sim(sim), _callback, _options); }
    static close = function() {}
}

function AtVirtualPort() constructor
{
    sim = firmata_sim_create();
    handle = -1;
    static open = function(_callback, _options)
    {
        handle = firmata_sim_serve_virtual(sim);
        at_check("a virtual port", handle > 0, asio_get_info(handle).name);
        return firmata_serial_open(asio_get_info(handle).name, _callback, FIRMATA_DEFAULT_BAUD, _options);
    }
    static close = function() { firmata_sim_serve_stop(sim, handle); }
}

function AtSerialPair(_mine, _theirs) constructor
{
    sim = firmata_sim_create();
    mine = _mine;
    theirs = _theirs;
    handle = -1;
    static open = function(_callback, _options)
    {
        handle = firmata_sim_serve_port(sim, theirs);
        at_check("the simulated board is on " + theirs, handle > 0, handle > 0 ? "" : asio_last_error());
        return firmata_serial_open(mine, _callback, FIRMATA_DEFAULT_BAUD, _options);
    }
    static close = function() { firmata_sim_serve_stop(sim, handle); }
}

/// The board behind a TCP server, like StandardFirmataWiFi
function AtTcp() constructor
{
    sim = firmata_sim_create();
    server = -1;
    peer = -1;
    static open = function(_callback, _options)
    {
        var _o = new AsioSocketOptions();
        _o.address = "127.0.0.1"; // this computer only
        server = asio_tcp_listen(0, _o, method(self, function(_ev)
        {
            if (_ev.type == AsioEventType.Accepted) peer = __firmata_sim_serve(sim, _ev.peer);
            else if (_ev.type == AsioEventType.Data) __firmata_sim_serve_events(sim)(_ev);
        }));
        return firmata_tcp_open("127.0.0.1", asio_get_info(server).local_port, _callback, _options);
    }
    static close = function() { firmata_sim_serve_stop(sim, peer); asio_close(server); }
}

/// Remembers a number that is not a plain real: in HTML5 a 64-bit integer times a fraction loses the fraction
function at_plain(_s, _fields)
{
    if (!at_web()) return; // elsewhere integers calculate like any other number
    for (var _i = 0; _i < array_length(_fields); _i++)
        if (variable_struct_exists(_s, _fields[_i]) && typeof(_s[$ _fields[_i]]) != "number") global.at.odd = _fields[_i] + " is " + typeof(_s[$ _fields[_i]]);
    for (var _i = 0; _i < array_length(_s.data); _i++)
        if (typeof(_s.data[_i]) != "number") global.at.odd = "data is " + typeof(_s.data[_i]);
}

/// What the steps share: events and results are kept in order
function AtContext() constructor
{
    board = undefined;
    sim = undefined;
    way = undefined;
    events = [];
    results = [];
    pin_events = [];
    n = 0;
    on_event = function(_ev) { at_plain(_ev, ["pin", "channel", "value", "command"]); array_push(events, _ev); }
    on_result = function(_r) { at_plain(_r, ["pin", "device", "reg", "value"]); array_push(results, _r); }
    on_pin = function(_ev) { at_plain(_ev, ["pin", "channel", "value"]); array_push(pin_events, _ev); }
    static count = function(_type)
    {
        var _n = 0;
        for (var _i = 0; _i < array_length(events); _i++) if (events[_i].type == _type) _n++;
        return _n;
    }
    static last = function() { return results[array_length(results) - 1]; }
    static clear = function() { events = []; results = []; pin_events = []; }
}

// ---------------------------------------------------------------------------------------------------------------------
// Every feature, over any connection
// ---------------------------------------------------------------------------------------------------------------------

function at_suite_board(_name, _way)
{
    var _c = new AtContext();
    _c.way = _way;
    _c.sim = _way.sim;
    return { name: _name, c: _c, steps: [
        at_step("Ready", function()
        {
            board = way.open(on_event, undefined);
            at_equal("the board is opening", firmata_is_ready(board), false);
            at_equal("a call before Ready", firmata_digital_write(board, 13, true), FirmataError.NotReady);
        }, function() { return firmata_is_ready(board); }, 12000),
        at_step("what the board is", function()
        {
            at_equal("one Ready event, nothing else", string(count(FirmataEventType.Ready)) + " of " + string(array_length(events)), "1 of 1");
            var _i = firmata_get_info(board);
            at_equal("firmware", _i.firmware + " " + _i.firmware_version + ", protocol " + _i.protocol, "StandardFirmata.sim 2.5, protocol 2.5");
            at_equal("20 pins, 6 analog", [_i.pin_count, _i.analog_count], [20, 6]);
            at_equal("A0, A5, A6", [firmata_analog_pin(board, 0), firmata_analog_pin(board, 5), firmata_analog_pin(board, 6)], [14, 19, -1]);
            at_check("pin 9 can PWM, 8 cannot, 0 is taken", firmata_pin_supports(board, 9, FirmataPinMode.Pwm) && !firmata_pin_supports(board, 8, FirmataPinMode.Pwm) && !firmata_pin_supports(board, 0, FirmataPinMode.Output));
            at_equal("resolutions", [firmata_pin_resolution(board, 14, FirmataPinMode.Analog), firmata_pin_resolution(board, 9, FirmataPinMode.Pwm), firmata_pin_resolution(board, 13, FirmataPinMode.Analog)], [10, 8, -1]);
            at_equal("a pin's mode is Unknown at first", firmata_pin_get_mode(board, 13), FirmataPinMode.Unknown);
        }),

        // Digital
        at_step("digital_write on", function() { at_equal("digital_write", firmata_digital_write(board, 13, true), 0); },
            function() { return firmata_sim_get_output(sim, 13) == 1 && firmata_sim_get_mode(sim, 13) == FirmataPinMode.Output; }),
        at_step("digital_write off", function()
        {
            firmata_digital_write(board, 13, false);
            n = board.bytes_sent;
            firmata_digital_write(board, 13, false);
            at_equal("the same value again sends nothing", board.bytes_sent, n);
        }, function() { return firmata_sim_get_output(sim, 13) == 0; }),
        at_step("watch with pull-up: 1 at once", function() { clear(); firmata_digital_watch(board, 2, on_pin, FirmataPinMode.InputPullup); },
            function() { return array_length(pin_events) == 1 && pin_events[0].pin == 2 && pin_events[0].value == 1 && firmata_digital_read(board, 2) == 1; }),
        at_step("button pressed: 0", function() { firmata_sim_set_digital(sim, 2, 0); }, function() { return firmata_digital_read(board, 2) == 0; }),
        at_step("button released: 1", function() { firmata_sim_set_digital(sim, 2, -1); }, function() { return firmata_digital_read(board, 2) == 1; }),
        at_step("another pin of the port", function() { firmata_sim_set_digital(sim, 4, 1); firmata_digital_watch(board, 4); }, function() { return firmata_digital_read(board, 4) == 1; }),
        at_quiet("one event per change, to the pin's callback and the board's", function() { firmata_digital_unwatch(board, 4); firmata_sim_set_digital(sim, 4, 0); }, 250,
            function() { return array_length(pin_events) == 3 && count(FirmataEventType.Digital) == 4; }),

        // Analog
        at_step("analog_watch", function() { clear(); firmata_sim_set_analog(sim, 0, 512); at_equal("analog_watch", firmata_analog_watch(board, 14, on_pin), 0); },
            function() { return firmata_analog_read(board, 14) == 512 && pin_events[0].channel == 0 && pin_events[0].value == 512; }),
        at_step("full scale is 1", function() { firmata_sim_set_analog(sim, 0, 1023); }, function() { return firmata_analog_read_unit(board, 14) == 1; }),
        at_step("sampling interval and threshold", function()
        {
            at_equal("set_sampling_interval", firmata_set_sampling_interval(board, 10), 0);
            clear();
            firmata_sim_set_analog(sim, 1, 300);
            firmata_analog_watch(board, 15, on_pin, 10);
        }, function() { return array_length(pin_events) == 1 && sim.sampling_ms == 10; }),
        at_step("a small move is read", function() { firmata_sim_set_analog(sim, 1, 305); }, function() { return firmata_analog_read(board, 15) == 305; }),
        at_step("a big move is an event", function() { at_equal("...but the small one was no event", array_length(pin_events), 1); firmata_sim_set_analog(sim, 1, 310); },
            function() { return array_length(pin_events) == 2 && pin_events[1].value == 310; }),
        at_quiet("unwatched pins are silent", function() { firmata_analog_unwatch(board, 14); firmata_analog_unwatch(board, 15); }, 200,
            function() { clear(); n = board.bytes_received; return !sim.pins[14].report_analog && !sim.pins[15].report_analog; }),

        // PWM and servos
        at_step("PWM", function() { at_equal("analog_write", firmata_analog_write(board, 9, 200), 0); }, function() { return firmata_sim_get_output(sim, 9) == 200 && firmata_sim_get_mode(sim, 9) == FirmataPinMode.Pwm; }),
        at_step("PWM is clamped to the pin's resolution", function() { firmata_analog_write(board, 9, 9999); }, function() { return firmata_sim_get_output(sim, 9) == 255; }),
        at_step("servo angle", function() { firmata_servo_write(board, 10, 90); }, function() { return firmata_sim_get_output(sim, 10) == 90 && firmata_sim_get_mode(sim, 10) == FirmataPinMode.Servo; }),
        at_step("servo microseconds", function() { firmata_servo_write_us(board, 10, 1500); }, function() { return firmata_sim_get_output(sim, 10) == 1500; }),
        at_step("servo pulse range", function() { firmata_servo_config(board, 10, 1000, 2000); }, function() { return sim.pins[10].servo_min == 1000 && sim.pins[10].servo_max == 2000; }),
        at_step("servo on an analog pin (over 15: the long message)", function() { firmata_servo_write(board, 17, 45); }, function() { return firmata_sim_get_output(sim, 17) == 45; }),
        at_step("pin_query", function() { clear(); firmata_pin_query(board, 9, on_result); firmata_pin_query(board, 2, on_result); }, function() { return array_length(results) == 2; }),
        at_step("", function()
        {
            at_equal("pin 9: PWM 255", [results[0].success, results[0].mode, results[0].value], [true, FirmataPinMode.Pwm, 255]);
            at_equal("pin 2: pull-up on", [results[1].mode, results[1].value], [FirmataPinMode.InputPullup, 1]);
        }),

        // I2C
        at_step("I2C write and read back", function()
        {
            clear();
            registers = firmata_sim_add_i2c(sim, 0x68);
            for (var _i = 0; _i < 62; _i++) registers[0x3B + _i] = (_i * 37 + 200) & 0xFF;
            at_equal("i2c_write", firmata_i2c_write(board, 0x68, [0x10, 7, 255, 128]), 0);
            firmata_i2c_read(board, 0x68, 0x10, 3, on_result);
        }, function() { return array_length(results) == 1 && results[0].success && string(results[0].data) == string([7, 255, 128]) && results[0].device == 0x68 && results[0].reg == 0x10; }),
        at_step("I2C: 62 bytes, and the next ones without a register", function() { clear(); firmata_i2c_read(board, 0x68, 0x3B, 62, on_result); firmata_i2c_write(board, 0x68, [0x3C]); firmata_i2c_read(board, 0x68, -1, 2, on_result, true); },
            function() { return array_length(results) == 2; }),
        at_step("", function()
        {
            var _ok = array_length(results[0].data) == 62;
            for (var _i = 0; _i < 62 && _ok; _i++) _ok = results[0].data[_i] == registers[0x3B + _i];
            at_check("the 62 bytes are right", _ok);
            at_equal("register -1", results[1].data, [registers[0x3C], registers[0x3D]]);
        }),
        at_quiet("I2C: nobody at that address", function() { clear(); firmata_i2c_read(board, 0x20, 0, 4, on_result); }, 1300, function()
        {
            at_equal("exactly one answer: Incomplete", [array_length(results), results[0].success, results[0].error, results[0].message], [1, false, FirmataError.Incomplete, "the I2C device sent 0 of 4 bytes"]);
            return count(FirmataEventType.Text) == 1;
        }),
        at_step("I2C continuous reads, two devices", function()
        {
            clear();
            compass = firmata_sim_add_i2c(sim, 0x1E);
            compass[3] = 99;
            firmata_i2c_read_continuous(board, 0x68, 0x3B, 2, on_result);
            firmata_i2c_read_continuous(board, 0x1E, 3, 1, on_pin);
        }, function() { return array_length(results) >= 3 && array_length(pin_events) >= 3 && pin_events[2].data[0] == 99 && results[2].success; }),
        at_step("...one read once in between", function() { one = []; firmata_i2c_read(board, 0x68, 0x10, 1, function(_r) { array_push(one, _r); }); }, function() { return array_length(one) == 1 && one[0].data[0] == 7; }),
        at_quiet("...stopping one leaves the other", function() { firmata_i2c_stop(board, 0x68); }, 500, function() { at_equal("...which answered once", array_length(one), 1); n = array_length(results); m = array_length(pin_events); return true; }),
        at_quiet("...and the other goes on", function() {}, 500, function() { var _ok = array_length(results) == n && array_length(pin_events) > m; firmata_i2c_stop(board, 0x1E); return _ok; }),

        // OneWire
        at_step("OneWire search", function()
        {
            clear();
            hot = firmata_sim_add_ds18b20(sim, 7, 23.5);
            cold = firmata_sim_add_ds18b20(sim, 7, -10.125);
            cold.alarm = true;
            firmata_onewire_search(board, 7, on_result);
            firmata_onewire_search(board, 7, on_result, true);
            firmata_onewire_search(board, 8, on_result);
        }, function() { return array_length(results) == 3; }),
        at_step("", function()
        {
            at_equal("two devices, one in alarm, none on the other pin", [results[0].addresses, results[1].addresses, results[2].addresses, results[2].success], [[hot.rom, cold.rom], [cold.rom], [], true]);
            at_equal("the address checksum", firmata_onewire_crc8(results[0].addresses[0], 8), 0);
        }),
        at_step("DS18B20: convert, then read", function()
        {
            clear();
            var _all = new FirmataOneWireRequest();
            _all.write = [0x44];
            _all.delay_ms = 750;
            firmata_onewire_transfer(board, 7, _all, on_result);
            // "Every device" reaches both; the simulator answers for one at a time, so convert the cold one by its address
            var _convert = new FirmataOneWireRequest();
            _convert.address = cold.rom;
            _convert.write = [0x44];
            firmata_onewire_transfer(board, 7, _convert, on_result);
            var _read = new FirmataOneWireRequest();
            _read.write = [0xBE];
            _read.read = 9;
            _read.address = hot.rom;
            firmata_onewire_transfer(board, 7, _read, on_result);
            _read.address = cold.rom;
            firmata_onewire_transfer(board, 7, _read, on_result);
        }, function() { return array_length(results) == 4; }),
        at_step("", function()
        {
            var _t = [];
            for (var _i = 2; _i < 4; _i++)
            {
                var _d = results[_i].data, _raw = _d[0] | (_d[1] << 8);
                array_push(_t, (_raw >= 32768 ? _raw - 65536 : _raw) / 16);
                at_equal("the reading's checksum", firmata_onewire_crc8(_d, 9), 0);
            }
            at_check("23.5 and -10.125 degrees", _t[0] == 23.5 && _t[1] == -10.125, _t);
        }),

        // Steppers
        at_step("stepper move", function()
        {
            clear();
            at_equal("stepper_config", firmata_stepper_config(board, 0, new FirmataStepperConfig(FirmataStepperWires.Driver, [5, 6])), 0);
            firmata_stepper_set_speed(board, 0, 4000);
            firmata_stepper_set_acceleration(board, 0, 250.5);
            firmata_stepper_move(board, 0, 200, on_result);
        }, function() { return array_length(results) == 1 && results[0].success && results[0].value == 200; }),
        at_step("stepper move_to a negative position", function() { clear(); firmata_stepper_move_to(board, 0, -300, on_result); }, function() { return array_length(results) == 1 && results[0].value == -300; }),
        at_step("stepper position", function()
        {
            at_check("speed and acceleration arrived", sim.__steppers[$ "0"].rate == 4000 && abs(sim.__steppers[$ "0"].acceleration - 250.5) < 0.001);
            clear();
            firmata_stepper_get_position(board, 0, on_result);
        }, function() { return array_length(results) == 1 && results[0].value == -300 && firmata_sim_get_stepper(sim, 0) == -300; }),
        at_step("a newer move cancels the older one; stop ends it", function()
        {
            clear();
            firmata_stepper_move(board, 0, 100000, on_result);
            firmata_stepper_move(board, 0, -100000, on_result);
            firmata_stepper_stop(board, 0);
        }, function() { return array_length(results) == 2 && results[0].error == FirmataError.Cancelled && results[1].success; }),
        at_step("stepper zero", function() { clear(); firmata_stepper_zero(board, 0); firmata_stepper_get_position(board, 0, on_result); }, function() { return array_length(results) == 1 && results[0].value == 0; }),
        at_step("stepper group", function()
        {
            clear();
            var _cfg = new FirmataStepperConfig(FirmataStepperWires.Four, [8, 9, 10, 11]);
            _cfg.step_size = FirmataStepperStep.Half;
            _cfg.enable_pin = 12;
            firmata_stepper_config(board, 1, _cfg);
            firmata_stepper_set_speed(board, 1, 4000);
            firmata_stepper_enable(board, 1, false);
            firmata_stepper_group_config(board, 2, [0, 1]);
            firmata_stepper_group_move_to(board, 2, [150, -150], on_result);
        }, function() { return array_length(results) == 1 && results[0].success && firmata_sim_get_stepper(sim, 0) == 150 && firmata_sim_get_stepper(sim, 1) == -150 && !sim.__steppers[$ "1"].enabled; }),

        // Encoders
        at_step("encoder", function() { clear(); at_equal("encoder_attach", firmata_encoder_attach(board, 0, 2, 3, on_result), 0); firmata_encoder_get_position(board, 0, on_pin); }, function() { return array_length(pin_events) == 1 && pin_events[0].value == 0; }),
        at_step("encoder turns", function() { firmata_sim_turn_encoder(sim, 0, -1234); }, function() { return array_length(results) == 1 && results[0].value == -1234; }),
        at_step("encoder zero, detach", function() { firmata_encoder_zero(board, 0); }, function() { return array_length(results) == 2 && results[1].value == 0 && firmata_encoder_detach(board, 0) == 0; }),

        // Strings and sysex
        at_step("a string to the board", function() { firmata_send_string(board, "señal 1"); }, function() { return array_length(sim.__log) == 1 && sim.__log[0] == "señal 1"; }),
        at_step("a string from the board", function() { clear(); firmata_sim_send_string(sim, "año ✓"); }, function() { return count(FirmataEventType.Text) == 1 && events[0].text == "año ✓"; }),
        at_step("your own sysex", function() { clear(); firmata_send_sysex(board, 0x0F, [1, 2, 127]); }, function() { return array_length(events) == 1 && events[0].type == FirmataEventType.Sysex && events[0].command == 0x0F && string(events[0].data) == string([1, 2, 127]); }),
        at_step("on_sysex", function() { clear(); firmata_on_sysex(board, 0x0F, on_pin); firmata_send_sysex(board, 0x0F); }, function() { return array_length(pin_events) == 1 && array_length(events) == 0; }),

        // Refusals
        at_step("", function()
        {
            clear();
            at_equal("a pin that is not there", firmata_digital_write(board, 20, true), FirmataError.InvalidArgument);
            at_equal("half a pin", firmata_digital_write(board, 1.5, true), FirmataError.InvalidArgument);
            at_equal("PWM on pin 8", firmata_analog_write(board, 8, 10), FirmataError.Unsupported);
            at_equal("a message over 64 bytes", firmata_i2c_write(board, 0x68, array_create(31, 1)), FirmataError.TooLong);
            at_equal("30 bytes fit", firmata_i2c_write(board, 0x68, array_create(30, 1)), FirmataError.Ok);
            at_equal("bytes over 255", firmata_i2c_write(board, 0x68, [256]), FirmataError.InvalidArgument);
            at_equal("8-bit sysex data", firmata_send_sysex(board, 1, [200]), FirmataError.InvalidArgument);
            at_equal("analog_watch on a digital pin", firmata_analog_watch(board, 13), FirmataError.Unsupported);
            at_equal("a refused request", firmata_i2c_read(board, 0x68, 0, 100, on_result), FirmataError.InvalidArgument);
            at_equal("...does not call back from inside", array_length(results), 0);
        }),
        at_quiet("...but once, later", undefined, 200, function() { return array_length(results) == 1 && !results[0].success && results[0].error == FirmataError.InvalidArgument; }),

        // A busy line
        at_step("500 writes in one frame arrive in order", function() { for (var _i = 0; _i < 500; _i++) firmata_analog_write(board, 11, _i mod 250); firmata_analog_write(board, 11, 251); }, function() { return firmata_sim_get_output(sim, 11) == 251; }, 8000),

        // Life cycle
        at_quiet("", undefined, 2100, function() { return firmata_is_ready(board); }),
        at_step("the board restarts: Restarted", function() { clear(); firmata_stepper_move(board, 0, 1000000, on_result); firmata_sim_restart(sim); }, function() { return count(FirmataEventType.Restarted) == 1 && array_length(results) == 1; }),
        at_step("...and can be set up again", function()
        {
            at_equal("its pending move is Cancelled", results[0].error, FirmataError.Cancelled);
            at_equal("its pins are Unknown", firmata_pin_get_mode(board, 11), FirmataPinMode.Unknown);
            firmata_analog_write(board, 11, 251);
            firmata_digital_write(board, 13, true);
        }, function() { return firmata_sim_get_output(sim, 11) == 251 && firmata_sim_get_output(sim, 13) == 1; }),
        at_step("firmata_reset", function() { firmata_reset(board); }, function() { return firmata_sim_get_output(sim, 13) == 0 && firmata_sim_get_output(sim, 11) == 0; }),
        at_quiet("close: pending requests answer, no Closed event", function()
        {
            clear();
            firmata_pin_query(board, 9, on_result);
            at_equal("firmata_close", firmata_close(board), 0);
            at_equal("closing twice is fine", firmata_close(board), 0);
            at_equal("a call after it", firmata_digital_write(board, 13, true), FirmataError.NotConnected);
        }, 300, function() { way.close(); return array_length(results) == 1 && results[0].error == FirmataError.Cancelled && array_length(events) == 0; })
    ] };
}

// ---------------------------------------------------------------------------------------------------------------------
// The bytes themselves
// ---------------------------------------------------------------------------------------------------------------------

/// A transport that keeps what is written and can say anything
function AtWire() constructor
{
    name = "wire";
    sent = [];
    link = undefined;
    stops = 0;
    static start = function(_link) { link = _link; _link.opened(); }
    static stop = function() { stops++; }
    static write = function(_buffer, _size)
    {
        buffer_seek(_buffer, buffer_seek_start, 0);
        repeat (_size) array_push(sent, buffer_read(_buffer, buffer_u8));
        return _size;
    }
    static say = function(_bytes)
    {
        var _n = array_length(_bytes), _b = buffer_create(max(1, _n), buffer_fixed, 1);
        for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_u8, _bytes[_i]);
        link.received(_b, _n);
        buffer_delete(_b);
    }
    /// What was written since the last call, as hex
    static take = function()
    {
        var _s = "";
        for (var _i = 0; _i < array_length(sent); _i++) _s += (_i > 0 ? " " : "") + string_upper(fd_hex2(sent[_i]));
        sent = [];
        return _s;
    }
}

function at_suite_wire()
{
    var _c = new AtContext();
    _c.wire = new AtWire();
    return { name: "wire", c: _c, steps: [ at_step("", function()
    {
        // Handshake: each question follows the answer to the one before
        board = firmata_open(wire, on_event);
        at_equal("asks the version", wire.take(), "F9");
        wire.say([0x55, 0x00, 0xFE, 0x13, 0xF9, 2]); // noise, then half a message
        at_equal("waits for the rest", wire.take(), "");
        wire.say([7]);
        at_equal("asks the firmware", wire.take(), "F0 79 F7");
        wire.say([0xF0, 0x79, 2, 7, 0x41, 0, 0x7A, 0, 0xF7]);
        at_equal("asks what the pins can do", wire.take(), "F0 6B F7");
        // Pin 0: digital in / out. 1: all sorts. 2: A0, I2C. 3: PWM 14 bits. 4 - 19: nothing. 20: A16, servo. 21: a mode from the future
        var _caps = [0xF0, 0x6C, 0, 1, 1, 1, 0x7F, 0, 1, 11, 1, 1, 1, 7, 1, 8, 21, 9, 28, 4, 14, 0x7F, 0, 1, 1, 1, 2, 10, 6, 1, 0x7F, 1, 1, 3, 14, 0x7F];
        repeat (16) array_push(_caps, 0x7F);
        _caps = array_concat(_caps, [1, 1, 2, 12, 4, 14, 3, 16, 0x7F, 0x55, 1, 0, 1, 0x7F, 0xF7]);
        for (var _i = 0; _i < array_length(_caps); _i++) wire.say([_caps[_i]]); // a byte at a time
        at_equal("asks which are analog", wire.take(), "F0 69 F7");
        at_equal("not Ready yet", firmata_is_ready(board), false);
        var _map = array_create(22, 0x7F);
        _map[2] = 0;
        _map[20] = 16;
        wire.say(array_concat([0xF0, 0x6A], _map, [0xF7]));
        at_equal("Ready", [firmata_is_ready(board), array_length(events), events[0].type], [true, 1, FirmataEventType.Ready]);
        at_equal("name, version, protocol", [board.firmware_name, board.firmware_major, board.protocol_minor], ["Az", 2, 7]);
        at_equal("pins, channels", [firmata_pin_count(board), firmata_analog_pin(board, 0), firmata_analog_pin(board, 1), firmata_analog_pin(board, 16)], [22, 2, -1, 20]);
        wire.take();

        // Pins (protocol.md)
        firmata_digital_write(board, 0, true);        at_equal("digital_write", wire.take(), "F4 00 01 F5 00 01");
        firmata_digital_watch(board, 1, undefined, FirmataPinMode.InputPullup); at_equal("digital_watch", wire.take(), "F4 01 0B D0 01");
        firmata_digital_unwatch(board, 1);            at_equal("digital_unwatch", wire.take(), "D0 00");
        firmata_analog_watch(board, 2);               at_equal("analog_watch", wire.take(), "F4 02 02 C0 01");
        wire.say([0xE0, 0x7F, 0x07]);                 at_equal("analog message", firmata_analog_read(board, 2), 1023);
        firmata_analog_unwatch(board, 2);             at_equal("analog_unwatch", wire.take(), "C0 00");
        firmata_analog_watch(board, 20);              at_equal("analog_watch, channel 16", wire.take(), "F4 14 02 F0 64 10 01 F7");
        wire.say([0xF0, 0x6F, 16, 0x7F, 0x1F, 0xF7]); at_equal("long analog message", [firmata_analog_read(board, 20), firmata_analog_read_unit(board, 20)], [4095, 1]);
        firmata_analog_write(board, 3, 16383);        at_equal("PWM, 14 bits", wire.take(), "F4 03 03 E3 7F 7F");
        firmata_analog_write(board, 20, 65535);       at_equal("PWM, 16 bits, pin 20", wire.take(), "F4 14 03 F0 6F 14 7F 7F 03 F7");
        firmata_servo_config(board, 1, 544, 2400);    at_equal("servo_config", wire.take(), "F0 70 01 20 04 60 12 F7");
        firmata_servo_write(board, 1, 180);           at_equal("servo_write", wire.take(), "E1 34 01");
        firmata_set_sampling_interval(board, 200);    at_equal("sampling interval", wire.take(), "F0 7A 48 01 F7");
        firmata_pin_query(board, 3, on_result);       at_equal("pin state query", wire.take(), "F0 6D 03 F7");
        wire.say([0xF0, 0x6E, 3, 3, 0x7F, 0x7F, 0xF7]); at_equal("pin state answer", [results[0].mode, results[0].value], [3, 16383]);

        // I2C (i2c.md)
        firmata_i2c_write(board, 0x68, [0x6B, 0x80]); at_equal("i2c_write turns I2C on first", wire.take(), "F0 78 00 00 F7 F0 76 68 00 6B 00 00 01 F7");
        firmata_i2c_read(board, 0x68, 0xFF, 6, on_result); at_equal("i2c_read", wire.take(), "F0 76 68 08 7F 01 06 00 F7");
        firmata_i2c_read(board, 0x68, -1, 6, on_result, true); at_equal("i2c_read, restart, no register", wire.take(), "F0 76 68 48 06 00 F7");
        firmata_i2c_read_continuous(board, 0x68, 1, 2, on_result); at_equal("i2c_read_continuous", wire.take(), "F0 76 68 10 01 00 02 00 F7");
        firmata_i2c_stop(board, 0x68);                at_equal("i2c_stop", wire.take(), "F0 76 68 18 F7");
        firmata_i2c_stop(board, 0x68);                at_equal("i2c_stop without a read sends nothing", wire.take(), "");
        firmata_i2c_write(board, 0x2A5, [1]);         at_equal("10-bit address", wire.take(), "F0 76 25 25 01 00 F7");
        firmata_i2c_config(board, 300);               at_equal("i2c_config", wire.take(), "F0 78 2C 02 F7");
        clear();
        // The second request (register 0) is answered first
        wire.say([0xF0, 0x77, 0x68, 0, 0, 0, 1, 0, 2, 0, 3, 0, 4, 0, 5, 0, 0x7F, 1, 0xF7]);
        at_equal("i2c answers find their request", [array_length(results), results[0].reg, results[0].data], [1, -1, [1, 2, 3, 4, 5, 255]]);

        // OneWire (onewire.md, and Encoder7Bit)
        firmata_onewire_search(board, 1, on_result);  at_equal("onewire_search", wire.take(), "F4 01 07 F0 73 41 01 01 F7 F0 73 40 01 F7");
        at_equal("packed bytes", firmata_encode_packed([0x28, 0xFF, 0x80]), [0x28, 0x7E, 0x03, 0x04]);
        at_equal("packed and back", firmata_decode_packed(firmata_encode_packed([1, 2, 3, 255, 254, 128, 127, 9, 0])), [1, 2, 3, 255, 254, 128, 127, 9, 0]);
        var _q = new FirmataOneWireRequest();
        _q.write = [0x44];
        firmata_onewire_transfer(board, 1, _q);       at_equal("reset + skip + write", wire.take(), "F0 73 23 01 44 00 F7");
        _q.write = [0xBE];
        _q.read = 9;
        firmata_onewire_transfer(board, 1, _q);       at_equal("reset + skip + read + write", wire.take(), "F0 73 2B 01 09 00 04 00 60 17 F7"); // 09 00 01 00 BE
        // The document's known checksum: the ROM 02 1C B8 01 00 00 00 has CRC A2 (Maxim application note 27)
        at_equal("plain numbers", [typeof(firmata_onewire_crc8([1, 2], 2)), typeof(firmata_encode_pairs([200])[1]), typeof(firmata_decode_pairs([1, 1])[0]),
            typeof(firmata_encode_packed([200, 3])[0]), typeof(firmata_decode_packed([1, 1])[0])], ["number", "number", "number", "number", "number"]);
        at_equal("crc8", firmata_onewire_crc8([0x02, 0x1C, 0xB8, 0x01, 0, 0, 0], 7), 0xA2);

        // AccelStepper (accelStepperFirmata.md)
        var _cfg = new FirmataStepperConfig(FirmataStepperWires.Driver, [1, 1]);
        firmata_stepper_config(board, 0, _cfg);       at_equal("stepper_config", wire.take(), "F0 62 00 00 10 01 01 00 F7");
        _cfg.step_size = FirmataStepperStep.Quarter;
        _cfg.enable_pin = 1;
        _cfg.invert = 17;
        firmata_stepper_config(board, 9, _cfg);       at_equal("stepper_config, enable pin", wire.take(), "F0 62 00 09 15 01 01 01 11 F7");
        firmata_stepper_move(board, 0, -1);           at_equal("stepper_move -1", wire.take(), "F0 62 02 00 01 00 00 00 08 F7");
        firmata_stepper_move_to(board, 0, 268435455); at_equal("stepper_move_to", wire.take(), "F0 62 03 00 7F 7F 7F 7F 00 F7");
        firmata_stepper_set_speed(board, 0, 100);     at_equal("100 steps / s (the document's example)", wire.take(), "F0 62 09 00 01 00 00 34 F7");
        firmata_stepper_set_speed(board, 0, 0.0002777777); at_equal("1 step / hour (the document's example)", wire.take(), "F0 62 09 00 31 45 29 05 F7");
        firmata_stepper_set_acceleration(board, 0, -0.5); at_equal("a negative fraction", wire.take(), "F0 62 08 00 05 00 00 68 F7");
        firmata_stepper_group_config(board, 4, [0, 9]); at_equal("group_config", wire.take(), "F0 62 20 04 00 09 F7");
        firmata_stepper_group_move_to(board, 4, [1, -2]); at_equal("group_move_to", wire.take(), "F0 62 21 04 01 00 00 00 00 02 00 00 00 08 F7");
        firmata_stepper_group_stop(board, 4);         at_equal("group_stop", wire.take(), "F0 62 23 04 F7");
        var _values = [0, 1, -1, 3.14159, 12345.678, 83886.07, 0.00001, 1000000], _worst = 0;
        for (var _i = 0; _i < array_length(_values); _i++)
        {
            var _back = __firmata_decode_float(__firmata_encode_float(_values[_i]), 0);
            if (_i > 0) _worst = max(_worst, abs(_back / _values[_i] - 1)); else _worst = max(_worst, abs(_back));
        }
        at_check("floats survive to 1 in a million", _worst * 1000000 < 1, _worst * 1000000); // GML compares with an epsilon of 0.00001

        // Encoders (encoder.md), strings
        firmata_encoder_attach(board, 2, 1, 1, on_result); at_equal("encoder_attach", wire.take(), "F0 61 00 02 01 01 F7 F0 61 04 01 F7");
        clear();
        wire.say([0xF0, 0x61, 0x42, 0x52, 0x09, 0, 0, 0x00, 1, 0, 0, 0, 0xF7]);
        at_equal("encoder report: -1234 on encoder 2", [array_length(results), results[0].device, results[0].value], [1, 2, -1234]);
        firmata_send_string(board, "Aé");             at_equal("send_string (UTF-8)", wire.take(), "F0 71 41 00 43 01 29 01 F7");
        firmata_reset(board);                         at_equal("reset", wire.take(), "FF");

        // Broken input
        clear();
        wire.say([0xF0, 0x71, 0x41, 0, 0xF0, 0x71, 0x42, 0, 0xF7]); // the end of the first message was lost
        at_equal("a cut message is dropped, the next one is fine", [array_length(events), events[0].text], [1, "B"]);
        wire.say([0xF0, 0xF7, 0xF0, 0x77, 1, 0xF7, 0xF0, 0x6E, 0xF7, 0xF0, 0x73, 0xF7, 0xF0, 0x62, 0xF7, 0xF0, 0x61, 1, 0xF7, 0xF0, 0x6F, 0xF7, 0xE9, 1, 1, 0x9F, 1, 1, 0xF0, 0x6C, 0xF7, 0xF0, 0x79, 0xF7]);
        at_equal("empty and short messages are harmless", [firmata_is_ready(board), firmata_pin_count(board)], [true, 22]);
        wire.link.closed("gone");
        at_equal("Closed, once", [count(FirmataEventType.Closed), wire.stops, firmata_get_state(board)], [1, 1, FirmataState.Closed]);
        wire.link.closed("gone");
        wire.say([0xF9, 2, 5]);
        at_equal("a closed board hears nothing", [count(FirmataEventType.Closed), wire.stops], [1, 1]);
    }) ] };
}

// ---------------------------------------------------------------------------------------------------------------------
// When things go wrong
// ---------------------------------------------------------------------------------------------------------------------

function at_suite_failures()
{
    var _c = new AtContext();
    return { name: "failures", c: _c, steps: [
        at_step("", function()
        {
            at_equal("not a board", [firmata_digital_write(undefined, 1, 1), firmata_digital_write({}, 1, 1), firmata_close(5), firmata_is_ready("x"), firmata_pin_count(undefined), firmata_get_info(undefined)], [-1, -1, -1, false, 0, undefined]);
            firmata_i2c_read(undefined, 1, 1, 1, on_result);
        }),
        at_quiet("...and its callback hears it once", undefined, 200, function() { return array_length(results) == 1 && results[0].error == FirmataError.InvalidBoard; }),
        at_quiet("a port that is not there: one Error", function() { clear(); board = firmata_serial_open(at_web() ? "web:999" : (os_type == os_windows ? "COM250" : "/dev/cu.nothing"), on_event); at_equal("no event from inside", array_length(events), 0); }, 600,
            function() { return array_length(events) == 1 && events[0].type == FirmataEventType.Error && events[0].error == FirmataError.TransportFailed && events[0].message != "" && firmata_get_state(board) == FirmataState.Closed; }),
        at_step("a board without Firmata: Timeout", function()
        {
            clear();
            sim = firmata_sim_create();
            sim.silent = true;
            var _o = new FirmataOptions();
            _o.handshake_timeout_ms = 1500;
            _o.retry_ms = 300;
            board = firmata_open(firmata_transport_sim(sim), on_event, _o);
        }, function() { return array_length(events) > 0; }),
        at_step("", function()
        {
            at_equal("the error", [array_length(events), events[0].type, events[0].error], [1, FirmataEventType.Error, FirmataError.Timeout]);
            at_check("it asked every 300 ms", board.bytes_sent >= 4 && board.bytes_sent <= 5, board.bytes_sent); // 4 when frames are slow
        }),
        at_step("a slow start (a real Uno's bootloader)", function()
        {
            clear();
            sim = firmata_sim_create();
            sim.boot_ms = 1600;
            board = firmata_open(firmata_transport_sim(sim), on_event);
        }, function() { return firmata_is_ready(board); }, 5000),
        at_quiet("...is no Restarted", undefined, 500, function() { return array_length(events) == 1; }),
        at_quiet("unplugged: Closed once, requests answer NotConnected", function() { clear(); sim.silent = true; firmata_pin_query(board, 3, on_result); firmata_sim_unplug(sim); firmata_sim_unplug(sim); }, 300,
            function() { return array_length(events) == 1 && events[0].type == FirmataEventType.Closed && array_length(results) == 1 && results[0].error == FirmataError.NotConnected; }),
        at_step("unplugged while starting: Error", function() { clear(); sim.silent = true; board = firmata_open(firmata_transport_sim(sim), on_event); firmata_sim_unplug(sim); }, function() { return array_length(events) == 1 && events[0].type == FirmataEventType.Error && events[0].error == FirmataError.NotConnected; }),
        at_quiet("closed while starting: no event", function() { clear(); board = firmata_open(firmata_transport_sim(sim), on_event); firmata_close(board); }, 300, function() { return array_length(events) == 0; }),
        at_step("closed from inside the Ready event", function() { clear(); sim.silent = false; board = firmata_open(firmata_transport_sim(sim), function(_ev) { array_push(events, _ev); firmata_close(_ev.board); }); }, function() { return array_length(events) == 1 && firmata_get_state(board) == FirmataState.Closed; }),
        at_step("a request with no answer: Timeout", function() { clear(); sim = firmata_sim_create(); board = firmata_open(firmata_transport_sim(sim), on_event); }, function() { return firmata_is_ready(board); }),
        at_step("", function() { sim.silent = true; firmata_pin_query(board, 3, on_result); }, function() { return array_length(results) == 1 && results[0].error == FirmataError.Timeout; }),
        at_step("two boards at once", function()
        {
            sim.silent = false;
            sim2 = firmata_sim_create();
            sim2.protocol_minor = 3; // an old sketch: no "set one pin" message
            board2 = firmata_open(firmata_transport_sim(sim2), on_event);
        }, function() { return firmata_is_ready(board2); }),
        at_step("old firmware gets whole ports", function()
        {
            firmata_digital_write(board2, 8, true);
            firmata_digital_write(board2, 13, true);
            firmata_digital_write(board2, 12, true);
            firmata_digital_write(board2, 12, false);
        }, function() { return firmata_sim_get_output(sim2, 8) == 1 && firmata_sim_get_output(sim2, 13) == 1 && firmata_sim_get_output(sim2, 12) == 0 && firmata_sim_get_output(sim, 13) == 0; }),
        at_step("firmata_shutdown", function() { firmata_shutdown(); at_equal("closes every board", [firmata_is_ready(board), firmata_is_ready(board2), array_length(global.__firmata.boards), array_length(global.__firmata.tickers)], [false, false, 0, 0]); })
    ] };
}

// ---------------------------------------------------------------------------------------------------------------------
// A real Arduino (nothing needs to be connected to its pins)
// ---------------------------------------------------------------------------------------------------------------------

function at_suite_hardware(_port)
{
    var _c = new AtContext();
    _c.port = _port;
    return { name: "hardware", c: _c, steps: [
        at_step("Ready", function()
        {
            if (port == "auto") { var _f = firmata_serial_find(); port = array_length(_f) > 0 ? _f[0] : "none"; }
            at_log("  port " + port);
            board = port == "sim" ? firmata_open(firmata_transport_sim(firmata_sim_create()), on_event) : firmata_serial_open(port, on_event);
        }, function() { return array_length(events) > 0 && events[0].type == FirmataEventType.Ready; }, 12000),
        at_step("", function()
        {
            at_log("  " + json_stringify(firmata_get_info(board)));
            if (!firmata_is_ready(board)) { if (array_length(events) > 0) at_log("  " + events[0].message); return; }
            for (var _i = 0; _i < firmata_pin_count(board); _i++)
            {
                var _s = "";
                for (var _m = 0; _m < FirmataPinMode.Count; _m++) if (board.pins[_i].modes[_m] >= 0) _s += firmata_pin_mode_name(_m) + " " + string(board.pins[_i].modes[_m]) + ", ";
                at_log("  pin " + string(_i) + (board.pins[_i].channel >= 0 ? " (A" + string(board.pins[_i].channel) + ")" : "") + ": " + _s);
            }
        }),
        at_step("pin 13 on: the board confirms it", function() { firmata_digital_write(board, 13, true); firmata_pin_query(board, 13, on_result); }, function() { return array_length(results) == 1 && results[0].mode == FirmataPinMode.Output && results[0].value == 1; }),
        at_quiet("look: the LED is on", undefined, 1000, function() { return firmata_is_ready(board); }),
        at_step("pin 13 off", function() { results = []; firmata_digital_write(board, 13, false); firmata_pin_query(board, 13, on_result); }, function() { return array_length(results) == 1 && results[0].success && results[0].value == 0; }),
        at_step("a pulled-up pin reads 1", function() { firmata_digital_watch(board, 2, on_pin, FirmataPinMode.InputPullup); }, function() { return array_length(pin_events) == 1 && pin_events[0].value == 1; }),
        at_step("A0 sends readings", function() { n = board.bytes_received; firmata_analog_watch(board, firmata_analog_pin(board, 0)); }, function() { return board.bytes_received - n > 60; }),
        at_step("PWM on pin 9", function() { at_log("  A0 = " + string(firmata_analog_read(board, firmata_analog_pin(board, 0)))); results = []; firmata_analog_write(board, 9, 200); firmata_pin_query(board, 9, on_result); }, function() { return array_length(results) == 1 && results[0].mode == FirmataPinMode.Pwm && results[0].value == 200; }),
        at_step("servo on pin 10", function() { results = []; firmata_servo_write(board, 10, 90); firmata_pin_query(board, 10, on_result); }, function() { return array_length(results) == 1 && results[0].mode == FirmataPinMode.Servo && results[0].value == 90; }),
        at_step("I2C with nothing connected: Incomplete", function() { results = []; firmata_i2c_read(board, 0x68, 0, 2, on_result); }, function() { return array_length(results) == 1 && results[0].error == FirmataError.Incomplete; }),
        at_step("", function() { firmata_reset(board); firmata_close(board); })
    ] };
}
