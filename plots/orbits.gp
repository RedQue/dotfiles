
# Title = Three Body Orbital Animation

# 1: GRAPH CONFIGURATION
# ------------------------------------------------------------

unset key
unset border
unset tics
unset xlabel
unset ylabel
unset zlabel
unset title
unset colorbox

set parametric
set urange [0:2*pi]
set vrange [0:pi]

set xrange [-8:8]
set yrange [-8:8]
set zrange [-8:8]

set samples 100
set isosamples 25, 15

set size square
set view equal xyz

# Explicit mesh appearance
mesh_color = "#FFFFFF"
mesh_width = 3

# Keep rear mesh lines hidden
unset pm3d
set hidden3d

set bmargin at screen 0.0


# 2: ORBITAL PARAMETERS
# ------------------------------------------------------------

# Planet 1
a1 = 2.0
e1 = 0.10
inc1 = 12*pi/180
node1 = 0*pi/180
phase1 = 0.8
speed1 = 0.035
radius1 = 0.22

# Planet 2
a2 = 3.0
e2 = 0.18
inc2 = 28*pi/180
node2 = 65*pi/180
phase2 = 2.0
speed2 = 0.020
radius2 = 0.32

# Planet 3
a3 = 4.0
e3 = 0.08
inc3 = 28*pi/180
node3 = 130*pi/180
phase3 = 4.2
speed3 = 0.012
radius3 = 0.27

# Central star
star_radius = 0.65


# 3: ORBITAL MATHEMATICS
# ------------------------------------------------------------

b1 = a1*sqrt(1-e1*e1)
b2 = a2*sqrt(1-e2*e2)
b3 = a3*sqrt(1-e3*e3)

# Planet 1 orbit
x1(u) = a1*(cos(u)-e1)*cos(node1) \
        - b1*sin(u)*sin(node1)*cos(inc1)

y1(u) = a1*(cos(u)-e1)*sin(node1) \
        + b1*sin(u)*cos(node1)*cos(inc1)

z1(u) = b1*sin(u)*sin(inc1)

# Planet 2 orbit
x2(u) = a2*(cos(u)-e2)*cos(node2) \
        - b2*sin(u)*sin(node2)*cos(inc2)

y2(u) = a2*(cos(u)-e2)*sin(node2) \
        + b2*sin(u)*cos(node2)*cos(inc2)

z2(u) = b2*sin(u)*sin(inc2)

# Planet 3 orbit
x3(u) = a3*(cos(u)-e3)*cos(node3) \
        - b3*sin(u)*sin(node3)*cos(inc3)

y3(u) = a3*(cos(u)-e3)*sin(node3) \
        + b3*sin(u)*cos(node3)*cos(inc3)

z3(u) = b3*sin(u)*sin(inc3)


# 4: ORBITAL TRAJECTORIES
# ------------------------------------------------------------

set print $Orbit1
do for [i=0:360] {
    u = i*pi/180
    print x1(u),y1(u),z1(u)
}
set print

set print $Orbit2
do for [i=0:360] {
    u = i*pi/180
    print x2(u),y2(u),z2(u)
}
set print

set print $Orbit3
do for [i=0:360] {
    u = i*pi/180
    print x3(u),y3(u),z3(u)
}
set print


# 5: CAMERA CONFIGURATION
# ------------------------------------------------------------

camera_azimuth = 30
camera_base_elevation = 90

camera_rotation = 0.1

# Elevation oscillation
camera_elevation_variation = 15
camera_elevation_speed = 0.01

camera_scale = 5
camera_zscale = 1.0

camera_frame_delay = 0.01
camera_time_step = 0.5


# 6: ANIMATION ENGINE
# ------------------------------------------------------------

t = 0

while (1) {

    # Calculate orbital positions
    p1 = phase1 + speed1*t
    p2 = phase2 + speed2*t
    p3 = phase3 + speed3*t

    cx1 = x1(p1)
    cy1 = y1(p1)
    cz1 = z1(p1)

    cx2 = x2(p2)
    cy2 = y2(p2)
    cz2 = z2(p2)

    cx3 = x3(p3)
    cy3 = y3(p3)
    cz3 = z3(p3)


    # Calculate camera elevation
    camera_elevation = camera_base_elevation \
        + camera_elevation_variation \
        * sin(t*camera_elevation_speed)


    # Apply camera settings
    set view camera_elevation,camera_azimuth, \
        camera_scale,camera_zscale

    set view equal xyz


    # Render orbital system
    splot \
        $Orbit1 using 1:2:3 with lines lc rgb mesh_color lw mesh_width, \
        $Orbit2 using 1:2:3 with lines lc rgb mesh_color lw mesh_width, \
        $Orbit3 using 1:2:3 with lines lc rgb mesh_color lw mesh_width, \
        \
        star_radius*cos(u)*sin(v), \
        star_radius*sin(u)*sin(v), \
        star_radius*cos(v) \
            with lines lc rgb mesh_color lw mesh_width, \
        \
        cx1+radius1*cos(u)*sin(v), \
        cy1+radius1*sin(u)*sin(v), \
        cz1+radius1*cos(v) \
            with lines lc rgb mesh_color lw mesh_width, \
        \
        cx2+radius2*cos(u)*sin(v), \
        cy2+radius2*sin(u)*sin(v), \
        cz2+radius2*cos(v) \
            with lines lc rgb mesh_color lw mesh_width, \
        \
        cx3+radius3*cos(u)*sin(v), \
        cy3+radius3*sin(u)*sin(v), \
        cz3+radius3*cos(v) \
            with lines lc rgb mesh_color lw mesh_width


    # Advance simulation time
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

