# ==============================================================================
# ELITE (1984) - MAMBA 3D HOLOGRAPHIC STARSHIP FLIGHT SIMULATOR (v3)
# Source geometry: mamba.txt
#
# Features:
# 1. 5-facet clean lifting-body wedge hull with translucent holographic shading
# 2. 4-sided translucent 3D exhaust flame pyramid + vector flame ridges & core
# 3. All flight parameters from cobra_mk3-v8.txt:
#    - Pitch elevation oscillation (base_elevation, elevation_variation, elevation_speed)
#    - Continuous heading rotation (rotation_speed, camera_azimuth)
#    - Dual flight physics (vertical bobbing + lateral swaying)
#    - Position offsets (horizontal_offset, vertical_offset, depth_offset)
#    - Screen-wide adjustable starfield space dust (dust_count, dust_speed, dust_size)
# 4. Zero terminal flicker (smooth non-clearing scrolling animation)
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. CONFIGURATION & PARAMETERS
# (All parameters from cobra_mk3-v8.txt preserved with full command-line support)
# ------------------------------------------------------------------------------

# --- A. ROTATION & CAMERA ELEVATION CONTROLS ---
if (exists("camera_rotation")) rotation_speed = camera_rotation
if (!exists("rotation_speed")) rotation_speed = 0.2

if (exists("camera_base_elevation")) base_elevation = camera_base_elevation
if (!exists("base_elevation")) base_elevation = 80.0

if (exists("camera_elevation_variation")) elevation_variation = camera_elevation_variation
if (!exists("elevation_variation")) elevation_variation = 40.0

if (exists("camera_elevation_speed")) elevation_speed = camera_elevation_speed
if (!exists("elevation_speed")) elevation_speed = 0.03

if (exists("camera_scale")) zoom_scale = camera_scale
if (!exists("zoom_scale")) zoom_scale = 4

if (!exists("camera_azimuth")) camera_azimuth = 45.0


# --- B. SHIP POSITION OFFSETS & FLIGHT MOTION ---
if (exists("offset_x")) horizontal_offset = offset_x
if (exists("ship_offset_x")) horizontal_offset = ship_offset_x
if (!exists("horizontal_offset")) horizontal_offset = 0.0

if (exists("offset_z")) vertical_offset = offset_z
if (exists("ship_offset_z")) vertical_offset = ship_offset_z
if (!exists("vertical_offset")) vertical_offset = -20.0

if (exists("offset_y")) depth_offset = offset_y
if (exists("ship_offset_y")) depth_offset = ship_offset_y
if (!exists("depth_offset")) depth_offset = 0.0

if (!exists("ship_bob_height")) ship_bob_height = 20.0
if (!exists("ship_bob_speed"))  ship_bob_speed  = 0.05

if (!exists("ship_sway_width")) ship_sway_width = 15.0
if (!exists("ship_sway_speed")) ship_sway_speed = 0.05


# --- C. SPACE DUST (STARFIELD) CLOUD ---
if (!exists("dust_enabled")) dust_enabled = 1
if (!exists("dust_count"))   dust_count   = 100
if (!exists("dust_speed"))   dust_speed   = 2.0

if (exists("dust_point_size")) dust_size = dust_point_size
if (!exists("dust_size")) dust_size = 1.0

if (!exists("dust_point_type")) dust_point_type = 7  # 7 = filled circle, 1 = '+' crosshair


# --- D. 3D TRANSLUCENT EXHAUST FLAME CONTROLS ---
if (!exists("flame_enabled")) flame_enabled = 1
if (!exists("flame_length"))  flame_length  = 75.0
if (!exists("flame_speed"))   flame_speed   = 1


# --- E. ANIMATION SPEED & GENERAL ---
if (!exists("rotate_ship")) rotate_ship = 1
if (!exists("frame_delay")) frame_delay = 0.01

# ------------------------------------------------------------------------------
# 2. SCENE BOUNDS & STYLING
# ------------------------------------------------------------------------------
unset key
unset border
unset tics
unset xlabel
unset ylabel
unset zlabel
set xyplane at -220

set xrange [-350:350]
set yrange [-350:350]
set zrange [-200:200]

# Depth sorting for 3D translucent surfaces
set pm3d depthorder

