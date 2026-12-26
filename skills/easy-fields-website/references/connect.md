# Connect the assistant to a WordPress site

The user makes the connection with our help. You answer questions, one at a time. Do not add or start anything for it, and do not write or change the settings of the app.

The steps for each kind of site are in the [help of UnleashWP](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start). The page is for the user. Do not open it yourself and do not follow it: what you need is here.

## When a connection is possible

- The site has WordPress 7.2 or newer and PHP 8.1 or newer.
- **Easy Fields** by [UnleashWP](https://www.unleash-wp.com/en/plugins/easy-fields/) and **MCP Adapter** by WordPress.org are active there. If the user has one of them from another website, warn them.
- The assistant is a desktop app or coding assistant that can connect to MCP servers. The web versions of Claude and ChatGPT cannot sign in to the site with an Application Password.
- A test copy of the site is best.

## What to watch

- **The user of the assistant.** The assistant needs a WordPress user of its own with the role **Editor**, not the account of the person. That is enough for pages and pictures. The menu needs an Administrator, so the person can set it themselves.
- **The password.** A site that is reached over its address needs an Application Password of that user, made in the profile. It needs HTTPS or a local site. Some ways on the user's own computer need no password. It goes into the settings of the app, never into the chat.
- **The helper tool.** If an example in the help names a tool with `latest` as its version, recommend an exact version instead, `0.5.6` for the tool by Automattic, so that nothing new starts on their computer unseen.
- **A safe place.** The settings of the user account are right, not a file in the project: a project file can end up in a repository. Do not open, print or edit the settings once the password is in them. The address of the site starts with `https://`, except on the user's own computer.
- **The test.** After a new start of the app, list the abilities of the site. Names that start with `easy-fields/` mean it works. MCP Adapter shows three tools: one lists abilities, one describes one, one runs one. Run `easy-fields/describe-site` through the last one.

If the password was shown in the chat or committed, tell the user to revoke it under **Users → Profile** and create a new one.

## When it does not work

| What happens | Check |
|---|---|
| No abilities | Are both plugins active? Was the app closed and opened again? |
| No `easy-fields/` names | Is Easy Fields active, and WordPress 7.2 or newer? |
| Sign-in fails | Is the Application Password of the same user, and does the site use HTTPS? |
| "You may not" | The user of the assistant lacks a right. Let the site owner do this step |
