// The packs of pictures. The game sees them as a folder.
//
// The container is that of the game's packages. In it are, all numbers big-endian:
//
//   root chunk "MOD", with children
//     index chunk "MOI": the number of files, and for each one its CRC-32, its place in the unpacked
//                        pack, its size (32 bits each), the length of its path (16 bits) and the path
//     file chunk "MOF" for each file: its bytes

#pragma once

#include <filesystem>

/** Packs all files of a folder, by their names, so the same files always make the same pack. */
void WritePack(const std::filesystem::path& folder, const std::filesystem::path& target);
