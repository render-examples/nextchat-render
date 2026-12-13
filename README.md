# NextChat on Render

Deploy [NextChat](https://github.com/ChatGPTNextWeb/NextChat), a lightweight chat UI for OpenAI, Anthropic, Google, and other model providers, to Render with one click.

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/render-examples/nextchat-render)

## What gets deployed

| Service | Type | Plan | Purpose |
| --- | --- | --- | --- |
| `nextchat` | Web service (Docker) | Starter | NextChat UI and API proxy |

The service is stateless. NextChat stores conversations and settings in each user's browser, so there's no database or disk.

## Deploy

1. Click **Deploy to Render**.
2. Enter at least one provider key: `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, or `GOOGLE_API_KEY`. Leave the others empty.
3. Click **Deploy Blueprint**. The first build compiles NextChat from source and takes several minutes.
4. In the `nextchat` service's **Environment** tab, copy the generated `CODE` value. This is the access password.
5. Open the service URL, go to **Settings**, and paste the code into **Access Code**. Then pick a model from a provider you added a key for.

Anyone with the URL can open the UI, but only people with the access code can use your API keys. Users can also enter their own provider key in **Settings** instead of the code.

## Customize

Add any of these in the `nextchat` service's **Environment** tab:

- `DEFAULT_MODEL`: the model for new chats, for example `claude-sonnet-4-5@Anthropic`.
- `CUSTOM_MODELS`: add, hide, or rename models, for example `-all,+gpt-5@OpenAI,+claude-sonnet-4-5@Anthropic`. See the [upstream docs](https://github.com/ChatGPTNextWeb/NextChat#custom_models-optional).
- `HIDE_USER_API_KEY=1`: stop users from entering their own provider keys.
- `BASE_URL`, `ANTHROPIC_URL`, `GOOGLE_URL`: point a provider at a proxy or an OpenAI-compatible endpoint.
- Other providers (DeepSeek, xAI, Azure, Moonshot, and more): see [`.env.template`](https://github.com/ChatGPTNextWeb/NextChat/blob/main/.env.template).

## How it works

The [`Dockerfile`](Dockerfile) downloads NextChat at a pinned commit, builds it, and runs the Next.js standalone server as the `node` user.

It builds from source because the newest published image (v2.16.1) predates fixes for an unauthenticated remote code execution bug in NextChat's MCP feature ([#6757](https://github.com/ChatGPTNextWeb/NextChat/issues/6757)). The build also upgrades Next.js from the locked 14.1.1 to 14.2.35, the final 14.x release, to pick up Next.js security fixes.

To upgrade NextChat, set `NEXTCHAT_COMMIT` in the `Dockerfile` to a newer commit SHA from [upstream `main`](https://github.com/ChatGPTNextWeb/NextChat/commits/main), commit, and redeploy.

## Notes

- `DISABLE_FAST_LINK` is on, so NextChat ignores settings passed in URLs. Without it, a crafted link could point a user's client at another API endpoint.
- MCP is off. If you turn it on with `ENABLE_MCP=true`, NextChat runs MCP servers as child processes inside the service, and `CODE` must be set.
- NextChat writes submitted access codes to its logs. Treat the service logs as sensitive.
- To sync chats across devices, use NextChat's built-in WebDAV or Upstash sync in **Settings**.

## License

This template is MIT licensed. NextChat is [MIT licensed](https://github.com/ChatGPTNextWeb/NextChat/blob/main/LICENSE).
