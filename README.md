# EGL bindings for Jai (with example)

These are bindings for the [EGL library](https://www.khronos.org/egl/). I used `Bindings_Generator` to make the initial file then modified it so that all of the procedures are function pointers that can be loaded manually using a function called `egl_load`, instead of linking directly against `libEGL.so` and creating a shared library dependency. This is much like how the `GL` module works.

Also included is an example program (based on [this great Nvidia blog post](https://developer.nvidia.com/blog/egl-eye-opengl-visualization-without-x-server/)) that loads EGL and GL without using X11/GLX, creates a pixel buffer, clears it to blue, gets the pixels, and writes the result out to a bitmap. You can thus use this to render images with the GPU without a window or even a screen. This also compiles and runs on a Raspberry Pi using my [Jai module patches](https://github.com/TheGag96/raspberry-jai).

Enjoy!