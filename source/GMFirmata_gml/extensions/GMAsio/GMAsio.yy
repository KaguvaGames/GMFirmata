{
  "$GMExtension": "",
  "%Name": "GMAsio",
  "androidactivityinject": null,
  "androidclassname": "GMAsio",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": false,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMAsio",
  "copyToTargets": -1,
  "description": "Serial ports, TCP, UDP, DNS and WebSockets, powered by Boost.Asio / Boost.Beast",
  "exportToGame": true,
  "extensionVersion": "0.1.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -33,
      "filename": "GMAsio.ext",
      "final": "asio_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__asio_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__asio_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_get_type",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_get_type",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_get_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_available",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_available",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_available",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_read_string",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {String}",
          "externalName": "__EXT_NATIVE__asio_read_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_read_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_has_line",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} delimiter\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_has_line",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_has_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_read_line",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} delimiter\n@returns {String}",
          "externalName": "__EXT_NATIVE__asio_read_line",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_read_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_next_message_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_next_message_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_next_message_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_write_string",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_write_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_write_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_broadcast_string",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} listener\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_broadcast_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_broadcast_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_broadcast",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_broadcast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_broadcast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_list",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_list",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_list",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_request",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_request",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_request",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_watch",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_watch",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_watch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_unwatch",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_unwatch",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_serial_unwatch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_configure",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_configure",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_configure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_set_dtr",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_set_dtr",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_serial_set_dtr",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_set_rts",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_set_rts",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_serial_set_rts",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_send_break",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_send_break",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_serial_send_break",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_get_signals",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_get_signals",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_get_signals",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_purge",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_purge",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_purge",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_create_virtual",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_serial_create_virtual",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_serial_create_virtual",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_tcp_connect",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_tcp_connect",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_tcp_connect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_tcp_listen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_tcp_listen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_tcp_listen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_tcp_set_no_delay",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_tcp_set_no_delay",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_tcp_set_no_delay",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_udp_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_udp_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_udp_send",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_send",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_udp_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_send_string",
          "argCount": 4,
          "args": [
            2,
            1,
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} host\n@param {Real} port\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_send_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_udp_send_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_udp_last_sender",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_last_sender",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_udp_last_sender",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_join_group",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_join_group",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_udp_join_group",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_leave_group",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_leave_group",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_udp_leave_group",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_set_multicast_loopback",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_set_multicast_loopback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_udp_set_multicast_loopback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_set_multicast_ttl",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} ttl\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_udp_set_multicast_ttl",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_udp_set_multicast_ttl",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_resolve",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_resolve",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_resolve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_ws_connect",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_ws_connect",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_ws_connect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_ws_listen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_ws_listen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__asio_ws_listen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_ws_last_was_text",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__asio_ws_last_was_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "asio_ws_last_was_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMAsio_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMAsio_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMAsio_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMAsio_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMAsio_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMAsio_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMAsio.dll",
          "name": "GMAsio.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMAsio.dylib",
          "name": "libGMAsio.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMAsio.so",
          "name": "libGMAsio.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 32,
      "filename": "GMAsio_html5.js",
      "final": "asio_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "asio_get_version",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "asio_last_error",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "asio_shutdown",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "asio_is_valid",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_get_type",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "asio_get_type",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_get_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__asio_get_info",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "asio_close",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_available",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "asio_available",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_available",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_read",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_read_string",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {String}",
          "externalName": "asio_read_string",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_read_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_has_line",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} delimiter\n@returns {Real}",
          "externalName": "asio_has_line",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_has_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_read_line",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} delimiter\n@returns {String}",
          "externalName": "asio_read_line",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_read_line",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_next_message_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "asio_next_message_size",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_next_message_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_write",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_write_string",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} text\n@returns {Real}",
          "externalName": "asio_write_string",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_write_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_broadcast_string",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} listener\n@param {String} text\n@returns {Real}",
          "externalName": "asio_broadcast_string",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_broadcast_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_broadcast",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_broadcast",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_broadcast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_list",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_list",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_list",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_request",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_request",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_request",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_watch",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_watch",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_watch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_unwatch",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "asio_serial_unwatch",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_serial_unwatch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_open",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_configure",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_configure",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_configure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_set_dtr",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} state\n@returns {Real}",
          "externalName": "asio_serial_set_dtr",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_serial_set_dtr",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_set_rts",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} state\n@returns {Real}",
          "externalName": "asio_serial_set_rts",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_serial_set_rts",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_serial_send_break",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "asio_serial_send_break",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_serial_send_break",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_get_signals",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_get_signals",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_get_signals",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_purge",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_purge",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_purge",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_serial_create_virtual",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_serial_create_virtual",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_serial_create_virtual",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_tcp_connect",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_tcp_connect",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_tcp_connect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_tcp_listen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_tcp_listen",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_tcp_listen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_tcp_set_no_delay",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} enabled\n@returns {Real}",
          "externalName": "asio_tcp_set_no_delay",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_tcp_set_no_delay",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_udp_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_udp_open",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_udp_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_udp_send",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_udp_send",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_udp_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_send_string",
          "argCount": 4,
          "args": [
            2,
            1,
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} host\n@param {Real} port\n@param {String} text\n@returns {Real}",
          "externalName": "asio_udp_send_string",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_udp_send_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_udp_last_sender",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__asio_udp_last_sender",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_udp_last_sender",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_join_group",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} group\n@returns {Real}",
          "externalName": "asio_udp_join_group",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_udp_join_group",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_leave_group",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} handle\n@param {String} group\n@returns {Real}",
          "externalName": "asio_udp_leave_group",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_udp_leave_group",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_set_multicast_loopback",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} enabled\n@returns {Real}",
          "externalName": "asio_udp_set_multicast_loopback",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_udp_set_multicast_loopback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_udp_set_multicast_ttl",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} handle\n@param {Real} ttl\n@returns {Real}",
          "externalName": "asio_udp_set_multicast_ttl",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_udp_set_multicast_ttl",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_resolve",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_resolve",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_resolve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_ws_connect",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_ws_connect",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_ws_connect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__asio_ws_listen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__asio_ws_listen",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__asio_ws_listen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "asio_ws_last_was_text",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "asio_ws_last_was_text",
          "help": "",
          "hidden": false,
          "kind": 5,
          "name": "asio_ws_last_was_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMAsio_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__GMAsio_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__GMAsio_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMAsio_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__GMAsio_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 5,
          "name": "__GMAsio_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 5,
      "name": "",
      "origname": "",
      "ProxyFiles": [],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": false,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [],
  "license": "BSL-1.0",
  "maccompilerflags": "",
  "maclinkerflags": "",
  "macsourcedir": "",
  "name": "GMAsio",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMAsio",
    "path": "folders/GMAsio.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}
