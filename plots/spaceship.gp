# ============================================================
# SPACECRAFT - BOBBING THROUGH SPACE
# ============================================================

# ------------------------------------------------------------
# PART 1: GRAPH CONFIGURATION
# ------------------------------------------------------------

# General appearance
unset key
unset border
unset tics
unset xlabel
unset ylabel
unset zlabel
unset title

# Plot boundaries
set xrange [-10:10]
set yrange [-10:10]
set zrange [-5:5]

# Rendering
unset pm3d
unset hidden3d
set view 60, 30
set isosamples 60,60
set bmargin at screen 0.0

# Colours
set style line 1 lc rgb "#ffffff" lw 4.5
set style line 2 lc rgb "#ffffff" lw 4.0
set style line 3 lc rgb "#ffffff" lw 4.0

# Mathematical helper: GNUplot has no built-in mod() function
modulo(a,b) = a - b*floor(a/b)

# Ship movement
ship_bob_height = 0.35
ship_bob_speed = 0.045
ship_vertical_position = 0

# Dust movement
dust_speed = 0.3
dust_count = 100
dust_spread = 50

# Engine animation
engine_flicker_speed = 10


# ------------------------------------------------------------
# PART 2: CAMERA CONFIGURATION
# ------------------------------------------------------------

camera_azimuth = 0
camera_base_elevation = 40
camera_scale = 2
camera_zscale = 3
camera_rotation = 0.1
camera_elevation_variation = 20
camera_elevation_speed = 0.1
camera_frame_delay = 0.00
camera_time_step = 0.25


# ------------------------------------------------------------
# PART 3: ANIMATION ENGINE
# ------------------------------------------------------------

t = 0

while (1) {

    # --------------------------------------------------------
    # SHIP BODY
    # --------------------------------------------------------

    ship_vertical_position = \
        ship_bob_height*sin(t*ship_bob_speed)

    # Main hull outline
    set print $Ship
    print 1.8, 0, ship_vertical_position
    print 0.5, 0.65, ship_vertical_position
    print -1.2, 0.55, ship_vertical_position
    print -1.7, 0, ship_vertical_position
    print -1.2, -0.55, ship_vertical_position
    print 0.5, -0.65, ship_vertical_position
    print 1.8, 0, ship_vertical_position
    set print

    # Cockpit
    set print $Cockpit
    print 0.8, 0, ship_vertical_position
    print 0.1, 0.28, ship_vertical_position
    print -0.7, 0.22, ship_vertical_position
    print -0.7, -0.22, ship_vertical_position
    print 0.1, -0.28, ship_vertical_position
    print 0.8, 0, ship_vertical_position
    set print

    # Wings
    set print $Wings
    print -0.8, 0.5, ship_vertical_position
    print -1.6, 1.1, ship_vertical_position
    print -1.1, 0.2, ship_vertical_position
    print ""
    print -0.8, -0.5, ship_vertical_position
    print -1.6, -1.1, ship_vertical_position
    print -1.1, -0.2, ship_vertical_position
    set print

    # --------------------------------------------------------
    # ENGINE FLAMES
    # --------------------------------------------------------

    flame_length = 1.5 + \
        0.25*sin(t*engine_flicker_speed)

    set print $Engine
    print -1.7, 0.0, ship_vertical_position
    print -1.7-flame_length, 0.0, ship_vertical_position
    print ""
    print -1.7, 0.0, ship_vertical_position
    print -1.7-flame_length*0.6, 0.18, ship_vertical_position
    print ""
    print -1.7, 0.0, ship_vertical_position
    print -1.7-flame_length*0.6, -0.18, ship_vertical_position
    set print

    # --------------------------------------------------------
    # SPACE DUST
    # --------------------------------------------------------

    set print $Dust
    do for [i=1:dust_count] {

        # Deterministic pseudo-random starting positions
        x0 = 2.0*modulo(i*73, 197)/197.0*dust_spread-dust_spread/2
        y0 = 2.0*modulo(i*47, 173)/173.0*7-7
        z0 = 2.0*modulo(i*31, 157)/157.0*4-4

        # Move particles across the scene
        x = x0 - dust_speed*t*(0.5+modulo(i,5)*0.3)

        # Wrap particles around the scene
        x = x - 24.0*floor((x+12.0)/24.0)

        print x, y0, z0
    }
    set print

    # --------------------------------------------------------
    # CAMERA
    # --------------------------------------------------------

    elevation = camera_base_elevation + \
        camera_elevation_variation*sin(t*camera_elevation_speed)

    set view elevation,camera_azimuth,camera_scale,camera_zscale

    # --------------------------------------------------------
    # RENDER
    # --------------------------------------------------------

    splot \
        $Dust using 1:2:3 with points \
            pt 7 ps 0.35 lc rgb "#ffffff", \
        $Ship using 1:2:3 with lines ls 1, \
        $Cockpit using 1:2:3 with lines \
            lc rgb "#ffffff" lw 2.0, \
        $Wings using 1:2:3 with lines ls 2, \
        $Engine using 1:2:3 with lines ls 3

    # --------------------------------------------------------
    # TIME
    # --------------------------------------------------------

    t = t + camera_time_step

    camera_azimuth = camera_azimuth + camera_rotation

    if (camera_azimuth >= 360) {
        camera_azimuth = camera_azimuth - 360
    }

    if (camera_azimuth < 0) {
        camera_azimuth = camera_azimuth + 360
    }

    pause camera_frame_delay
}
