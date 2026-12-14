/// GMFirmata demo app: persistent. Holds the connection, draws the header and the status line, runs the autotest.
fd_begin();
show_debug_message("[GMFirmata demo] " + firmata_get_version());

// GMFIRMATA_AUTOTEST=1, -firmata_autotest on the command line, or ?firmata_autotest=1 in a browser
autotest = os_browser == browser_not_a_browser && environment_get_variable("GMFIRMATA_AUTOTEST") != "";
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("firmata_autotest", parameter_string(_i)) > 0) autotest = true;
if (autotest) firmata_autotest_begin();
