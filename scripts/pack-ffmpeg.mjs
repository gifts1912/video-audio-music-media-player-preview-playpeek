#!/usr/bin/env node
// 把构建好的 ffmpeg 做成各平台的 npm 包 playpeek-ffmpeg-<系统>-<架构>（插件包的 optionalDependencies）。
//
//   node scripts/pack-ffmpeg.mjs <放着 ffmpeg-<平台>[.exe] 的目录> <输出目录>
//
// 每个包里只有：ffmpeg 程序、LGPL 许可证原文、说明（源码出处和构建办法）。包声明了 os 和 cpu，
// 包管理器只在对得上的机器上装它。输出目录里得到每个包的目录和 .tgz；版本号取 src/ffmpeg-builds.json 的 packageVersion。
// 缺哪个平台的程序就跳过哪个（并说明），不会生成空包。
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { chmodSync, copyFileSync, existsSync, mkdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const [from, to] = process.argv.slice(2).map(path => resolve(path));
if (!from || !to) {
  console.error("usage: node scripts/pack-ffmpeg.mjs <binaries dir> <output dir>");
  process.exit(2);
}
const manifest = JSON.parse(readFileSync(join(root, "src", "ffmpeg-builds.json"), "utf8"));
const listing = JSON.parse(readFileSync(join(root, "listing.json"), "utf8"));
const template = readFileSync(join(root, "packages", "ffmpeg", "README.md"), "utf8");
/** Windows on ARM 用 x64 的包（系统自带转译），所以 win32-x64 的 cpu 里也写 arm64。 */
const CPU = { "darwin-arm64": ["arm64"], "darwin-x64": ["x64"], "linux-x64": ["x64"], "linux-arm64": ["arm64"], "win32-x64": ["x64", "arm64"] };
mkdirSync(to, { recursive: true });

for (const platform of manifest.packages) {
  const [os] = platform.split("-");
  const exe = os === "win32" ? "ffmpeg.exe" : "ffmpeg";
  const binary = join(from, `ffmpeg-${platform}${os === "win32" ? ".exe" : ""}`);
  if (!existsSync(binary)) {
    console.log(`skip  ${platform}: ${binary} is missing`);
    continue;
  }
  const name = `playpeek-ffmpeg-${platform}`;
  const dir = join(to, name);
  rmSync(dir, { recursive: true, force: true });
  mkdirSync(dir, { recursive: true });
  copyFileSync(binary, join(dir, exe));
  chmodSync(join(dir, exe), 0o755);
  copyFileSync(join(root, "packages", "ffmpeg", "COPYING.LGPLv2.1"), join(dir, "COPYING.LGPLv2.1"));
  const sha256 = createHash("sha256").update(readFileSync(binary)).digest("hex");
  const fill = { platform, ffmpeg: manifest.version, libvpx: manifest.libvpx, zlib: manifest.zlib, sourceSha256: manifest.sourceSha256, repository: listing.repository, sha256 };
  writeFileSync(join(dir, "README.md"), template.replace(/\{(\w+)\}/g, (_, key) => fill[key] ?? ""));
  writeFileSync(join(dir, "package.json"), `${JSON.stringify({
    name,
    version: manifest.packageVersion,
    description: `FFmpeg ${manifest.version} (LGPL build) for ${platform}, used by the PlayPeek video and audio player`,
    license: "LGPL-2.1-or-later",
    homepage: listing.homepage,
    repository: { type: "git", url: `git+${listing.repository}.git` },
    author: "Zhiyuan Vision (北京智元视界科技有限公司)",
    os: [os],
    cpu: CPU[platform],
    files: [exe, "COPYING.LGPLv2.1", "README.md"],
  }, null, 2)}\n`);
  const packed = execFileSync("npm", ["pack", "--pack-destination", to], { cwd: dir, encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).trim().split("\n").pop();
  console.log(`built ${name}@${manifest.packageVersion}: ${(statSync(join(dir, exe)).size / 1048576).toFixed(1)} MB, package ${(statSync(join(to, packed)).size / 1048576).toFixed(1)} MB, sha256 ${sha256}`);
}
