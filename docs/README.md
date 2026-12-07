# Triply landing page

A static, single-page marketing site for the Triply Egypt travel marketplace. No build step,
no framework, no external JavaScript libraries. Open `index.html` directly or serve the folder.

## Files

```
index.html            the page (all sections, SEO tags, SVG icon sprite)
css/style.css         all styles, responsive and RTL rules
js/main.js            EN/AR dictionary + interactions
assets/logo.png       full Triply lockup used in the header and footer
assets/logo-mark.png  emblem-only mark
assets/favicon*.png   favicons generated from the logo
assets/og-image.png   1200 x 630 social preview
assets/screens/       drop real app screenshots here (optional)
```

## Change the download link

Open `js/main.js` and edit the single constant near the top:

```js
const APK_URL = "https://github.com/SWE-khaled/triply_app/releases/latest";
```

Every APK button on the page uses this value.

## Logo and screenshots

- Keep the existing filenames to replace the artwork without touching the HTML:
  `assets/logo.png` (header/footer), `assets/logo-mark.png`, `assets/favicon.png`,
  `assets/favicon-32.png`, `assets/apple-touch-icon.png`, `assets/og-image.png`.
- The three app screens on the page are CSS/HTML previews drawn for this site, not fake
  screenshots. To use real captures, add images to `assets/screens/` and replace each
  `.phone` mockup in the “Inside the app” section with an `<img>` that has width, height,
  `loading="lazy"` and descriptive `alt` text.

## Preview locally

```powershell
python -m http.server 8000
```

Then open `http://localhost:8000/`. Opening `index.html` with `file://` also works.

## Publish with GitHub Pages

1. Push this folder to a GitHub repository.
2. Open the repository on GitHub.
3. Go to **Settings → Pages**.
4. Under **Build and deployment**, choose **Deploy from a branch**.
5. Select the `main` branch and the `/ (root)` folder, then **Save**.
6. GitHub prints the public URL after the first deployment (usually within a minute).

`.nojekyll` is included so GitHub Pages serves the files as-is.

## Notes

- Payments inside the app run through Paymob in test mode, so no real money moves.
- All prices are in EGP. The site avoids review scores and invented statistics.
- The header language button switches the whole page between English and Arabic
  (`dir="rtl"` for Arabic) and remembers the choice in `localStorage`.
- Roadmap items that are not live yet are labelled **Coming soon** or **In progress**.
