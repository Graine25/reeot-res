# reeot_add_package(<name> [PICTURES])
#   Makes packages/<name>.manifest. Its files are looked for in packages/, in the game and in the
#   metadata. When the game or the metadata is not there, the package is left out. With PICTURES its
#   textures become plain pictures in a pack.
#
# reeot_add_pictures(<name> [<picture> <path in the pack> <levels>]...)
#   Makes a pack of pictures, each with so many levels of detail.
#
# reeot_finish_packages()
#   Adds the target reeot_res with all of them. REEOT_MISSING_PACKAGES, a global property, has the
#   names of those that were left out. Each one also has a target, reeot_res_<name>.

set(reeot_recipes "${CMAKE_CURRENT_SOURCE_DIR}/packages")
set(reeot_metadata_files achievements.toml icons)
set(reeot_outputs "")
set_property(GLOBAL PROPERTY REEOT_MISSING_PACKAGES "")

# A package of the game is a .pak or a .pkz, whatever a manifest says.
function (reeot_find_game_file name result)
  cmake_path(GET name STEM stem)
  unset(game_file)  # one that has a value is not looked for
  find_file(
    game_file
    NAMES ${stem}.pak ${stem}.pkz
    PATHS "${REEOT_GAME_DATA}"
    PATH_SUFFIXES Data game/Data
    NO_CACHE NO_DEFAULT_PATH
  )
  if (NOT game_file)
    set(game_file "")
  endif ()
  set(${result} "${game_file}" PARENT_SCOPE)
endfunction ()

# What a manifest needs: the files it names, and everything in its folders.
function (reeot_read_manifest manifest result result_missing)
  file(READ "${manifest}" text)
  string(REGEX REPLACE "#[^\n]*" "" text "${text}")
  string(REGEX MATCHALL "[^ \t\r\n=]+\\.(pak|pkz|png|dds|txt|toml)" files "${text}")
  string(REGEX MATCHALL "(atlas( +[^ \n]+)|buttons( +[^ \n]+)( +[^ \n]+)( +[^ \n]+))( +[^ \n]+)( +[^ \n]+)"
         folders "${text}"
  )
  list(TRANSFORM folders REPLACE "^.* " "")
  list(REMOVE_DUPLICATES files)
  set(found "")
  set(missing "")
  foreach (file IN LISTS files folders)
    set(path "${reeot_recipes}/${file}")
    if (file MATCHES "\\.(pak|pkz)$")
      reeot_find_game_file("${file}" path)
    elseif (NOT EXISTS "${path}")
      if (NOT file IN_LIST reeot_metadata_files)
        message(FATAL_ERROR "${manifest} names ${file}, which is not there")
      endif ()
      set(path "${REEOT_METADATA_DIR}/${file}")
    endif ()
    if (NOT path OR NOT EXISTS "${path}")
      string(REGEX REPLACE "\\.(pak|pkz)$" "" file "${file}")
      list(APPEND missing "${file}")
    elseif (IS_DIRECTORY "${path}")
      file(GLOB_RECURSE pictures CONFIGURE_DEPENDS "${path}/*.png" "${path}/*.dds")
      list(APPEND found ${pictures})
    else ()
      list(APPEND found "${path}")
    endif ()
  endforeach ()
  set(${result} "${found}" PARENT_SCOPE)
  set(${result_missing} "${missing}" PARENT_SCOPE)
endfunction ()

macro (reeot_add_output name)
  add_custom_target(reeot_res_${name} DEPENDS "${REEOT_PACKAGE_DIR}/${name}.pkz")
  list(APPEND reeot_outputs "${REEOT_PACKAGE_DIR}/${name}.pkz")
  set(reeot_outputs "${reeot_outputs}" PARENT_SCOPE)
endmacro ()

