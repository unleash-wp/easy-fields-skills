# The look: colors, fonts, header and footer

The site runs Shaderbit or Kerbit? Then [starter-themes.md](starter-themes.md) comes first. Those themes have all of this already, with their own names for colors and files.

"Dark, warm, bold headlines" is decided by the theme, not by the pages. Show these points in the plan and wait for the yes.

## Without access to the theme files

Build the pages anyway and say what the user sets, under **Appearance → Editor → Styles** (block theme) or **Appearance → Customize** (older theme):

- Colors: background, text, links and buttons, with the values you suggest, see [colors.md](colors.md)
- Typography: the font and size of headings and text, from what the theme offers
- Header and footer: **Appearance → Editor → Patterns**, template parts

A theme without a dark style or a bold font stays without one. Say that in the plan.

## With access to the theme files

On a local or test copy only. Read the active theme first (`easy-fields/describe-site`). A theme of the user's own gets the changes in its files. A theme from someone else gets a child theme, here of Twenty Twenty-Five:

```
wp-content/themes/<slug>/style.css
wp-content/themes/<slug>/theme.json
wp-content/themes/<slug>/parts/header.html
wp-content/themes/<slug>/parts/footer.html
wp-content/themes/<slug>/templates/page.html
wp-content/themes/<slug>/templates/page-no-title.html
wp-content/themes/<slug>/functions.php     PHP of the theme, no blocks
wp-content/themes/<slug>/blocks/<name>/    one folder per own block: block.php, render.php
```

`style.css`

```css
/*
Theme Name: Acme
Template: twentytwentyfive
Version: 1.0.0
*/
```

`theme.json`, with the colors and fonts of this business. A list in a child theme replaces the list of the parent as a whole, so keep every slug of the parent: here the colors `base`, `contrast` and `accent-1` to `accent-6`, and the sizes `small` to `xx-large`. For another parent, read its `theme.json`. Check the contrast of text on its background: 4.5:1 or more.

```json
{
	"$schema": "https://schemas.wp.org/trunk/theme.json",
	"version": 3,
	"settings": {
		"color": {
			"defaultPalette": false,
			"palette": [
				{ "slug": "base", "name": "Background", "color": "#1c1410" },
				{ "slug": "contrast", "name": "Text", "color": "#f4e8d7" },
				{ "slug": "accent-1", "name": "Accent", "color": "#e8a255" },
				{ "slug": "accent-2", "name": "Accent, pointed at", "color": "#f0b673" },
				{ "slug": "accent-3", "name": "Quiet accent", "color": "#4a3526" },
				{ "slug": "accent-4", "name": "Quiet text", "color": "#bfae98" },
				{ "slug": "accent-5", "name": "Section background", "color": "#2a1f18" },
				{ "slug": "accent-6", "name": "Lines", "color": "color-mix(in srgb, currentColor 20%, transparent)" }
			]
		},
		"typography": {
			"fluid": true,
			"fontSizes": [
				{ "slug": "small", "name": "Small", "size": "1rem" },
				{ "slug": "medium", "name": "Text", "size": "1.25rem" },
				{ "slug": "large", "name": "Large", "size": "1.5rem", "fluid": { "min": "1.25rem", "max": "1.5rem" } },
				{ "slug": "x-large", "name": "Heading", "size": "3rem", "fluid": { "min": "2rem", "max": "3rem" } },
				{ "slug": "xx-large", "name": "Display", "size": "5rem", "fluid": { "min": "2.75rem", "max": "5rem" } }
			]
		}
	},
	"customTemplates": [ { "name": "page-no-title", "title": "Page No Title", "postTypes": [ "page" ] } ],
	"styles": {
		"color": { "background": "var(--wp--preset--color--base)", "text": "var(--wp--preset--color--contrast)" },
		"typography": { "fontSize": "var(--wp--preset--font-size--medium)" },
		"elements": {
			"heading": { "typography": { "fontWeight": "700", "lineHeight": "1.1" }, "color": { "text": "var(--wp--preset--color--contrast)" } },
			"h1": { "typography": { "fontSize": "var(--wp--preset--font-size--xx-large)" } },
			"h2": { "typography": { "fontSize": "var(--wp--preset--font-size--x-large)" } },
			"link": { "color": { "text": "var(--wp--preset--color--accent-1)" } },
			"button": { "color": { "background": "var(--wp--preset--color--accent-1)", "text": "var(--wp--preset--color--base)" } }
		},
		"css": "h1, h2, h3 { text-wrap: balance; } p, li { text-wrap: pretty; }"
	}
}
```

An own font goes into `assets/fonts/` with a `fontFace` entry in `settings.typography.fontFamilies`. Use only fonts whose license allows it. Load none from another server.

`parts/header.html`

