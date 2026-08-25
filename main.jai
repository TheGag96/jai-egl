g_handle_libgl: *void;

main :: () {
  // Adapted from:
  // https://developer.nvidia.com/blog/egl-eye-opengl-visualization-without-x-server/

  // This was necessary for this to work on my Raspberry Pi for some reason.
  setenv("EGL_PLATFORM", "surfaceless", 1);

  egl_load(*egl);

  config_attribs :: EGLint.[
    EGL_SURFACE_TYPE, EGL_PBUFFER_BIT,
    EGL_BLUE_SIZE, 8,
    EGL_GREEN_SIZE, 8,
    EGL_RED_SIZE, 8,
    EGL_DEPTH_SIZE, 24,
    EGL_RENDERABLE_TYPE, EGL_OPENGL_ES2_BIT,  // Or EGL_OPENGL_ES_BIT, EGL_OPENGL_ES3_BIT, or EGL_OPENGL_BIT for desktop
    EGL_NONE
  ];

  pbuffer_width, pbuffer_height :: 1920, 1080;

  pbuffer_attribs :: EGLint.[
    EGL_WIDTH, pbuffer_width,
    EGL_HEIGHT, pbuffer_height,
    EGL_NONE
  ];

  res: EGLBoolean;

  egl_display := eglGetDisplay(EGL_DEFAULT_DISPLAY);
  log("egl_display %", egl_display);
  major, minor: EGLint;
  res = eglInitialize(egl_display, *major, *minor);
  log("eglInitialize %", res);

  num_configs: EGLint;
  egl_cfg: EGLConfig;
  res = eglChooseConfig(egl_display, config_attribs.data, *egl_cfg, 1, *num_configs);
  log("eglChooseConfig %", res);
  log("egl_cfg %", egl_cfg);

  egl_surface := eglCreatePbufferSurface(egl_display, egl_cfg, pbuffer_attribs.data);
  log("egl_surface %", egl_surface);

  res = eglBindAPI(EGL_OPENGL_ES_API);
  log("eglBindAPI %", res);

  context_attribs :: EGLint.[
    EGL_CONTEXT_CLIENT_VERSION, 2,  // For GLES2
    EGL_NONE
  ];

  egl_ctx := eglCreateContext(egl_display, egl_cfg, EGL_NO_CONTEXT, context_attribs.data);
  log("egl_ctx %", egl_ctx);

  res = eglMakeCurrent(egl_display, egl_surface, egl_surface, egl_ctx);
  log("eglMakeCurrent %", res);

  g_handle_libgl = dlopen("libGLESv2.so", RTLD_LAZY | RTLD_LOCAL);  // Or "libGL.so" for desktop GL
  gl_get_proc_address :: (name: *u8) -> *void #c_call {
    result: *void = xx eglGetProcAddress(name);
    if result {
      return result;
    }

    result = dlsym(g_handle_libgl, name);
    return result;
  }
  gl_load(*gl, gl_get_proc_address);

  glClearColor(0, 0.5, 1, 1);
  glClear(GL_DEPTH_BUFFER_BIT | GL_STENCIL_BUFFER_BIT | GL_COLOR_BUFFER_BIT);
  glFinish();

  pixels := NewArray(4 * pbuffer_width * pbuffer_height, u8, initialized = false);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glReadPixels(0, 0, pbuffer_width, pbuffer_height, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data);

  stbi_write_bmp("screen.bmp", pbuffer_width, pbuffer_height, 4, pixels.data);
}

#import "Basic";
#import "EGL";
#import "GL";
#import "POSIX";
#import "stb_image_write";
