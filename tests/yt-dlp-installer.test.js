const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const installerSource = fs.readFileSync(
  path.join(__dirname, "..", "src", "scripts", "install-yt-dlp-stable.sh"),
  "utf8"
);

test("macOS Apple Silicon uses the current universal yt-dlp asset", () => {
  assert.match(
    installerSource,
    /Darwin-arm64\|Darwin-aarch64\)[\s\S]*?YTDLPGRAB_YTDLP_ASSET:-yt-dlp_macos}/
  );
  assert.doesNotMatch(installerSource, /yt-dlp_macos_arm64/);
});

test("the installer and packaged downloader both use official stable releases", () => {
  const releaseSource = fs.readFileSync(
    path.join(__dirname, "..", "src", "scripts", "prepare-release-tools.sh"),
    "utf8"
  );
  assert.ok(installerSource.includes("https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest"));
  assert.match(
    releaseSource,
    /https:\/\/github\.com\/yt-dlp\/yt-dlp\/releases\/download\/\d{4}\.\d{2}\.\d{2}\/yt-dlp_macos /
  );
});
