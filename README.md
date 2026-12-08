# Nodify Docs

The source of the [Nodify documentation website](https://miroiu.github.io/nodify), built with [Astro](https://astro.build) and [Starlight](https://starlight.astro.build).

The wiki pages are **not written here**. They are maintained in the [`docs`](https://github.com/miroiu/nodify/tree/master/docs) folder of the main [nodify](https://github.com/miroiu/nodify) repository and downloaded when the site is built.

## 🚀 Getting started

```sh
npm install
npm run generate-docs   # download the wiki pages and images
npm run dev             # start the dev server
```

## 🧞 Commands

All commands are run from the root of the project:

| Command                 | Action                                                 |
| :---------------------- | :----------------------------------------------------- |
| `npm install`           | Installs dependencies                                  |
| `npm run generate-docs` | Downloads the wiki pages and images from the nodify repo |
| `npm run dev`           | Starts the local dev server                            |
| `npm run build`         | Downloads the docs and builds the site to `./dist/`    |
| `npm run preview`       | Previews the build locally, before deploying           |
| `npm run astro ...`     | Runs Astro CLI commands like `astro add`, `astro check` |

## 📚 How the docs are generated

`scripts/downloadFiles.js` downloads the pages, API reference and images from the nodify repo's `docs` folder into `src/content/docs/wiki`, which is ignored by git.

To change a wiki page, edit it in the nodify repository; the **Edit page** link on every page points there. Local changes to the generated files are overwritten by the next `generate-docs` run.

## 🌐 Deployment

GitHub Actions builds the site and publishes it to GitHub Pages when the `docs` branch is updated, or when the docs change in the nodify repository.
