AT_COMPILE_TIME :: true;

#if AT_COMPILE_TIME {
  #run {
    set_build_options_dc(.{do_output = false});
    if !generate_bindings() {
      compiler_set_workspace_status(.FAILED);
    }
  };
} else {
  #import "System";

  main :: () {
    set_working_directory(path_strip_filename(get_path_of_running_executable()));
    if !generate_bindings() {
      exit(1);
    }
  }
}

generate_bindings :: () -> bool {
  result := true;

  output_filename: string;
  options: Generate_Bindings_Options;

  // I had to modify the module after generating bindings to support late loading the functions, so let's not stomp on
  // that work. Hopefully, we won't need to do this again.
  {
    using options;
    options = .{};

    old_working_dir := get_working_directory();
    set_working_directory("modules/EGL");
    defer set_working_directory(old_working_dir);

    // @TODO: Get these options by using cflags if we can.
    // THe command `pkg-config --cflags --libs libpipewire-0.3` returned:
    // -D_REENTRANT -I/usr/include/pipewire-0.3 -I/usr/include/spa-0.2 -lpipewire-0.3

    output_filename = "generated.jai";

    array_add(*system_libraries, .{filename = "libEGL"});

    array_add(
      *source_files,
      "egl.c",
    );

    array_add(
      *path_fragments_to_treat_as_non_system_paths,
      "egl.h",
      "eglext.h",
      "eglplatform.h",
      "khrplatform.h",
    );

    array_add(
      *system_types_to_include,
      "EGLint",
      "khronos_int32_t",
      "khronos_utime_nanoseconds_t",
      "khronos_uint64_t",
      "EGLNativeDisplayType",
      "EGLNativePixmapType",
    );

    add_generator_command               = false;
    alias_original_enum_names           = false;
    generate_compile_time_struct_checks = false;
    generate_library_declarations       = false;
    strip_flags                        &= ~.SYMBOLS_WITH_UNKNOWN_FOREIGN_LIBS;

    print("Generating EGL bindings...\n");
    result = result && generate_one_binding(options, output_filename);
  }

  return result;
}

generate_one_binding :: (options: Generate_Bindings_Options, output_filename: string) -> bool {
  bindings_builder, success := generate_bindings(options, log_results = true);
  if !success return false;

  success = write_entire_file(output_filename, builder_to_string(*bindings_builder));
  if !success {
    log_error("Could not write generated output to \"%\"\n", output_filename);
    return false;
  }
  log("\nOK! generated '%'\n", output_filename);

  return true;
}

#import "Basic";
#import "Bindings_Generator";
#import "Compiler";
#import "Debug";
#import "File";
#import "String";

#if OS == .WINDOWS {
  #import "Windows";
}
else {
  #import "POSIX";
}