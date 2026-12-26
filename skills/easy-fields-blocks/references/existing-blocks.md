# Add fields to a block that exists

Look first at how the block is registered, then add to it. Do not rebuild it, and do not rename it: saved posts hold its name and its attributes.

| You find | What you add |
|---|---|
| `register_block_type( 'name', array(...) )` in PHP | `'easy_fields'` in that array, output in its `render_callback( $attributes, $content, $block )` |
| A folder with `block.json` and no JavaScript of its own | `'easy_fields'` in the second argument: `register_block_type( __DIR__ . '/blocks/team', array( 'easy_fields' => ... ) )`, output in its `render.php` |
| A block with its own JavaScript, or from another plugin | `easy_fields_extend_block()` on `init`, output in your own `render.php` or a `render_block` filter |

- A folder with `block.json` in the `blocks/` folder of the theme stays where it is. The check of Easy Fields without a path then ends with 1 and says `has no block.php` for it. That line alone is no mistake of yours: tell the user, and move or rename nothing for it.
- `'easy_fields'` and `'edit_mode'` inside `block.json` are not read.
- A folder `blocks/<slug>/block.php` and your own `register_block_type()` for the same name do not go together: one of the two is refused with a notice.
- A name in `attributes` wins over a field of the same name. The field is left out with a notice.
- Core's own field stays a core field. Once the block has a field that Easy Fields draws (any type except a plain `string`, `integer`, `number` or `boolean`), or an `edit_mode` other than `sidebar`, core's fields move into the same panel and follow `edit_mode`.
- An image you add comes without CSS and can show in its full size. Give the field a `'size'`, such as `medium`, and the image a rule in the CSS of the block, at least `max-width: 100%; height: auto`.
- Guard every output with `function_exists( 'easy_fields_get' )`, so the block renders without the plugin.

## Turn an attribute into a field

Read [data-safety.md](data-safety.md) first. Move the entry out of `attributes` and into `easy_fields` under the same name only when the stored kind stays the same:

| Stored now | Field that keeps it |
|---|---|
| string | `string`, `textarea`, or `select` whose `choices` hold every value in use |
| string with an address | `link` (also with `with_title`) |
| attachment ID as integer | `image`, `file` |
| boolean | `true_false` |

An address of a picture is a string, and `image` stores an ID. The editor would drop the address on the next save. Keep the old attribute, add the image field under a new name and fall back to the old one:

```php
$photo = function_exists( 'easy_fields_get' ) ? (string) easy_fields_get( 'photo', $block, array( 'html' => true ) ) : '';
if ( '' === $photo && '' !== ( $attributes['photo_url'] ?? '' ) ) {
	$photo = '<img src="' . esc_url( $attributes['photo_url'] ) . '" alt="">';
}
```

After a conversion the attribute belongs to Easy Fields. Without the plugin WordPress no longer knows it: the render gets the value only from the block comment (use `?? ''`, the default is gone), and a save in the editor drops it from the block. The copy described below brings it back, but only in a post that was saved once after the conversion.

## A known mistake when saving

It concerns only a block that sets `autoRegister` itself in `register_block_type()` and has `easy_fields`. When someone opens a saved post and changes nothing but field values of this block, the editor does not offer **Save**, and after a reload the new values are gone. Folder blocks and blocks without their own `autoRegister` are not affected.

- Look at the version first, under **Plugins** or with WP-CLI.
- With 1.0.0 tell the user before they edit such a block: change something else in the post too, for example the title, then **Save** appears and stores everything.
- Prove it: save, load the editor again and see that the value is still there. Do not take `autoRegister` away from a block in use to get around it.

## Values without the plugin

The saved values are in the block comment. While Easy Fields is off, WordPress does not know the fields added through `easy_fields`.

- The block does not set `autoRegister` itself (every new block): the editor does not know the block either and leaves it as it is. Nothing to do. Never add `autoRegister` to such a block.
- The block sets `autoRegister` itself (an existing PHP-only block): the editor knows the block, but not the new fields. When a post is saved with Easy Fields, a second copy of their values goes into the block's `metadata`, and they come back from there. So save posts that already hold the block once before the plugin is switched off: in the editor together with another change, see below, or with `wp_update_post( array( 'ID' => 12 ) )`, in WP-CLI with its option `user` set to an Administrator, on a multisite to a Super Admin. Without a user WordPress takes some HTML out of the post. The call keeps title and text. If you cannot do that, declare the fields as plain `attributes` while it is off, with the type each field stores:

```php
<?php
add_filter(
	'register_block_type_args',
	static function ( $args, $name ) {
		if ( function_exists( 'easy_fields_get' ) || 'acme/notice' !== $name ) {
			return $args;
		}
		$args['attributes']['photo'] = array( 'type' => 'integer' );
		$args['attributes']['more']  = array( 'type' => 'string' );
		return $args;
	},
	10,
	2
);
```

| Field | `type` |
|---|---|
| `string`, `textarea`, `wysiwyg`, `radio`, `button_group`, `color`, `email`, `url`, `tel`, dates, `oembed`, `link` | `string` |
| `link` with `with_title` | `array( 'object', 'string' )` |
| `integer`, `image`, `file` | `integer` |
| `number` | `number` |
| `boolean`, `true_false` | `boolean` |
| `select` | `string`, with `multiple` `array` |
| `checkbox` | `array` |

Fields added with `easy_fields_extend_block()` need no filter: they keep the same copy.

## Full example

A PHP-only block with a title, then a picture and a link added:

```php
<?php
function acme_render_notice( $attributes, $content, $block ) {
	$has   = function_exists( 'easy_fields_get' );
	$photo = $has ? (string) easy_fields_get( 'photo', $block, array( 'html' => true ) ) : '';
	$more  = $has ? esc_url( (string) easy_fields_get( 'more', $block ) ) : '';

	return sprintf(
		'<div %1$s>%2$s<p>%3$s</p>%4$s</div>',
		get_block_wrapper_attributes(),
		$photo,
		esc_html( $attributes['title'] ),
		'' === $more ? '' : '<a href="' . $more . '">Read more</a>'
	);
}

add_action(
	'init',
	static function () {
		register_block_type(
			'acme/notice',
			array(
				'title'           => 'Notice',
				'attributes'      => array(
					'title' => array( 'label' => 'Title', 'type' => 'string', 'default' => 'Good to know' ),
				),
				'supports'        => array( 'autoRegister' => true ),
				'easy_fields'     => array(
					'photo' => array( 'type' => 'image', 'label' => 'Photo' ),
					'more'  => array( 'type' => 'link', 'label' => 'More link' ),
				),
				'render_callback' => 'acme_render_notice',
			)
		);
	}
);
```

For a block of another plugin:

```php
<?php
add_action(
	'init',
	static function () {
		if ( ! function_exists( 'easy_fields_extend_block' ) ) {
			return;
		}
		easy_fields_extend_block(
			array(
				'extends'     => 'core/button',
				'title'       => 'Tracking',
				'easy_fields' => array(
					'campaign' => array( 'type' => 'string', 'label' => 'Campaign' ),
				),
			)
		);
	}
);
```

An extension reads only `extends`, `title` and `easy_fields`. Its fields sit in the block settings; `edit_mode` does not apply. A `render.php` beside it is never used, and the check of Easy Fields says so. The block prints nothing new on its own: read the value in your code with `easy_fields_get( 'campaign', $instance )`, where `$instance` is the third argument of `render_block_core/button`.

Change the block's HTML with `WP_HTML_Tag_Processor`, not with string replacement:

```php
<?php
add_filter(
	'render_block_core/button',
	static function ( $content, $block, $instance ) {
		if ( ! function_exists( 'easy_fields_get' ) ) {
			return $content;
		}
		$campaign = (string) easy_fields_get( 'campaign', $instance );
		$html     = new WP_HTML_Tag_Processor( $content );
		if ( '' === $campaign || ! $html->next_tag( 'a' ) || ! is_string( $html->get_attribute( 'href' ) ) ) {
			return $content;
		}
		$url = add_query_arg( 'utm_campaign', rawurlencode( $campaign ), $html->get_attribute( 'href' ) );
		$html->set_attribute( 'href', esc_url( $url ) );
		return $html->get_updated_html();
	},
	10,
	3
);
```
