
# Title = Ripples

# 1: GRAPH CONFIGURATION
# ------------------------------------------------------------

# General appearance
unset key
unset border
unset tics
unset xlabel
unset ylabel
unset zlabel
unset title
unset colorbox

# Plot boundaries
set xrange [-10:10]
set yrange [-10:10]
set zrange [-1:1]

# Wave parameters
A = 0.5              # Amplitude
k = 1.0              # Density
v = 0.1              # Velocity
d = 0.3              # Dampening

graph_vertical_offset = -0.08

# Mesh density
set isosamples 30,30

# Rendering style
mesh_color = "#FFFFFF"
mesh_width = 3.0

unset pm3d
set hidden3d

set bmargin at screen 0.0

# Graph mathematics
r(x,y) = sqrt(x*x + y*y)
wave(x,y,t) = graph_vertical_offset + A*exp(-d*r(x,y))*sin(k*r(x,y)-v*t)


# 2: CAMERA CONFIGURATION
# ------------------------------------------------------------

# Camera position
camera_azimuth = 30
camera_base_elevation = 60

# Camera scaling
camera_scale = 1.3
camera_zscale = 2.6

# Camera rotation
camera_rotation = 0.1

# Vertical camera movement
camera_elevation_variation = 10
camera_elevation_speed = 0.03

# Animation timing
camera_frame_delay = 0.00
camera_time_step = 0.25


# 3: ANIMATION ENGINE
# ------------------------------------------------------------

t = 0

while (1) {

    # Calculate camera elevation
    elevation = camera_base_elevation + \
        camera_elevation_variation*sin(t*camera_elevation_speed)

    # Apply camera settings
    set view elevation,camera_azimuth,camera_scale,camera_zscale

    # Render graph
    splot wave(x,y,t) with lines lc rgb mesh_color lw mesh_width

    # Advance animation
    t = t + camera_time_step

    # Rotate camera
    camera_azimuth = camera_azimuth + camera_rotation

    # Keep azimuth within 0-360 degrees
    if (camera_azimuth >= 360) {
        camera_azimuth = camera_azimuth - 360
    }

    if (camera_azimuth < 0) {
        camera_azimuth = camera_azimuth + 360
    }

    pause camera_frame_delay
}

