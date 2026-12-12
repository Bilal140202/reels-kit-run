# reels-kit-run

Scratch repo: runs the real **Animated Reels Kit** bundle
(`video-system-bundle-with-caches.tar.gz`, 981 MB, public on Google Drive) on a
public GitHub Actions runner, exactly as `GUIDE.md` Part 1 describes.

- `.github/workflows/kit-real.yml` - install packages, `uv sync --frozen`,
  `tools/check_setup.py`, then render the kit's own Pet Rock film.
- `.github/scripts/fetch_bundle.sh` - pulls the bundle, handling Google's
  confirm interstitial.

Nothing from the bundle is committed here and no kit file is modified.
