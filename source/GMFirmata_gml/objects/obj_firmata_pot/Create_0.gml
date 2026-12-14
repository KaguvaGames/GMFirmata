/// Potentiometer: a knob on A0 moves a ship
session = -1;
pin = -1;
ship_x = 640;
last_x = ship_x;
knob = 0.5;         // the simulated board's knob
stars = [];
repeat (60) array_push(stars, [random_range(76, 1204), random(330), random_range(0.5, 2.5)]);
