# MyTube | Android Video App

This static website uses HTML, CSS and JavaScript. No build command is needed.

1. Extract the MyTube artifact from GitHub Actions. Copy the actual APK to download_page/downloads/MyTube.apk before deploying. File names are case sensitive.
2. To test locally, run `python -m http.server 8000` inside download_page and visit http://localhost:8000.
3. In Vercel, set Root Directory to download_page and Framework Preset to Other. Leave build and output overrides off. The included vercel.json sets APK response headers.
4. Test Download APK on Android after deployment. If you use Git, check whether the APK is ignored before pushing. Use `git add -f download_page/downloads/MyTube.apk` if necessary and only if you intend to publish that build.

The two phone previews use sample clips. To use screenshots from your phone, replace assets/mytube-light.webp and assets/mytube-dark.webp. The current images measure 720 × 1600 pixels.