# Translucent facet styling with glowing cyan borders
set style fill transparent solid 0.35 border lc rgb "#00ffff"
set pm3d border lc rgb "#00ffff" lw 2.2

hull_color    = "#005588"   # Translucent holographic cyan-blue hull fill
canopy_color  = "#ffffff"   # Cockpit canopy outline
exhaust_color = "#ffaa00"   # Rear engine nozzle frame
flame_color   = "#ff5500"   # Translucent fiery orange flame facets
flame_ridge   = "#ff8800"   # Glowing flame cone ridges
dust_color    = "#d0e8ff"   # Starry cyan space dust particles

# Modulo helper function for wrap-around starfield
modulo(a,b) = a - b*floor(a/b)

# ------------------------------------------------------------------------------
# 3. EMBEDDED GEOMETRY DATA BLOCKS
# Coordinate mapping:
# Column 1 = X (Wingspan, -64 to +64)
# Column 2 = Y (Length, -32 stern to +64 nose)
# Column 3 = Z (Height, -8 belly to +8 spine)
# ------------------------------------------------------------------------------

# 5 Clean Hull Facets (eliminates messy interior diagonal bleed):
$HullFaces << EOD
# Face 0: Underbelly triangle
  0.0  64.0  0.0
-64.0 -32.0 -8.0
 64.0 -32.0 -8.0
  0.0  64.0  0.0

# Face 1: Upper central deck
  0.0  64.0  0.0
 32.0 -32.0  8.0
-32.0 -32.0  8.0
  0.0  64.0  0.0

# Face 2: Port sloping wing upper plate
  0.0  64.0  0.0
-32.0 -32.0  8.0
-64.0 -32.0 -8.0
  0.0  64.0  0.0

# Face 3: Starboard sloping wing upper plate
  0.0  64.0  0.0
 64.0 -32.0 -8.0
 32.0 -32.0  8.0
  0.0  64.0  0.0

# Face 4: Rear transom stern plate
-64.0 -32.0 -8.0
-32.0 -32.0  8.0
 32.0 -32.0  8.0
 64.0 -32.0 -8.0
-64.0 -32.0 -8.0
EOD

# Cockpit Canopy Window Outline (Edges 6-9)
$Canopy << EOD
 -4.0  16.0  4.0
  4.0  16.0  4.0
  8.0  28.0  3.0
 -8.0  28.0  3.0
 -4.0  16.0  4.0
EOD

# Rear Engine Exhaust Nozzle Frame (Edges 16-19)
$Exhaust << EOD
 -8.0 -32.0  4.0
  8.0 -32.0  4.0
  8.0 -32.0 -4.0
 -8.0 -32.0 -4.0
 -8.0 -32.0  4.0
EOD

# Initial default datablocks for static / pre-loop state
$FlameFaces << EOD
 -8.0 -32.0  4.0
  8.0 -32.0  4.0
  0.0 -60.0  0.0
 -8.0 -32.0  4.0

  8.0 -32.0  4.0
  8.0 -32.0 -4.0
  0.0 -60.0  0.0
  8.0 -32.0  4.0

  8.0 -32.0 -4.0
 -8.0 -32.0 -4.0
  0.0 -60.0  0.0
  8.0 -32.0 -4.0

 -8.0 -32.0 -4.0
 -8.0 -32.0  4.0
  0.0 -60.0  0.0
 -8.0 -32.0 -4.0
EOD

$FlameLines << EOD
 -8.0 -32.0  4.0
  0.0 -60.0  0.0

  8.0 -32.0  4.0
  0.0 -60.0  0.0

  8.0 -32.0 -4.0
  0.0 -60.0  0.0

 -8.0 -32.0 -4.0
  0.0 -60.0  0.0

  0.0 -32.0  0.0
  0.0 -68.0  0.0
EOD

$Dust << EOD
0 0 0
EOD


