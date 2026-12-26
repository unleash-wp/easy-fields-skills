# One way to build

Two assistants, or the same one next week, build blocks that look as if one person wrote them. Read this before the first new block of a project.

**What the project has comes first.** Read two or three of its blocks. If they agree on names, folders or CSS, follow them, also where this page says something else. Rename nothing: the name of a field is the key of its stored value.

## Names of fields

| For | Name | Type |
|---|---|---|
| The main line | `title` | `string` |
| Running text | `text` | `textarea`, or `wysiwyg` when it needs links or lists |
| The picture | `image` | `image` |
| The link or button | `link` | `link` with `'with_title' => true`; without it only when another field is the text of the link |
| A second one of these | `link_second`, `image_second` | the same |
| A switch | `show_<what>` | `true_false` |
| Its shape | `look` | `button_group` |
| Its background color | `background` | `color` |

Other content gets a plain noun: `price`, `opens`, `quote`. English, lower case, words joined by `_`, no name of the block in front.

A block is named after what it shows: `hero`, `person`, `faq`, `quote`, `contact`, `hours`, `price`.

## Output of a link

A value with `'html' => true` is escaped, print it as it is. A link that needs a class of its own is read as an array:

```php
$acme_link = (array) easy_fields_get( 'link', $block, array( 'format' => 'array' ) );
$acme_url  = esc_url( (string) ( $acme_link['url'] ?? '' ) );
$acme_text = (string) ( ( $acme_link['title'] ?? '' ) ?: ( $acme_link['url'] ?? '' ) );
if ( '' !== $acme_url ) {
	printf(
		'<a class="acme-card__link wp-element-button" href="%1$s"%2$s>%3$s</a>',
		$acme_url,
		'_blank' === ( $acme_link['target'] ?? '' ) ? ' target="_blank" rel="noopener"' : '',
		esc_html( $acme_text )
	);
}
```

Without a link text the address is printed, as `'html' => true` does it too. A link that disappears without a word is a riddle for the editor.

## Core blocks or one block with fields

Before the first block of a website, find out how its owner wants to change it later. **The default is one block with fields per section:** click it, fill it in, done. The design stays as it is, and an assistant can change single values safely. When the owner wants to build freely, make the sections of WordPress blocks.

| The editor wants to | Build it as |
|---|---|
| write freely, move, add and remove parts, mix in other blocks | WordPress blocks, saved as a pattern |
| click a section, fill in a few fields and be done; the design must stay as it is | one block with fields |
| use a WordPress block that lacks one or two settings | `'extends' => 'core/button'` |
| show the same data in several places | post fields or an options page, printed by a block |

The same section can be either. Questions and answers as `core/accordion`: any number of questions, and any block inside an answer. As one block with fields: a heading and one tab per question, nobody can break the layout, but the number of questions is fixed.

Ask this once for the whole website, not for each block, and wait for the answer before you build. Only when the user tells you to decide, take the default and say so in one sentence. When you add to a website that exists, follow what is there. Keep to one way for the same kind of section on the whole site.

Either way, never rebuild what WordPress does well: `core/navigation`, `core/breadcrumbs`, `core/query`, `core/social-links`, `core/table`, and the text of posts. Style these in `theme.json` or with a block style.

A block with fields may still print a WordPress block: write its markup once in the render file and pass it through `do_blocks()`. Keyboard, screen reader and movement then come from WordPress. Never rebuild those yourself.

Templates and template parts are made of WordPress blocks. Put a block with fields there only for what WordPress cannot do.

## Order

Content, picture, link, look: in every block. Up to six fields stand in one list. With more, use tabs with these names, and leave out the ones you do not need: `tab_content`, `tab_image`, `tab_link`, `tab_display`.

Each field has a `label`. A `help` is one sentence and says what the label cannot. A field appears only when it has an effect: use `conditions`.

Several entries of the same kind in one block, such as six boxes: one `tab` per entry, named `Box 1`, `Box 2`. Every entry is then one click away and nobody scrolls. Keep the names short, so all tabs fit in one line; from about eight on use `'placement' => 'left'`. No `accordion` for entries. An `accordion` is for a few extra settings that most editors never open.

A color is always a `color` field, never a `select` with names like Light or Accent. Editors then see the real colors of the theme. Leave out `custom`, so the text color can follow: map each palette slug to its text color in `render.php`, and an empty value to the default look. A `select` or `button_group` is right for a shape, such as Filled or Outline.

## Where editors fill them

