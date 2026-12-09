# Releasing Nodify

Instructions for maintainers on publishing the `Nodify` NuGet package.

There is one way to publish each kind of release:

- **Previews:** run the [Publish preview](workflows/publish-preview.yml) workflow by hand. It picks the version and creates the tag.
- **Stable releases:** push a `vX.Y.Z` tag. This runs the [Publish package](workflows/publish-package.yml) workflow, which publishes the version named by the tag.

Publish preview calls Publish package to do the publishing. Publish package builds the solution in Release and pushes the package to nuget.org using [trusted publishing](https://learn.microsoft.com/en-us/nuget/nuget-org/trusted-publishing). This needs:

- The `NUGET_USER` repository secret: the nuget.org profile name (not the email address) of an account with push access to `Nodify`.
- A trusted publishing policy on nuget.org (**your username → Trusted Publishing**) for this repository. Add one for `publish-package.yml` and one for `publish-preview.yml`, so that both stable releases and previews are covered. Leave **Environment** empty.

## Release notes

`CHANGELOG.md` is the only source of release notes. The workflow copies the matching section into the package, where nuget.org shows it:

| Version                                  | Changelog section used          |
| ---------------------------------------- | ------------------------------- |
| Prerelease, e.g. `7.4.0-preview.1`        | `#### **In development**`       |
| Stable, e.g. `7.4.0`                     | `#### **Version 7.4.0**`        |

If the section is missing or empty, the workflow fails before anything is built or pushed.

To see the notes a version will get, run:

```powershell
./build/Get-ReleaseNotes.ps1 -Version 7.4.0-preview.1
```

Keep "In development" up to date as changes are merged. Group entries under `Breaking Changes`, `Features` and `Bugfixes`, following the existing entries.

## Publishing a preview

1. Check that "In development" in `CHANGELOG.md` lists the changes in the preview.
2. Open **Actions → Publish preview → Run workflow**. Choose the branch, usually `master`, and choose which part of the version to bump:

   | Bump              | Latest stable `v7.3.0` gives |
   | ----------------- | ---------------------------- |
   | `patch`           | `7.3.1-preview.N`            |
   | `minor` (default) | `7.4.0-preview.N`            |
   | `major`           | `8.0.0-preview.N`            |

The workflow numbers the preview automatically: `N` is one more than the highest existing `vX.Y.Z-preview.N` tag for that version, or `1` if there is none. It publishes the package, then tags the commit with `vX.Y.Z-preview.N`. If the publish fails, no tag is created, and the next run tries the same number again.

There's no need to edit `Nodify.csproj` or `CHANGELOG.md`.

- **Don't push preview tags by hand:** Publish package ignores tags with a suffix, such as `v7.4.0-preview.1`. Pushing one publishes nothing, and it takes that number away from the Publish preview workflow.
- **Finding a preview:** nuget.org hides prereleases by default. Users have to tick "Include prerelease" or name the version explicitly (`dotnet add package Nodify --version 7.4.0-preview.1`).

## Publishing a stable release

1. In `CHANGELOG.md`, rename `#### **In development**` to `#### **Version 7.4.0**`, then add a new, empty `#### **In development**` section above it.
2. In `Nodify/Nodify.csproj`, set `<Version>` to `7.4.0`. Publishing doesn't need this, but it keeps local builds on the right version.
3. Commit these changes to `master` (for example, "Bump version for release").
4. Tag the commit and push the tag:

   ```
   git tag -a v7.4.0 -m "Release v7.4.0"
   git push origin v7.4.0
   ```

5. Once the workflow succeeds, create a GitHub Release from the tag. Write a short introduction and add a screenshot if it helps, then paste the changelog section.

### Major releases

A stable tag of the form `vX.0.0` also runs the [Create release branch](workflows/create-release-branch.yml) workflow. That workflow creates a `release-vX.0.0` branch from the tag, which keeps a snapshot of the major version. The Build workflow also runs on `release-v*` branches. Prerelease tags such as `v8.0.0-preview.1` don't create a release branch.

## If a publish fails

- **Temporary failure (network, nuget.org outage):** open the failed run and use **Re-run jobs**. It publishes the same commit again.
- **No release notes found:** add or fix the changelog section, then push the commit.
  - **Preview:** run Publish preview again. A failed preview run doesn't create a tag, so the next run reuses the same number.
  - **Stable:** move the tag to the new commit (`git tag -f -a v7.4.0 -m "Release v7.4.0"`, then `git push -f origin v7.4.0`). Pushing the moved tag runs the workflow again.
- **The version already exists on nuget.org:** the package is already published, and nuget.org can't replace it. Publish a new version instead. To hide a broken version from search, unlist it on nuget.org.
- **Authentication error:** check that the `NUGET_USER` secret holds the nuget.org profile name, and that the trusted publishing policy on nuget.org is active and names this repository and the workflow file that ran. A policy that has never been used can become inactive after 7 days. Reactivate it on nuget.org, then re-run the workflow.