# ------------------------------------------------------------------------------
# 4. RENDER ENGINE / ANIMATION LOOP
# ------------------------------------------------------------------------------
if (rotate_ship == 1) {
    angle = camera_azimuth
    t = 0
    while (1) {
        # Update azimuth angle (rotation around ship)
        angle = angle + rotation_speed
        if (angle >= 360) { angle = angle - 360 }
        if (angle < 0)    { angle = angle + 360 }

        # Oscillate camera elevation up and down
        current_elevation = base_elevation + elevation_variation * sin(t * elevation_speed)
        set view current_elevation, angle, zoom_scale

        # Dynamic flight movement (bobbing along Z, swaying along X)
        ship_bob  = ship_bob_height * sin(t * ship_bob_speed)
        ship_sway = ship_sway_width * cos(t * ship_sway_speed)

        # 1. Generate dynamically moving space dust streaming past across entire viewport
        if (dust_enabled == 1) {
            set print $Dust
            do for [i=1:dust_count] {
                x0 = modulo(i*73 + 17, 251)/251.0 * 700.0 - 350.0
                y0 = modulo(i*47 + 31, 241)/241.0 * 700.0 - 350.0
                z0 = modulo(i*31 + 43, 239)/239.0 * 400.0 - 200.0

                v = 0.5 + modulo(i, 7)*0.15
                y_curr = y0 - dust_speed * t * v
                y_curr = modulo(y_curr + 350.0, 700.0) - 350.0

                print x0, y_curr, z0
            }
            set print
        }

        # 2. Generate 4-sided translucent 3D exhaust flame pyramid facets + ridges
        if (flame_enabled == 1) {
            flame_flicker = sin(t * flame_speed) * 4.0 + cos(t * flame_speed * 1.8) * 2.0
            curr_flame = flame_length + flame_flicker

            # 4 translucent flame pyramid sides (Top, Starboard, Bottom, Port)
            set print $FlameFaces
            print -8.0, -32.0,  4.0
            print  8.0, -32.0,  4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print -8.0, -32.0,  4.0
            print ""
            print  8.0, -32.0,  4.0
            print  8.0, -32.0, -4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print  8.0, -32.0,  4.0
            print ""
            print  8.0, -32.0, -4.0
            print -8.0, -32.0, -4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print  8.0, -32.0, -4.0
            print ""
            print -8.0, -32.0, -4.0
            print -8.0, -32.0,  4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print -8.0, -32.0, -4.0
            set print

            # Glowing vector edge ridges and center core
            set print $FlameLines
            print -8.0, -32.0,  4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print ""
            print  8.0, -32.0,  4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print ""
            print  8.0, -32.0, -4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print ""
            print -8.0, -32.0, -4.0
            print  0.0, -32.0 - curr_flame, 0.0
            print ""
            print  0.0, -32.0,  0.0
            print  0.0, -32.0 - curr_flame * 1.35, 0.0
            set print
        }

        # 3. Unified rendering with offsets applied to all elements
        if (dust_enabled == 1) {
            if (flame_enabled == 1) {
                splot \
                    $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $FlameFaces using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb flame_color, \
                    $FlameLines using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb flame_ridge, \
                    $Canopy     using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb canopy_color, \
                    $Exhaust    using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color
            } else {
                splot \
                    $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $Canopy     using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb canopy_color, \
                    $Exhaust    using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color
            }
        } else {
            if (flame_enabled == 1) {
                splot \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $FlameFaces using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb flame_color, \
                    $FlameLines using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb flame_ridge, \
                    $Canopy     using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb canopy_color, \
                    $Exhaust    using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color
            } else {
                splot \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $Canopy     using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb canopy_color, \
                    $Exhaust    using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color
            }
        }

        t = t + 1
        pause frame_delay
    }
} else {
    set view base_elevation, camera_azimuth, zoom_scale
    if (dust_enabled == 1) {
        set print $Dust
        do for [i=1:dust_count] {
            x0 = modulo(i*73 + 17, 251)/251.0 * 700.0 - 350.0
            y0 = modulo(i*47 + 31, 241)/241.0 * 700.0 - 350.0
            z0 = modulo(i*31 + 43, 239)/239.0 * 400.0 - 200.0
            print x0, y0, z0
        }
        set print
    }

    if (flame_enabled == 1) {
        splot \
            $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
            $HullFaces  using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb hull_color, \
            $FlameFaces using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb flame_color, \
            $FlameLines using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb flame_ridge, \
            $Canopy     using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb canopy_color, \
            $Exhaust    using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb exhaust_color
    } else {
        splot \
            $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
            $HullFaces  using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb hull_color, \
            $Canopy     using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb canopy_color, \
            $Exhaust    using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb exhaust_color
    }
}
