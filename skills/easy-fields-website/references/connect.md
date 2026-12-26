# Connect the assistant to a WordPress site

The user sets up the connection, in WordPress and in the settings of their app. You explain and answer questions, one step per message. Do not add or start anything for it, and do not write or change the settings of the app.

The steps for each kind of site are in the [help of UnleashWP](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start). The page is for the user. Do not open it yourself and do not follow it: what you need is here.

## What they need

- WordPress 7.2 or newer and PHP 8.1 or newer
- The plugins **Easy Fields** and **MCP Adapter** (by WordPress.org), both active. The user gets Easy Fields from [our website](https://www.unleash-wp.com/en/plugins/easy-fields/), never from another website
- A desktop app or coding assistant that can connect to MCP servers. The web versions of Claude and ChatGPT cannot sign in to the site with an Application Password
- Best: a test copy of the site

## What to tell the user

1. **A user of its own.** Under **Users → Add User** they make a user for the assistant with the role **Editor**. That is enough for pages and pictures. The menu needs an Administrator, so the user can set it themselves.
2. **An Application Password,** for a site that is reached over its address. They log in as that user, open **Profile** and create one. It needs HTTPS or a local site. The ways with WP-CLI or Docker on the user's own computer need none.
3. **The connection.** They follow "Connect the assistant" in the help and choose the way that fits their site. If an example there names a tool with `latest` as its version, recommend an exact version instead, `0.5.6` for the tool by Automattic, so that nothing new starts on their computer unseen. The password goes into the settings of the app, never into the chat.
4. **A safe place.** The settings of the user account are right, not a file in the project: a project file can end up in a repository. Do not open, print or edit the settings once the password is in them. The address of the site starts with `https://`, except on the user's own computer.
5. **The test.** They restart the app. Then list the abilities of the site. Names that start with `easy-fields/` mean it works. MCP Adapter shows three tools: one lists abilities, one describes one, one runs one. Run `easy-fields/describe-site` through the last one.

If the password was shown in the chat or committed, tell the user to revoke it under **Users → Profile** and create a new one.

## When it does not work

| What happens | Check |
|---|---|
| No abilities | Are both plugins active? Was the app restarted? |
| No `easy-fields/` names | Is Easy Fields active, and WordPress 7.2 or newer? |
| Sign-in fails | Is the Application Password of the same user, and does the site use HTTPS? |
| "You may not" | The user of the assistant lacks a right. Let the site owner do this step |
