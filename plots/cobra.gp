# ==============================================================================
# ELITE (1984) - COBRA MK III 3D HOLOGRAPHIC STARSHIP SIMULATOR (v15)
#
# Features:
# 1. Clean, simplified 13-facet hull geometry with holographic semi-opaceness
# 2. Translucent 3D pyramidal twin exhaust flames with dynamic flicker
# 3. Full-screen adjustable starfield space dust (count, speed, size, point type)
# 4. Independent flight physics: vertical bobbing, lateral swaying & 3D offsets
# 5. Continuous rotation & pitch elevation oscillation
# 6. Non-clearing scrolling render engine for zero-flicker animation in terminal
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. PARAMETERS & CONFIGURATION CONTROLS
# (All parameters from cobra_mk3-v8.txt are preserved and fully customizable!)
#
# Override anytime via command line, for example:
#   gnuplot -e "rotation_speed=0; dust_size=2.0; flame_length=45" cobra_mk3-v15.gp
# ------------------------------------------------------------------------------

# --- A. ROTATION & CAMERA ELEVATION CONTROLS ---
# Azimuth continuous spin rate (degrees per frame; set to 0 to lock heading!)
if (exists("camera_rotation")) rotation_speed = camera_rotation
if (!exists("rotation_speed")) rotation_speed = 0.2

# Base camera pitch elevation in degrees
if (exists("camera_base_elevation")) base_elevation = camera_base_elevation
if (!exists("base_elevation")) base_elevation = 80.0

# Elevation oscillation amplitude (+/- degrees around base; set to 0 for fixed elevation!)
if (exists("camera_elevation_variation")) elevation_variation = camera_elevation_variation
if (!exists("elevation_variation")) elevation_variation = 50.0

# Elevation oscillation speed (pitch undulation frequency)
if (exists("camera_elevation_speed")) elevation_speed = camera_elevation_speed
if (!exists("elevation_speed")) elevation_speed = 0.03

# Camera zoom scale
if (exists("camera_scale")) zoom_scale = camera_scale
if (!exists("zoom_scale")) zoom_scale = 3.5

# Camera initial heading / azimuth angle (0 to 360)
if (!exists("camera_azimuth")) camera_azimuth = 45.0


# --- B. SHIP POSITION OFFSETS & FLIGHT MOTION ---
# Horizontal offset (lateral shift along X axis: positive = right, negative = left)
if (exists("offset_x")) horizontal_offset = offset_x
if (exists("ship_offset_x")) horizontal_offset = ship_offset_x
if (!exists("horizontal_offset")) horizontal_offset = 0.0

# Vertical offset (altitude shift along Z axis: positive = up, negative = down)
if (exists("offset_z")) vertical_offset = offset_z
if (exists("ship_offset_z")) vertical_offset = ship_offset_z
if (!exists("vertical_offset")) vertical_offset = -20.0

# Longitudinal depth offset along Y axis (positive = forward, negative = aft)
if (exists("offset_y")) depth_offset = offset_y
if (exists("ship_offset_y")) depth_offset = ship_offset_y
if (!exists("depth_offset")) depth_offset = 0.0

# Vertical bobbing amplitude in units (set to 0 to disable vertical motion)
if (!exists("ship_bob_height")) ship_bob_height = 20.0
# Vertical bobbing speed / frequency
if (!exists("ship_bob_speed"))  ship_bob_speed  = 0.05

# Horizontal lateral swaying amplitude in units (set to 0 to disable lateral sway)
if (!exists("ship_sway_width")) ship_sway_width = 20.0
# Horizontal lateral swaying speed / frequency
if (!exists("ship_sway_speed")) ship_sway_speed = 0.05


# --- C. SPACE DUST (STARFIELD) CLOUD ---
# Set to 0 to disable space dust entirely
if (!exists("dust_enabled"))    dust_enabled    = 1

# Number of starfield particles flying past (covers entire screen)
if (!exists("dust_count"))      dust_count      = 100

# Forward flight speed (speed particles stream backwards past ship)
if (!exists("dust_speed"))      dust_speed      = 3.0

