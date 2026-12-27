// Keep directional cascades fitted to the widest travel view. Magnify only
// the main perspective pass, before rasterization, at native pixel density.
global uniform float travel_magnification;
void travel_projection(inout mat4 projection, uint layers) {
 if (layers == 786431u && abs(projection[3][3]) < .5) {
  projection[0][0] *= travel_magnification;
  projection[1][1] *= travel_magnification;
 }
}
