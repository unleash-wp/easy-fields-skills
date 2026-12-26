# Set up the skills

The steps for Claude Code, Codex, GitHub Copilot, VS Code and Cursor are in our [quick start](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start). It also shows how to update the skills. This page has the rest.

## What you need

- A test copy of your site with a current version of WordPress and PHP
- The plugin [Easy Fields](https://www.unleash-wp.com/en/plugins/easy-fields/) on that site, activated
- One of the assistants on this page
- For blocks: [WP-CLI](https://wp-cli.org), so the assistant can check its work
- For a website without code: also the plugin [MCP Adapter](https://wordpress.org/plugins/mcp-adapter/), an assistant that runs on your computer and, for some of the ways to connect, Node.js. The [quick start](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start) shows how to connect the assistant to the site

## More assistants

**ChatGPT:** in the desktop app, add the marketplace `unleash-wp/easy-fields-skills` from GitHub, restart the app and choose Easy Fields from its plugin list. On the web and on the phone it does not work yet, because Easy Fields is not in the plugin directory of ChatGPT.

**Other assistants** that read skills: copy the folders in `skills/` to the skills folder of your project.

To see that it worked, ask your assistant: "Which skills do you have for Easy Fields?" It should name two.

We tested Claude Code and Codex. The steps for Copilot, VS Code and Cursor follow their documentation.

## A starter theme

You do not need one. For a whole website from nothing, [Shaderbit](https://github.com/unleash-wp/shaderbit-dev) or [Kerbit](https://github.com/unleash-wp/kerbit-dev) saves work, and their README shows how to set them up. Your own website and free community projects are free; websites for clients, paid products and SaaS need an Enterprise License, business@unleash-wp.com.

## When something does not work

- The block is not in the editor: ask your assistant to check it with Easy Fields and to show you the result. For blocks in a `blocks/` folder the check names the file and the mistake. For blocks registered in PHP it names only some mistakes in the definition and none in the output.
- The assistant does not connect to the site: see the table at the end of [connect.md](../skills/easy-fields-website/references/connect.md) and the [quick start](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start).