# Starfield particle point size (e.g. 0.5 fine, 1.0 standard, 2.0+ chunky retro pixels)
if (exists("dust_point_size"))  dust_size       = dust_point_size
if (!exists("dust_size"))       dust_size       = 100.0

# Starfield particle point type (7 = filled circles, 1 = '+' crosshair stars)
if (!exists("dust_point_type")) dust_point_type = 7


# --- D. ANIMATED 3D TWIN EXHAUST FLAMES ---
# Set to 0 to disable exhaust flames
if (!exists("flame_enabled"))   flame_enabled   = 1

# Base length of the flickering exhaust plumes
if (!exists("flame_length"))    flame_length    = 75.0

# Flame flicker oscillation speed
if (!exists("flame_speed"))     flame_speed     = 1


# --- E. ANIMATION SPEED & GENERAL ---
# Set rotate_ship = 0 for a static interactive 3D model
if (!exists("rotate_ship"))     rotate_ship     = 1
if (!exists("frame_delay"))     frame_delay     = 0.01

# ------------------------------------------------------------------------------
# 2. SCENE SETUP & STYLING
# ------------------------------------------------------------------------------
unset key
unset border
unset tics
unset xlabel
unset ylabel
unset zlabel
set xyplane at -220

# Viewport boundaries covering the ship and screen-wide starfield
set xrange [-350:350]
set yrange [-350:350]
set zrange [-200:200]

# Depth sorting for 3D surfaces
set pm3d depthorder

# Translucent facet fill with cyan wireframe borders
set style fill transparent solid 0.35 border lc rgb "#800080"
set pm3d border lc rgb "#ffffff" lw 3

hull_color    = "#3d3040"   # Translucent holographic cyan-blue hull plates
flame_color   = "#ff5500"   # Translucent fiery orange 3D flame facets
exhaust_color = "#ffaa00"   # Rear twin engine exhausts amber
laser_color   = "#ffffff"   # Pulse laser red
dust_color    = "#ffffff"   # Space dust particles (pale starry cyan)

modulo(a,b) = a - b*floor(a/b)

# ------------------------------------------------------------------------------
# 3. EMBEDDED COBRA MK III GEOMETRY
# Simplified into 13 clean, planar hull facets (no internal/underside line clutter)
# ------------------------------------------------------------------------------

$HullFaces << EOD
# Face 0: Front nose wedge
  32.0  76.0   0.0
 -32.0  76.0   0.0
   0.0  24.0  26.0
  32.0  76.0   0.0

# Face 1: Port canopy deck
 -32.0  76.0   0.0
 -88.0 -40.0  16.0
   0.0  24.0  26.0
 -32.0  76.0   0.0

# Face 2: Starboard canopy deck
  32.0  76.0   0.0
   0.0  24.0  26.0
  88.0 -40.0  16.0
  32.0  76.0   0.0

# Face 3: Port forward upper wing
 -32.0  76.0   0.0
-120.0  -8.0  -3.0
 -88.0 -40.0  16.0
 -32.0  76.0   0.0

# Face 4: Starboard forward upper wing
  32.0  76.0   0.0
  88.0 -40.0  16.0
 120.0  -8.0  -3.0
  32.0  76.0   0.0

# Face 5: Port dorsal spine
   0.0  24.0  26.0
   0.0 -40.0  26.0
 -88.0 -40.0  16.0
   0.0  24.0  26.0

# Face 6: Starboard dorsal spine
   0.0  24.0  26.0
  88.0 -40.0  16.0
   0.0 -40.0  26.0
   0.0  24.0  26.0

# Face 7: Port wingtip bevel
-120.0  -8.0  -3.0
-128.0 -40.0  -8.0
 -88.0 -40.0  16.0
-120.0  -8.0  -3.0

# Face 8: Starboard wingtip bevel
 120.0  -8.0  -3.0
  88.0 -40.0  16.0
 128.0 -40.0  -8.0
 120.0  -8.0  -3.0

# Face 9: Rear transom plate
   0.0 -40.0  26.0
  88.0 -40.0  16.0
 128.0 -40.0  -8.0
  32.0 -40.0 -24.0
 -32.0 -40.0 -24.0
-128.0 -40.0  -8.0
 -88.0 -40.0  16.0
   0.0 -40.0  26.0

