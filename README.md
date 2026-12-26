# Easy Fields Skills

Describe the website you want. Your AI assistant builds it in WordPress with [Easy Fields](https://www.unleash-wp.com/en/plugins/easy-fields/), and you can change every text and picture later in the editor, without AI and without code.

It is tested with Claude Code and Codex, and there are setup steps for GitHub Copilot and Cursor. It is free.

## Start in three steps

**1. Get a WordPress test site.** A local one is enough, for example with [WordPress Studio](https://developer.wordpress.com/studio/). Use a current version of WordPress.

**2. Add the Easy Fields plugin.** Get it from [our website](https://www.unleash-wp.com/en/plugins/easy-fields/), then upload and activate it under **Plugins → Add Plugin**.

**3. Teach your assistant.** Add these skills to it. Our [quick start](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start) has the one line for Claude Code and the steps for Codex, Copilot, VS Code and Cursor. For ChatGPT see the [setup page](https://github.com/unleash-wp/easy-fields-skills/blob/main/docs/setup.md).

Now open the folder of your test site in your assistant and tell it what you want.

For a whole website the assistant also connects to your site. That needs the plugin MCP Adapter. You set up the connection with our [quick start](https://support.unleash-wp.com/en/guides/easy-fields/ai-quick-start), and the assistant answers your questions. For single blocks in your own theme it needs no connection, only the files.

**Which model?** For a whole website or a landing page in Claude Code we recommend the current Claude Opus. With another model, look more closely at the design before you go on.

## Copy one of these

**A whole website**

```text
Build a website for my coffee bar with Easy Fields. Dark, warm, big photos, bold headlines.
Pages: home, menu with prices, about us, contact with opening hours.
I want to change every text, price and picture myself later. Show me your plan first.
```

**A landing page**

```text
Build a landing page for my app with Easy Fields: a hero with one clear button,
three benefits, a price table, questions and answers. Clean and modern, and it must look great on a phone.
```

**A whole website from a starter theme**

```text
Build the website of my joinery with the starter theme Shaderbit.
Ask me for facts you do not have, and show me your plan before you change anything.
```

**One new section**

```text
Make a team section with Easy Fields: photo, name, role and a link for each person.
```

## Why the result lasts

AI often puts your texts straight into the code. Then you need AI again for every small change.

With Easy Fields your assistant builds real WordPress blocks with fields for text, images, links, dates and colors. You click a block, change the text and save. Your content stays in WordPress.

## Start from a finished theme

For a whole website from nothing you can begin with one of our starter themes. They come with finished blocks, header, footer and an example website, and your assistant turns them into your own.

- [Shaderbit](https://github.com/unleash-wp/shaderbit-dev): light and dark, with large type and room for pictures. The example is an architecture office.
- [Kerbit](https://github.com/unleash-wp/kerbit-dev): dark and elegant, with a menu with prices and opening hours. The example is a restaurant.

Both fit every kind of business. Your own website and free community projects are free; websites for clients, paid products and SaaS need an Enterprise License, business@unleash-wp.com.

## Good to know

- Work on a test site and keep a backup. Changes to a published page are live at once, so your assistant is told to ask you first.
- Never type a password into the chat.
- Your assistant adds no theme and no plugin without your yes.
- The skills are text files. They send us nothing. [Read what they do](https://github.com/unleash-wp/easy-fields-skills/blob/main/docs/privacy.md).

## For developers

Your blocks stay normal WordPress blocks. A block you register with `register_block_type()` gets one more key, `easy_fields`. For a new block your assistant makes a folder with the same array in `block.php`, which registers itself.

```php
function acme_render_card( $attributes, $content, $block ) {
	if ( ! function_exists( 'easy_fields_get' ) ) {
		return '';
	}
	return sprintf(
		'<div %s>%s<h3>%s</h3></div>',
		get_block_wrapper_attributes(),
		easy_fields_get( 'photo', $block, array( 'html' => true ) ),
		esc_html( (string) easy_fields_get( 'title', $block ) )
	);
}

add_action( 'init', function () {
	register_block_type( 'acme/card', array(
		'title'           => 'Card',
		'edit_mode'       => 'panel',
		'easy_fields'     => array(
			'photo' => array( 'type' => 'image', 'label' => 'Photo' ),
			'title' => array( 'type' => 'string', 'label' => 'Title' ),
		),
		'render_callback' => 'acme_render_card',
	) );
} );
```

There is no build step. Easy Fields can also hold other blocks inside your block, and administrators make fields for posts and pages without code in the menu **Easy Fields**. It works for blocks you already have, too:

```text
Add an image and a link to my existing block. Do not rebuild it, and keep what is in my posts.
```

More: [setup and other assistants](https://github.com/unleash-wp/easy-fields-skills/blob/main/docs/setup.md), [handbook](https://support.unleash-wp.com/en/guides/easy-fields/build-blocks), [reference](https://support.unleash-wp.com/en/api/easy-fields/overview).

## Stuck?

Ask your assistant: "Which skills do you have for Easy Fields?" It should name two. If it does not, add the plugin again and restart the assistant.

For everything else there is the [handbook](https://support.unleash-wp.com/en/guides/easy-fields/introduction), and [we are happy to help](https://www.unleash-wp.com/en/contact/?topic=support).

Made by [UnleashWP](https://www.unleash-wp.com/en/). License: [GPL-2.0-or-later](LICENSE).
