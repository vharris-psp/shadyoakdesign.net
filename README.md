# Shady Oak Design

A small Blazor WebAssembly website published as static assets to Cloudflare Workers. The source is managed as a VT application and retains its VSharp dependency pin.

## Local development

```bash
dotnet run
```

## Cloudflare deployment

Production is deployed by GitHub Actions after a successful build on `main`. Disable automatic GitHub deployments in the existing Cloudflare Worker so Cloudflare does not attempt to clone this repository's private VT submodules.

Create the GitHub environment **`production`**, then add these environment secrets under **Settings → Environments → production**:

- `CLOUDFLARE_ACCOUNT_ID`: the Cloudflare account ID
- `CLOUDFLARE_API_TOKEN`: an account API token created from the **Edit Cloudflare Workers** template and restricted to this Cloudflare account and the `shadyoakdesign-net` Worker where possible

Keep the API token in GitHub secrets only. The deployment action is pinned by commit and uses Wrangler `4.177.0`.

`wrangler.jsonc` points Wrangler at `artifacts/cloudflare/wwwroot`. Pull requests and non-`main` branches build and test but never receive production credentials or deploy. Pushes to `main` transfer the verified build artifact to a separate `deploy` job protected by the `production` environment.

The Cloudflare build profile leaves the source-only VSharp reference out of the public artifact so Cloudflare does not need access to private VT dependencies. Normal VT development builds retain the exact VSharp pin.

The repository and domain intentionally retain `shadyoakdesign.net`; Cloudflare uses `shadyoakdesign-net` only because Worker names and DNS-style custom domains are separate identifiers.

After the first successful deployment, add `shadyoakdesign.net` as a custom domain on the Worker. If `www.shadyoakdesign.net` should remain reachable, add it as a second custom domain and configure a Cloudflare redirect rule to the apex domain.

The build script installs the pinned .NET 10 SDK only when the build environment does not already have a .NET 10 SDK.

## Validation

```bash
dotnet build --configuration Release
dotnet test tests/shadyoakdesign.net.Tests/shadyoakdesign.net.Tests.csproj --configuration Release
./scripts/build-cloudflare.sh
npx --yes wrangler@4.177.0 deploy --config wrangler.jsonc --dry-run
```
