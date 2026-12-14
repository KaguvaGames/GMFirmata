// GMAsio in a browser (HTML5): runs once when the game starts. Keep this script with the extension.
//
// On HTML5 the extension is GMAsio_html5.js. It writes return values straight into ExtensionCore's return buffer,
// and the HTML5 runner reads a buffer_string only up to a buffer's "used size", which bytes written from JavaScript
// do not move. GMAsio_html5.js marks what it writes with buffer_set_used_size, which it finds through the game's
// name table, and that table only lists the functions the game's GML uses: this script is that use (and it marks
// ExtensionCore's buffers fully used once, which already keeps their strings readable). Desktop builds skip it.
//
// Your own buffers that asio_read fills: buffer_read numbers work at once; to read text from them with
// buffer_read(buffer_string), call buffer_set_used_size(buffer, offset + bytes_read) first (on desktop too).
if (os_browser != browser_not_a_browser)
{
    var _ret = __ext_core_get_ret_buffer();
    buffer_set_used_size(_ret, buffer_get_size(_ret));
    var _async = __ext_core_get_async_buffer();
    buffer_set_used_size(_async, buffer_get_size(_async));
}
