// Test only: the Android USB adapter, over fake_usb_serial.gml.
function at_adapter_suites(_suites)
{
    array_push(_suites, at_suite_board("Android USB adapter", new AtUsb()), at_suite_adapter_failures());
}
global.at_extra_suites = at_adapter_suites;

function AtUsb() constructor
{
    sim = firmata_sim_create();
    handle = -1;
    static open = function(_callback, _options)
    {
        global.fake_usb_allowed = false;
        global.fake_usb_answer = true;
        var _pair = at_serial_pair(), _port;
        if (array_length(_pair) == 2) { handle = firmata_sim_serve_port(sim, _pair[1]); _port = _pair[0]; }
        else { handle = firmata_sim_serve_virtual(sim); _port = asio_get_info(handle).name; }
        return firmata_usb_open(_port, _callback, 57600, _options);
    }
    static close = function() { firmata_sim_serve_stop(sim, handle); }
}

function at_suite_adapter_failures()
{
    var _c = new AtContext();
    _c.only_error = function() { return array_length(events) == 1 && events[0].type == FirmataEventType.Error && events[0].error == FirmataError.TransportFailed; }
    _c.only_error = method(_c, _c.only_error);
    return { name: "adapter failures", c: _c, steps: [
        at_quiet("USB: the player says no", function() { global.fake_usb_allowed = false; global.fake_usb_answer = false; firmata_usb_open("x", on_event); }, 1500, function() { return only_error(); }),
        at_quiet("USB: no such port", function() { clear(); global.fake_usb_allowed = true; firmata_usb_open(at_web() ? "web:999" : (os_type == os_windows ? "COM250" : "/dev/cu.nothing"), on_event); }, 1500, function() { return only_error(); }),
        at_quiet("USB: closed while the dialog is open", function() { clear(); global.fake_usb_allowed = false; global.fake_usb_answer = true; firmata_close(firmata_usb_open("x", on_event)); }, 1500, function() { return array_length(events) == 0; })
    ] };
}