All fields of one block stand in one place. Count them, without `tab`, `accordion` and `message`:

1. A picture, a link or tabs among them, however few they are, more than twelve, or several entries of the same kind: `panel`
2. Up to four others: `sidebar`
3. Five to twelve, all of them short text, numbers or choices: `inline`

This goes for every new block of the project, so editors always know where to look. Do not pick `live` unless the user asks for it: it splits a block in two, texts in the preview and the rest behind a button. The one exception to "one place" is the look or the color of a block with `inline` or `panel`: with `'edit_in' => 'sidebar'` it stays in the sidebar, where WordPress has such settings too. Do it in all blocks of the project or in none.

Fields of a post stay in the sidebar.

## Looks, not design settings

Editors choose between finished shapes, never single values. No fields for spacing, font size, width or CSS.

```php
'look' => array(
	'type'    => 'button_group',
	'label'   => 'Look',
	'choices' => array( 'filled' => 'Filled', 'outline' => 'Outline' ),
	'default' => 'filled',
),
```

Two to four choices, named by what people see. The output adds one class, `acme-card--outline`, and the CSS says what it means. No second look needed? Leave the field out.

## Colors and pictures as a background

A block gets a color field when editors are meant to choose its background, such as a section or six tiles that differ. Otherwise the theme decides and there is no field.

```php
'background' => array( 'type' => 'color', 'label' => 'Background' ),
```

- Without `custom` the editor offers the palettes, no free choice: the colors of the theme, and the standard colors of WordPress too, unless `theme.json` has `"defaultPalette": false` under `settings.color`. Set that in a new theme. In a theme that exists ask first. The stored value is `var:preset|color|slug`, the value you read is `var(--wp--preset--color--slug)`.
- The text color is never a second field. Keep one list, slug to text color, in one function of the theme or plugin and use it in every block that needs it. An empty value and a color that no longer exists get the default look. Check each pair: 4.5 to 1 for text. Easy Fields has no function that gives the slug, so take it from the value you read:

  ```php
  /** The text color for a background that easy_fields_get() gave, '' for the default look. */
  function acme_text_color( $background ) {
  	$pairs = array( 'base' => 'contrast', 'contrast' => 'base', 'accent-1' => 'contrast' );
  	$slug  = preg_match( '/^var\(--wp--preset--color--([a-z0-9-]+)\)$/D', (string) $background, $match ) ? $match[1] : '';
  	if ( isset( $pairs[ $slug ] ) ) {
  		return 'var(--wp--preset--color--' . $pairs[ $slug ] . ')';
  	}

  	// A color that is not in the list, such as one of WordPress: black or white, whichever reads better.
  	foreach ( (array) wp_get_global_settings( array( 'color', 'palette' ) ) as $colors ) {
  		foreach ( (array) $colors as $color ) {
  			$same = '' !== $slug && str_replace( '-', '', strtolower( $color['slug'] ?? '' ) ) === str_replace( '-', '', $slug );
  			if ( $same && 3 === sscanf( $color['color'] ?? '', '#%2x%2x%2x', $r, $g, $b ) ) {
  				return 0.2126 * ( $r / 255 ) ** 2.2 + 0.7152 * ( $g / 255 ) ** 2.2 + 0.0722 * ( $b / 255 ) ** 2.2 > 0.179 ? 'black' : 'white';
  			}
  		}
  	}

  	return '';
  }
  ```

  Write the slugs as they stand in the CSS: a color `accent1` in `theme.json` is `accent-1` there.
- Color and picture together are two fields. The picture lies on top of the color, so the color shows while it loads and when it is empty.
- Text on a picture needs a dark or light layer between them, set in the CSS and strong enough for the brightest photo. No field for its strength.

## Files and CSS

- New blocks stand in `blocks/<slug>/` with a `block.php`. A project that registers its blocks with `register_block_type()` stays with that. Do not mix.
- One output per file.
- CSS classes: `acme-card`, `acme-card__title`, `acme-card--dark`. The prefix is that of the theme or plugin, the same for functions.
- What two blocks need, each has in its own folder. A few repeated lines are better than a block that breaks when it moves.
- One block shows one thing: one person, one question. Several stand in a core Group, or in one block of yours that takes only them, see [inner-blocks.md](inner-blocks.md). A question that opens is `<details>` with `<summary>`, no script.
- The `title` of a section prints as `h2`. The title of one item that stands beside others under such a heading, such as a card, a person or an entry, prints as `h3`. A block at the top of a page prints `h1` only when the template shows no page title.
- Labels are in the language of the people who edit the site. In a theme for others they are English and inside `__()`.
- Every block has a `title`, one sentence of `description`, an `icon` and an `example`.