# Face 10: Port belly
 -32.0  76.0   0.0
-120.0  -8.0  -3.0
-128.0 -40.0  -8.0
 -32.0 -40.0 -24.0
 -32.0  76.0   0.0

# Face 11: Center belly
  32.0  76.0   0.0
 -32.0  76.0   0.0
 -32.0 -40.0 -24.0
  32.0 -40.0 -24.0
  32.0  76.0   0.0

# Face 12: Starboard belly
  32.0  76.0   0.0
  32.0 -40.0 -24.0
 128.0 -40.0  -8.0
 120.0  -8.0  -3.0
  32.0  76.0   0.0
EOD

# Twin Rear Engine Exhaust Nozzle Outlines
$Exhausts << EOD
# Port nozzle
-36.0 -40.0   8.0
 -8.0 -40.0  12.0
 -8.0 -40.0 -16.0
-36.0 -40.0 -12.0
-36.0 -40.0   8.0

# Starboard nozzle
  8.0 -40.0  12.0
 36.0 -40.0   8.0
 36.0 -40.0 -12.0
  8.0 -40.0 -16.0
  8.0 -40.0  12.0
EOD

# Nose Pulse Laser
$Laser << EOD
  0.0  76.0   0.0
  0.0  90.0   0.0
EOD

# Initial default flame datablock definition
fl = 30.0
$FlameFaces << EOD
# Port flame
-36.0 -40.0   8.0
 -8.0 -40.0  12.0
-22.0 -40.0 - fl  -2.0
-36.0 -40.0   8.0

 -8.0 -40.0  12.0
 -8.0 -40.0 -16.0
-22.0 -40.0 - fl  -2.0
 -8.0 -40.0  12.0

 -8.0 -40.0 -16.0
-36.0 -40.0 -12.0
-22.0 -40.0 - fl  -2.0
 -8.0 -40.0 -16.0

-36.0 -40.0 -12.0
-36.0 -40.0   8.0
-22.0 -40.0 - fl  -2.0
-36.0 -40.0 -12.0

# Starboard flame
  8.0 -40.0  12.0
 36.0 -40.0   8.0
 22.0 -40.0 - fl  -2.0
  8.0 -40.0  12.0

 36.0 -40.0   8.0
 36.0 -40.0 -12.0
 22.0 -40.0 - fl  -2.0
 36.0 -40.0   8.0

 36.0 -40.0 -12.0
  8.0 -40.0 -16.0
 22.0 -40.0 - fl  -2.0
 36.0 -40.0 -12.0

  8.0 -40.0 -16.0
  8.0 -40.0  12.0
 22.0 -40.0 - fl  -2.0
  8.0 -40.0 -16.0
EOD

# Initial default dust datablock definition
set print $Dust
do for [i=1:dust_count] {
    x0 = modulo(i*73 + 17, 251)/251.0 * 700.0 - 350.0
    y0 = modulo(i*47 + 31, 241)/241.0 * 700.0 - 350.0
    z0 = modulo(i*31 + 43, 239)/239.0 * 400.0 - 200.0
    print x0, y0, z0
}
set print

