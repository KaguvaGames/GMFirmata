/// Choose a board: a serial port or the simulated one
web = os_browser != browser_not_a_browser;
ports = fd_list_ports();
asio_serial_watch(function(_ev) { if (instance_exists(obj_firmata_connect)) obj_firmata_connect.ports = fd_list_ports(); }); // plugged in / out
