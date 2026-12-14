if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_firmata_connect) room_goto(rm_firmata_connect);
    else if (os_browser == browser_not_a_browser) game_end();
}
if (autotest) firmata_autotest_step();