```html
<!-- wp:group {"style":{"spacing":{"padding":{"top":"var:preset|spacing|40","bottom":"var:preset|spacing|40"}}},"layout":{"type":"constrained"}} -->
<div class="wp-block-group" style="padding-top:var(--wp--preset--spacing--40);padding-bottom:var(--wp--preset--spacing--40)"><!-- wp:group {"align":"wide","layout":{"type":"flex","justifyContent":"space-between"}} -->
<div class="wp-block-group alignwide"><!-- wp:site-title {"level":0} /-->
<!-- wp:navigation {"overlayBackgroundColor":"base","overlayTextColor":"contrast"} /--></div>
<!-- /wp:group --></div>
<!-- /wp:group -->
```

`parts/footer.html`

```html
<!-- wp:group {"style":{"spacing":{"padding":{"top":"var:preset|spacing|60","bottom":"var:preset|spacing|60"}}},"layout":{"type":"constrained"}} -->
<div class="wp-block-group" style="padding-top:var(--wp--preset--spacing--60);padding-bottom:var(--wp--preset--spacing--60)"><!-- wp:site-title {"level":0} /--></div>
<!-- /wp:group -->
```

`templates/page.html`. It prints the page title as the `h1`, so the pages the site already has keep theirs:

```html
<!-- wp:template-part {"slug":"header","tagName":"header"} /-->

<!-- wp:group {"tagName":"main"} -->
<main class="wp-block-group"><!-- wp:group {"layout":{"type":"constrained"}} -->
<div class="wp-block-group"><!-- wp:post-title {"level":1} /--></div>
<!-- /wp:group -->
<!-- wp:post-content {"layout":{"type":"constrained"}} /--></main>
<!-- /wp:group -->

<!-- wp:template-part {"slug":"footer","tagName":"footer"} /-->
```

`templates/page-no-title.html`, for a page that starts with a large picture and its own `h1`:

```html
<!-- wp:template-part {"slug":"header","tagName":"header"} /-->

<!-- wp:group {"tagName":"main","style":{"spacing":{"blockGap":"0"}}} -->
<main class="wp-block-group"><!-- wp:post-content {"layout":{"type":"constrained"}} /--></main>
<!-- /wp:group -->

<!-- wp:template-part {"slug":"footer","tagName":"footer"} /-->
```

Give such a page the template with `"template": "page-no-title"` in `build-page`. `describe-site` lists the names under `templates`. For a page that exists the user picks **Page No Title** under **Template** in its settings. Until then it has two `h1`.

Big photos, sections with a background and price lines are own blocks (skill `easy-fields-blocks`). For a block that spans the screen, the picture reaches both edges and the text stays in the column of the page:

```php
<?php
$acme_wrapper = get_block_wrapper_attributes( array( 'class' => 'alignfull has-global-padding is-layout-constrained' ) );
$acme_picture = function_exists( 'easy_fields_get' )
	? '<div class="alignfull acme-picture">' . easy_fields_get( 'image', $block, array( 'html' => true ) ) . '</div>'
	: '';
```

Its `style.css` in the folder of the block holds `.acme-picture img { display: block; width: 100%; height: auto; }`. It loads with `'style' => 'file:./style.css'` in `block.php`.

A block theme of its own, without a parent, has the same files without the `Template` line, plus `templates/index.html` with the content of `page.html`. Its `theme.json` also needs these keys, a font, and spacing sizes for the padding of header and footer:

```json
{
	"settings": {
		"useRootPaddingAwareAlignments": true,
		"layout": { "contentSize": "42rem", "wideSize": "80rem" },
		"typography": { "fontFamilies": [ { "slug": "body", "name": "Body", "fontFamily": "system-ui, sans-serif" } ] },
		"spacing": { "spacingSizes": [ { "slug": "40", "name": "Small", "size": "1.5rem" }, { "slug": "60", "name": "Large", "size": "3rem" } ] }
	},
	"styles": {
		"typography": { "fontFamily": "var(--wp--preset--font-family--body)" },
		"spacing": { "padding": { "left": "1.5rem", "right": "1.5rem" } }
	}
}
```

The user activates the theme under **Appearance → Themes**. Activate it yourself only on a local website and after a yes. A `theme.json` setting the user changed under Styles wins over the file.

## Before you show the site

The first and the third point change the site. Do them only on a local or test copy and after a yes. Never on a live site: there you only look.

- Save the values of the options page to a file outside the website first, they have no revisions. Then clear them, and look at the header and footer as a visitor. No note such as "Add your phone number" may show. Put the values back and compare them with the file.
- Lists: with more entries than fit on one page the next page can be reached, also with a filter on and without JavaScript.
- **Settings → Reading** on "Your latest posts" and on a page: the front page is right in both. Note what was selected and set it back.
- Scroll slowly and quickly, and click through the menu from the top and from halfway down: the header stays still. Screenshots do not show a jump, so watch it move.
- Open and close the menu on a phone: it closes as smoothly as it opens. WordPress hides it at once, so a movement only for opening ends in a jump.
- Open every template in the Site Editor: no block asks to be recovered.
- Links in patterns lead to pages that exist.