## A block you can move

Copy the folder to another theme and the block works there, in the colors and type of that theme.

- Everything the block needs is in its folder: `block.php`, `render.php`, `style.css`, `view.js` if it moves, and the `.scss` source beside its `.css` if the project uses Sass. Name the files in `block.php`: `'style' => 'file:./style.css'`, `'view_script_module' => 'file:./view.js'`.
- **Only `block.php` reads `file:` paths.** With your own `register_block_type( 'acme/card', array( ... ) )` WordPress ignores them without a word. There register the files on `init` before the block and pass their names. The files of the block still stand together in one folder, but outside `blocks/`, such as `inc/card/`: in `blocks/` a folder without `block.php` is an error for the check of Easy Fields. `view.asset.php` is not read on this way, so name the imported module yourself, here the one of the Interactivity API. WordPress lists its ID in `wp-includes/script-modules.php`, look it up there:

  ```php
  wp_register_style( 'acme-card', get_theme_file_uri( 'inc/card/style.css' ), array(), '1.0.0' );
  // Write the ID of the module in place of $interactivity.
  wp_register_script_module( 'acme/card', get_theme_file_uri( 'inc/card/view.js' ), array( $interactivity ), '1.0.0' );
  ```

  And in the args of the block:

  ```php
  'style_handles'          => array( 'acme-card' ),
  'view_script_module_ids' => array( 'acme/card' ),
  ```

- Never put the CSS or JavaScript of a block into the files of the theme. The theme holds only what every page needs: presets, base styles, header and footer.
- Movement and state on the page use the Interactivity API of WordPress: `'supports' => array( 'interactivity' => true )` and `data-wp-*` attributes in `render.php`. `view.js` imports the script module of this API by its ID, which stands in `wp-includes/script-modules.php`. Without a build step a file `view.asset.php` beside it has to return an array with two keys: `dependencies`, a list with the ID of that module, and `version`. Without this file the browser does not find the module. Raise `version` with every change of `view.js`, or browsers keep the old file. The outer element names the store, without it every other `data-wp-*` does nothing:

  ```html
  <div data-wp-interactive="acme/card" data-wp-context='{"open":false}'>
  	<button data-wp-on--click="actions.toggle" data-wp-bind--aria-expanded="context.open">More</button>
  	<div data-wp-bind--hidden="!context.open">The rest of the text</div>
  </div>
  ```

  ```js
  // Not complete yet: the first line of the file has to import store and getContext by the ID of the module.
  store( 'acme/card', { actions: { toggle() { const context = getContext(); context.open = ! context.open; } } } );
  ```

- `render.php` prints the finished first state, so the block is right before the script runs and without it. What CSS can do alone needs no script.
- The Sass source of a block uses no file outside its folder, or it cannot be compiled after a move. No function of the theme without `function_exists()`.
- Colors, sizes and spacing come from the presets of the theme, always with a fallback: `var(--wp--preset--color--accent-1, currentColor)`, `var(--wp--preset--spacing--40, 1.5rem)`. No hex values.
- A theme without presets: say so and offer to add them. Until the user agrees, the fallbacks carry the block, and `theme.json` stays as it is.
- In a new theme name the presets as the default themes of WordPress do: colors `base`, `contrast`, `accent-1` to `accent-6`; spacing `20` to `80`; font sizes `small`, `medium`, `large`, `x-large`, `xx-large`. Only then do blocks fit from one theme to the next.
- Space between the parts of a block comes from `gap` on their container, a grid or a flex column, with a spacing preset. The parts have `margin: 0`, so an empty field leaves no hole. Under a very large heading look at the letters that reach down, such as g and p: they must not come close to the next line.
- Layout answers to the width of the block, not of the screen: container queries, or a grid with `repeat(auto-fit, minmax(min(100%, 16rem), 1fr))`.
- For rows and columns of blocks use the Grid of the core Group block. Do not suggest a grid block of your own. When the user asks for one, for example a section with two fixed columns, build it with `inner_blocks`: [inner-blocks.md](inner-blocks.md).

## Leave a note for the next one

Write the decisions into the `README.md` of the theme or plugin, under `## How blocks are built here`: prefix, place of the files, edit mode, names that differ from this page, and the looks. Five to ten lines. It belongs to the work, do not wait to be asked. Only before you change a README that exists, show the user the lines. Next time, read it first.
