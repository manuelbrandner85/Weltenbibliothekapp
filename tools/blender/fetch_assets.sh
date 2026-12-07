#!/usr/bin/env bash
# Downloads the photo textures used by the photoreal renders into
# tools/blender/_cache (gitignored). Sources and licences:
#   - Earth maps: Solar System Scope, CC BY 4.0, based on NASA imagery
#     (credit shown in the app: Einstellungen -> Quellen)
#   - HDRIs: Poly Haven, CC0
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p _cache && cd _cache
UA="Mozilla/5.0 (render-pipeline)"
for f in 8k_earth_daymap.jpg 8k_earth_clouds.jpg 8k_earth_nightmap.jpg \
         8k_earth_normal_map.tif 8k_earth_specular_map.tif 8k_stars_milky_way.jpg \
         2k_moon.jpg 2k_sun.jpg 2k_mercury.jpg 2k_venus_surface.jpg 2k_mars.jpg \
         2k_jupiter.jpg 2k_saturn.jpg 2k_saturn_ring_alpha.png 2k_uranus.jpg 2k_neptune.jpg; do
  [ -s "$f" ] || curl -sSfL -A "$UA" -o "$f" "https://www.solarsystemscope.com/textures/download/$f"
done
for h in studio_small_09 brown_photostudio_02 kloppenheim_02 ; do
  [ -s "$h.hdr" ] || curl -sSfL -A "$UA" -o "$h.hdr" \
    "https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/2k/${h}_2k.hdr"
done
# Surfaces of the Spirit still lifes: Poly Haven, CC0 (file names differ per
# asset, so the links come from the public API)
for t in dark_wood slate_floor_02 brown_leather rock_wall_10; do
  for m in Diffuse nor_gl Rough; do
    [ -s "${t}_$m.jpg" ] && continue
    url=$(curl -sSfL --proto '=https' --proto-redir '=https' -A "$UA"       --url "https://api.polyhaven.com/files/$t" |
      python -I -c "import json,sys; print(json.load(sys.stdin)['$m']['2k']['jpg']['url'])" |
      tr -d '[:space:]')
    case "$url" in
      https://dl.polyhaven.org/*) ;;
      *) echo "Unexpected download address for $t/$m" >&2; exit 1 ;;
    esac
    curl -sSfL --proto '=https' --proto-redir '=https' -A "$UA" -o "${t}_$m.jpg" --url "$url"
  done
done
ls -la