# ------------------------------------------------------------------------------
# 4. ANIMATION ENGINE / RENDER LOOP
# ------------------------------------------------------------------------------
if (rotate_ship == 1) {
    angle = camera_azimuth
    t = 0
    while (1) {
        # Update azimuth rotation angle
        angle = angle + rotation_speed
        if (angle >= 360) { angle = angle - 360 }
        if (angle < 0)    { angle = angle + 360 }

        # Oscillating pitch elevation
        current_elevation = base_elevation + elevation_variation * sin(t * elevation_speed)
        set view current_elevation, angle, zoom_scale

        # Dynamic flight movement (vertical bobbing along Z, lateral swaying along X)
        ship_bob  = ship_bob_height * sin(t * ship_bob_speed)
        ship_sway = ship_sway_width * cos(t * ship_sway_speed)

        # 1. Update space dust particles streaming backwards across viewport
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

        # 2. Update dynamic 3D exhaust flame pyramids with dual-frequency flicker
        if (flame_enabled == 1) {
            flame_flicker = sin(t * flame_speed) * 6.0 + cos(t * flame_speed * 1.8) * 3.0
            curr_flame = flame_length + flame_flicker

            set print $FlameFaces
            # Port flame pyramid (4 facets)
            print -36.0, -40.0,  8.0
            print  -8.0, -40.0, 12.0
            print -22.0, -40.0 - curr_flame, -2.0
            print -36.0, -40.0,  8.0
            print ""
            print  -8.0, -40.0, 12.0
            print  -8.0, -40.0, -16.0
            print -22.0, -40.0 - curr_flame, -2.0
            print  -8.0, -40.0, 12.0
            print ""
            print  -8.0, -40.0, -16.0
            print -36.0, -40.0, -12.0
            print -22.0, -40.0 - curr_flame, -2.0
            print  -8.0, -40.0, -16.0
            print ""
            print -36.0, -40.0, -12.0
            print -36.0, -40.0,   8.0
            print -22.0, -40.0 - curr_flame, -2.0
            print -36.0, -40.0, -12.0
            print ""

            # Starboard flame pyramid (4 facets)
            print   8.0, -40.0, 12.0
            print  36.0, -40.0,  8.0
            print  22.0, -40.0 - curr_flame, -2.0
            print   8.0, -40.0, 12.0
            print ""
            print  36.0, -40.0,  8.0
            print  36.0, -40.0, -12.0
            print  22.0, -40.0 - curr_flame, -2.0
            print  36.0, -40.0,  8.0
            print ""
            print  36.0, -40.0, -12.0
            print   8.0, -40.0, -16.0
            print  22.0, -40.0 - curr_flame, -2.0
            print  36.0, -40.0, -12.0
            print ""
            print   8.0, -40.0, -16.0
            print   8.0, -40.0,  12.0
            print  22.0, -40.0 - curr_flame, -2.0
            print   8.0, -40.0, -16.0
            set print
        }

        # 3. Render scene with unified 3D depth-buffered translucency
        if (dust_enabled == 1) {
            if (flame_enabled == 1) {
                splot \
                    $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $FlameFaces using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb flame_color, \
                    $Exhausts   using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color, \
                    $Laser      using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 3.0 lc rgb laser_color
            } else {
                splot \
                    $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $Exhausts   using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color, \
                    $Laser      using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 3.0 lc rgb laser_color
            }
        } else {
            if (flame_enabled == 1) {
                splot \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $FlameFaces using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb flame_color, \
                    $Exhausts   using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color, \
                    $Laser      using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 3.0 lc rgb laser_color
            } else {
                splot \
                    $HullFaces  using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with polygons fc rgb hull_color, \
                    $Exhausts   using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 2.2 lc rgb exhaust_color, \
                    $Laser      using ($1 + horizontal_offset + ship_sway):($2 + depth_offset):($3 + vertical_offset + ship_bob) with lines lw 3.0 lc rgb laser_color
            }
        }

        t = t + 1
        pause frame_delay
    }
} else {
    set view base_elevation, camera_azimuth, zoom_scale
    if (dust_enabled == 1) {
        if (flame_enabled == 1) {
            splot \
                $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
                $HullFaces  using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb hull_color, \
                $FlameFaces using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb flame_color, \
                $Exhausts   using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb exhaust_color, \
                $Laser      using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 3.0 lc rgb laser_color
        } else {
            splot \
                $Dust       using 1:2:3 with points pt dust_point_type ps dust_size lc rgb dust_color, \
                $HullFaces  using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb hull_color, \
                $Exhausts   using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb exhaust_color, \
                $Laser      using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 3.0 lc rgb laser_color
        }
    } else {
        if (flame_enabled == 1) {
            splot \
                $HullFaces  using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb hull_color, \
                $FlameFaces using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb flame_color, \
                $Exhausts   using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb exhaust_color, \
                $Laser      using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 3.0 lc rgb laser_color
        } else {
            splot \
                $HullFaces  using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with polygons fc rgb hull_color, \
                $Exhausts   using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 2.2 lc rgb exhaust_color, \
                $Laser      using ($1 + horizontal_offset):($2 + depth_offset):($3 + vertical_offset) with lines lw 3.0 lc rgb laser_color
        }
    }
}
