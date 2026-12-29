# Shady Oak Design

A small Blazor WebAssembly website published as static assets to Cloudflare Workers. The source is managed as a VT application and retains its VSharp dependency pin.

## Local development

```bash
dotnet run
```

## Cloudflare build settings

The GitHub-connected Cloudflare project should use:

- **Production branch:** `main`
- **Root directory:** `/`
- **Build command:** `./scripts/build-cloudflare.sh`
- **Deploy command:** `npx --yes wrangler deploy --config wrangler.jsonc`
- **Preview builds:** enabled
- **Preview command:** leave the Cloudflare default
- **Cloudflare Access:** disabled for the public site

No build output directory is needed in the Cloudflare form. `wrangler.jsonc` points Wrangler at the generated `artifacts/cloudflare/wwwroot` directory.

The Cloudflare build profile leaves the source-only VSharp reference out of the public artifact so Cloudflare does not need access to private VT dependencies. Normal VT development builds retain the exact VSharp pin.

The repository and domain intentionally retain `shadyoakdesign.net`; Cloudflare uses `shadyoakdesign-net` only because Worker names and DNS-style custom domains are separate identifiers.

After the first successful deployment, add `shadyoakdesign.net` as a custom domain on the Worker. If `www.shadyoakdesign.net` should remain reachable, add it as a second custom domain and configure a Cloudflare redirect rule to the apex domain.

The build script installs the pinned .NET 10 SDK only when the build environment does not already have a .NET 10 SDK. Preview deployments use the same build and asset configuration as production.

## Validation

```bash
dotnet build --configuration Release
dotnet test tests/shadyoakdesign.net.Tests/shadyoakdesign.net.Tests.csproj --configuration Release
./scripts/build-cloudflare.sh
npx --yes wrangler deploy --config wrangler.jsonc --dry-run
```
