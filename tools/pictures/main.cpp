// The pictures that the renderer of the game reads from a pack, see kUsage.

#include <cmath>
#include <cstdio>
#include <exception>
#include <filesystem>
#include <string>
#include <vector>

#include "Package/PKPackage.h"
#include "Resource/RZTexture.h"
#include "files.h"
#include "pack.h"

namespace {

namespace fs = std::filesystem;

constexpr char kUsage[] =
    "reeot_pictures --textures <package.pkz> <folder>\n"
    "                                every texture of a package as a DDS file with its name\n"
    "reeot_pictures --levels <count> <in.dds> <out.dds>\n"
    "                                a picture with so many levels of detail\n"
    "reeot_pictures --pack <folder> <pack.pkz>\n"
    "                                all files of a folder in one pack\n";

/**
 * A package can say how strong a normal map is, a picture can't. So its bumps become flatter
 * themselves. X is in alpha and Y in green, as the game reads them.
 */
RZTexture BakeStrength(const RZTexture& texture) {
  const float strength = texture.desc.normalScale;
  if ((texture.desc.flags & RZTexture::Descriptor::kFlagNormalScale) == 0 || strength == 1.0f) {
    return texture;
  }
  constexpr float kFlat = 127.5f;
  BUImage::Image image = BUImage::New(texture.desc.width, texture.desc.height);
  image.rgba = texture.DecodeLevel0();
  for (size_t i = 0; i < image.rgba.size(); i += 4) {
    for (const size_t channel : {i + 1, i + 3}) {
      image.rgba[channel] =
          uint8_t(std::lround(kFlat + (float(image.rgba[channel]) - kFlat) * strength));
    }
  }
  return RZTexture::FromImage(texture.name, image, BUDds::kDXT5, texture.desc.mipLevels,
                              RZTexture::DdsColor::NormalMap);
}

void WriteLevels(uint32_t count, const std::string& source, const fs::path& target) {
  const BUImage::Image image = BUImage::Load(source);
  fs::create_directories(target.parent_path());
  WriteFile(target, RZTexture::FromImage("", image, BUDds::kDXT5, count).ToDds());
}

void WritePictures(const std::string& source, const fs::path& folder) {
  PKPackage package;
  package.isLittleEndian = false;
  package.ReadFromFile(source);
  fs::create_directories(folder);
  for (const CMChunkResourceHeader& header : RZTexture::Headers(package)) {
    const RZTexture texture = BakeStrength(RZTexture::Load(package, header));
    WriteFile(folder / (header.GetName() + ".dds"), texture.ToDds());
    std::printf("%s: %ux%u, %u levels, %s\n", header.GetName().c_str(), texture.desc.width,
                texture.desc.height, texture.desc.mipLevels, texture.desc.Format().Name());
  }
}

}  // namespace

int main(int count, char** words) {
  const std::vector<std::string> args(words + 1, words + count);
  try {
    if (args.size() == 3 && args[0] == "--textures") {
      WritePictures(args[1], args[2]);
    } else if (args.size() == 4 && args[0] == "--levels") {
      WriteLevels(uint32_t(std::stoul(args[1])), args[2], args[3]);
    } else if (args.size() == 3 && args[0] == "--pack") {
      WritePack(args[1], args[2]);
    } else {
      std::fputs(kUsage, stderr);
      return 2;
    }
  } catch (const std::exception& error) {
    std::fprintf(stderr, "reeot_pictures: %s\n", error.what());
    return 1;
  }
  return 0;
}