function (reeot_add_package name)
  cmake_parse_arguments(PARSE_ARGV 1 arg "PICTURES" "" "")
  set(manifest "${reeot_recipes}/${name}.manifest")
  set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${manifest}")
  reeot_read_manifest("${manifest}" files missing)
  if (missing)
    list(JOIN missing ", " missing)
    message(STATUS "Left out: ${name}.pkz, which needs ${missing}")
    set_property(GLOBAL APPEND PROPERTY REEOT_MISSING_PACKAGES ${name})
    # One from an earlier build would be taken for a new one. In a folder of somebody else it stays.
    cmake_path(IS_PREFIX CMAKE_BINARY_DIR "${REEOT_PACKAGE_DIR}" NORMALIZE is_ours)
    if (is_ours)
      file(REMOVE "${REEOT_PACKAGE_DIR}/${name}.pkz")
    endif ()
    return()
  endif ()
  # Ninja does not notice when a picture is gone, so the list of them is an input too.
  set(inputs "${CMAKE_CURRENT_BINARY_DIR}/${name}.inputs")
  file(CONFIGURE OUTPUT "${inputs}" CONTENT "${files}\n" @ONLY)

  set(folders "")
  foreach (file IN LISTS files)
    if (file MATCHES "\\.(pak|pkz)$")
      cmake_path(GET file PARENT_PATH folder)
      list(APPEND folders --paks "${folder}")
      break()
    endif ()
  endforeach ()
  set(output "${REEOT_PACKAGE_DIR}/${name}.pkz")
  set(made "${output}")
  if (arg_PICTURES)
    set(made "${CMAKE_CURRENT_BINARY_DIR}/pictures/${name}.pkz")
  endif ()
  cmake_path(GET made PARENT_PATH made_folder)
  add_custom_command(
    OUTPUT "${made}"
    COMMAND ${CMAKE_COMMAND} -E make_directory "${made_folder}"
    COMMAND pkztool make "${manifest}" "${made}" ${folders} --paks "${REEOT_METADATA_DIR}"
    DEPENDS pkztool "${manifest}" "${inputs}" ${files}
    COMMENT "Making ${name}.pkz"
    VERBATIM
  )
  if (arg_PICTURES)
    set(pictures "${CMAKE_CURRENT_BINARY_DIR}/pictures/${name}")
    add_custom_command(
      OUTPUT "${output}"
      COMMAND ${CMAKE_COMMAND} -E rm -rf "${pictures}"
      COMMAND ${CMAKE_COMMAND} -E make_directory "${REEOT_PACKAGE_DIR}"
      COMMAND reeot_pictures --textures "${made}" "${pictures}"
      COMMAND reeot_pictures --pack "${pictures}" "${output}"
      DEPENDS reeot_pictures "${made}"
      COMMENT "Packing the pictures of ${name}.pkz"
      VERBATIM
    )
  endif ()
  reeot_add_output(${name})
endfunction ()

function (reeot_add_pictures name)
  set(pictures "${CMAKE_CURRENT_BINARY_DIR}/pictures/${name}")
  set(commands "")
  set(files "")
  set(rest ${ARGN})
  while (rest)
    list(POP_FRONT rest file path levels)
    list(APPEND files "${CMAKE_CURRENT_SOURCE_DIR}/${file}")
    list(APPEND commands COMMAND reeot_pictures --levels ${levels}
                                 "${CMAKE_CURRENT_SOURCE_DIR}/${file}" "${pictures}/${path}"
    )
  endwhile ()
  set(output "${REEOT_PACKAGE_DIR}/${name}.pkz")
  add_custom_command(
    OUTPUT "${output}"
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${pictures}"
    COMMAND ${CMAKE_COMMAND} -E make_directory "${REEOT_PACKAGE_DIR}"
    ${commands}
    COMMAND reeot_pictures --pack "${pictures}" "${output}"
    DEPENDS reeot_pictures ${files}
    COMMENT "Making ${name}.pkz"
    VERBATIM
  )
  reeot_add_output(${name})
endfunction ()

function (reeot_finish_packages)
  # The updater compares the number with that of the newest packages.
  set(number "${REEOT_PACKAGE_DIR}/number.txt")
  add_custom_command(
    OUTPUT "${number}"
    COMMAND ${CMAKE_COMMAND} -E copy "${reeot_recipes}/number.txt" "${number}"
    DEPENDS "${reeot_recipes}/number.txt"
    COMMENT ""
    VERBATIM
  )
  set(all "")
  if (PROJECT_IS_TOP_LEVEL)
    set(all ALL)
    # cmake --install build --prefix <folder of the game>, also with only one of them built
    install(FILES ${reeot_outputs} DESTINATION reeot-fx OPTIONAL)
  endif ()
  add_custom_target(reeot_res ${all} DEPENDS ${reeot_outputs} "${number}")
  get_property(missing GLOBAL PROPERTY REEOT_MISSING_PACKAGES)
  if (missing)
    message(STATUS "Looked for the game in ${REEOT_GAME_DATA} and ${REEOT_METADATA_DIR}")
  endif ()
endfunction ()
