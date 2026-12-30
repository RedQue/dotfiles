
# GRAVITATIONAL POTENTIAL WELL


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
set zrange [-10:1]

# Gravity parameters
G = 1.0
M = 10.0
epsilon = 1.5

# Central mass
central_size = 15.0
central_z = -5

# Orbiting object 1
orbit_radius1 = 4.0
orbit_speed1 = 0.08
orbit_size1 = 2.5

# Orbiting object 2
orbit_radius2 = 7.0
orbit_speed2 = 0.045
orbit_size2 = 2.0

# Mesh density
set isosamples 20,20

# Rendering style
unset pm3d
#unset hidden3d

set style line 1 lc rgb "#ffffff" lw 2
set bmargin at screen 0.0


# ------------------------------------------------------------
# GRAPH MATHEMATICS
# ------------------------------------------------------------

graph_vertical_offset = -3

# Distance from centre
r(x,y) = sqrt(x*x + y*y)

# Gravitational potential
potential(x,y) = \
    -G*M/sqrt(x*x + y*y + epsilon*epsilon) \
    + graph_vertical_offset


# ------------------------------------------------------------
# ORBITAL MATHEMATICS
# ------------------------------------------------------------

# Object 1 position
orbit_x1(t) = orbit_radius1*cos(orbit_speed1*t)
orbit_y1(t) = orbit_radius1*sin(orbit_speed1*t)

orbit_z1(t) = \
    potential(orbit_x1(t),orbit_y1(t)) + 0.3


# Object 2 position
orbit_x2(t) = orbit_radius2*cos(orbit_speed2*t + 1.5)
orbit_y2(t) = orbit_radius2*sin(orbit_speed2*t + 1.5)

orbit_z2(t) = \
    potential(orbit_x2(t),orbit_y2(t)) + 0.3


# ------------------------------------------------------------
# ORBITAL TRAJECTORIES
# ------------------------------------------------------------

# Orbit 1
set print $Orbit1

do for [i=0:360] {
    a = i*pi/180

    print orbit_radius1*cos(a), \
          orbit_radius1*sin(a), \
          potential(orbit_radius1*cos(a),orbit_radius1*sin(a)) + 0.3
}

set print

# Orbit 2
set print $Orbit2

do for [i=0:360] {
    a = i*pi/180

    print orbit_radius2*cos(a), \
          orbit_radius2*sin(a), \
          potential(orbit_radius2*cos(a),orbit_radius2*sin(a)) + 0.3
}

set print


# ------------------------------------------------------------
# PART 2: CAMERA CONFIGURATION
# ------------------------------------------------------------

# Camera position
camera_azimuth = 30
camera_base_elevation = 50

# Camera scaling
camera_scale = 1.3
camera_zscale = 1.0

# Camera rotation
camera_rotation = 0.1

# Vertical camera movement
camera_elevation_variation = 25
camera_elevation_speed = 0.02


# Animation timing
camera_frame_delay = 0.00
camera_time_step = 0.25


# ------------------------------------------------------------
# PART 3: ANIMATION ENGINE
# ------------------------------------------------------------

t = 0

while (1) {

    # Calculate camera elevation
    elevation = camera_base_elevation + \
        camera_elevation_variation*sin(t*camera_elevation_speed)

    # Apply camera settings
    set view elevation,camera_azimuth,camera_scale,camera_zscale

    # Render graph
    splot \
        potential(x,y) with lines ls 1, \
        $Orbit1 using 1:2:3 with lines lc rgb "#ffffff" lw 1.5, \
        $Orbit2 using 1:2:3 with lines lc rgb "#FFFFFF" lw 1.5, \
        '+' using (0):(0):(central_z) \
            with points pt 7 ps central_size lc rgb "#ffffff", \
        '+' using (orbit_x1(t)):(orbit_y1(t)):(orbit_z1(t)) \
            with points pt 7 ps orbit_size1 lc rgb "#ffffff", \
        '+' using (orbit_x2(t)):(orbit_y2(t)):(orbit_z2(t)) \
            with points pt 7 ps orbit_size2 lc rgb "#FFFFFF"

    # Advance animation
    t = t + camera_time_step

    # Rotate camera
    camera_azimuth = camera_azimuth + camera_rotation
    if (camera_azimuth >= 360) {
        camera_azimuth = camera_azimuth - 360
    }

    if (camera_azimuth < 0) {
        camera_azimuth = camera_azimuth + 360
    }

    pause camera_frame_delay
}

