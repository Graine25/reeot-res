#include "pack.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

#include "BaseUtils/BUCRC.h"
#include "BaseUtils/BUDecompress.h"
#include "Package/PKPackage.h"
#include "files.h"

namespace {

namespace fs = std::filesystem;

constexpr uint32_t kRootChunk = 0x4D4F44;
constexpr uint32_t kIndexChunk = 0x4D4F49;
constexpr uint32_t kFileChunk = 0x4D4F46;
constexpr uint16_t kVersion = 1;
constexpr size_t kChunkHeaderSize = 12;
constexpr size_t kIndexEntrySize = 14;  // without the path

struct File {
  std::string path;
  Bytes data;
};

std::vector<File> ReadFolder(const fs::path& folder) {
  std::vector<File> files;
  for (const fs::directory_entry& entry : fs::recursive_directory_iterator(folder)) {
    if (entry.is_regular_file()) {
      files.push_back({fs::relative(entry.path(), folder).generic_string(), ReadFile(entry.path())});
    }
  }
  std::sort(files.begin(), files.end(),
            [](const File& a, const File& b) { return a.path < b.path; });
  return files;
}

Bytes MakePack(const std::vector<File>& files) {
  CMChunk index = CMChunk::Leaf(kIndexChunk, kVersion, {});
  uint64_t place = 2 * kChunkHeaderSize + sizeof(uint32_t);
  for (const File& file : files) {
    place += kIndexEntrySize + file.path.size();
  }
  index.Append<uint32_t>(uint32_t(files.size()));
  for (const File& file : files) {
    place += kChunkHeaderSize;
    if (place + file.data.size() > UINT32_MAX) {
      throw std::runtime_error("A pack can hold 4 GB at most");
    }
    index.Append<uint32_t>(BUCRC().GenerateRaw(file.data.data(), file.data.size()));
    index.Append<uint32_t>(uint32_t(place));
    index.Append<uint32_t>(uint32_t(file.data.size()));
    index.Append<uint16_t>(uint16_t(file.path.size()));
    index.AppendBytes(file.path.data(), file.path.size());
    place += file.data.size();
  }
  PKPackage pack;
  CMChunk& root = pack.insert(CMChunk::Container(kRootChunk, kVersion));
  root.insert(std::move(index));
  for (const File& file : files) {
    root.insert(CMChunk::Leaf(kFileChunk, kVersion, file.data));
  }
  pack.ComputeLengths();
  return pack.Serialize();
}

}  // namespace

void WritePack(const fs::path& folder, const fs::path& target) {
  const Bytes data = MakePack(ReadFolder(folder));
  BUCompressOptions options;  // as the packages of the game have it
  options.level = 9;
  options.wideOffsets = false;
  const Bytes packed = BUCompress::Compress(data, options);
  if (BUDecompress::Decompress(packed) != data) {
    throw std::runtime_error("The pack does not unpack to the same bytes");
  }
  WriteFile(target, packed);
  std::printf("%s: %zu bytes from %zu\n", target.generic_string().c_str(), packed.size(),
              data.size());
}
