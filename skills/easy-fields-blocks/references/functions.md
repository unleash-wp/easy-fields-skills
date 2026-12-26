# Functions and hooks

All functions exist from `plugins_loaded` on. Wrap calls in themes in `function_exists()` when the site may run without the plugin.

## Read

### `easy_fields_get( string $name, $block, array $args = array() ): mixed`

`$block` is one of: the `WP_Block` of a render (`$block`), a block name with `$args['attributes']`, a post ID or `WP_Post`.

| Args | Effect |
|---|---|
| `'html' => true` | the value ready to print, see [field-types.md](field-types.md) |
| `'format'` | `select`, `radio`, `button_group`, `checkbox`: `value`, `label`, `array`. `link`: `array`. Dates: a PHP date format. `tel`: `number` |
| `'size'`, `'attr'` | `image` |
| `'attributes'` | the attributes when `$block` is a name |

- Empty field: the type's empty value, `null`, `''`, `false` or `array()`.
- Unknown field, unknown block, `null`, a post that does not exist: `null`.
- A value left in a block under a name no field defines is returned cleaned as text. It is not a sign that the field exists.
- A type that throws: `null`, with a notice. The page stays.
- Values are clean, not escaped, unless `html` is set. `true_false` and `boolean` give `''` with `html`. Dates and times give `null` with `html` when empty.
- Hook: any render, or templates after `init`.
- Common mistake: printing a value without escaping. The check of Easy Fields reports it in `render.php`.

```php
$title = (string) easy_fields_get( 'title', $block );
echo esc_html( $title );
```

### `easy_fields_get_option( string $name, string $post_id = 'options', array $args = array() ): mixed`

The value of an options page field. An unsaved field gives its `default`, else the empty value. An unknown field or a bad `post_id` (such as `user_1`) gives `null`.

```php
echo esc_html( (string) easy_fields_get_option( 'acme_phone' ) );
```

## Write

### `easy_fields_update_option( string $name, $value, string $post_id = 'options' )`

Returns `true` or a `WP_Error`. It saves as the page does, with the same checks. `null` clears the field. It asks for no capability: never pass it user input unchecked. Errors: `<name> is no field of an options page.`, `<label> is required. Fill it in and save again.`, or that the option exists without the reference. Call it after the page is registered (`init` or later). Never seed with `update_option()`.

Post fields are post meta: write with `update_post_meta()` or the REST API, and only with valid values, see [data-safety.md](data-safety.md).

## Register

Use `init` for all of these.

### `easy_fields_register_group( string $post_type, array $fields, array $args = array() ): array`

`$args`: `title`, `name`, `style` (`plain`, `panel`, `rows`), `position` (`sidebar`, `main`). Returns the field keys that were accepted. A rejected field is left out with a notice, for example `post type "book", field "a.b": the key must start with a letter and hold only letters, digits, "_" and "-"`. A wrong `style` or `position` is named and the default is used. A post type without `show_in_rest` and `editor` gets the notice that its fields are not shown. Key: letters, digits, `_`, `-`, start with a letter, up to 64.

### `easy_fields_register_options_page( array $args ): ?string`

Returns the menu slug or `null`. Needs `menu_slug`; other args: `page_title`, `menu_title`, `parent_slug`, `capability`, `post_id`, `icon_url`, `position`, `autoload`, `redirect`.

### `easy_fields_register_options_fields( string $menu_slug, array $fields, array $args = array() ): array`

Register the page first, else the notice is `register the page before its fields` and the result is empty. A field whose option belongs to WordPress core or to another field is refused. Example: [options-pages.md](options-pages.md).

### `easy_fields_extend_block( array $args ): bool`

`extends` (a block name), `title`, `easy_fields`. `false` only for a bad `extends`. `true` for a block that is not registered; the notice `is no block this site registers` follows on `wp_loaded`. Example: [existing-blocks.md](existing-blocks.md).

## Helpers

- `easy_fields_link_target( $value ): string` turns typed text into an address: `example.com` to `https://example.com`, a search word to `''`.
- `easy_fields_printed_html(): array` is the list for `wp_kses()` when you print `oembed` or `wysiwyg` output.
- `easy_fields_url()` and `unleashwp_field_url()` are deprecated. Use `easy_fields_get()`.

## Filters

| Hook | Arguments | Use |
|---|---|---|
| `easy_fields_block_folders` | `$dirs` | add your `blocks` folder |
| `easy_fields_field_folders` | `$dirs` | add your `fields` folder |
| `easy_fields_validate_value` | `$result, $value, $field, $context` | refuse a post or option value: return a `WP_Error` or a text. `$context` is `post` or `option` |
| `unleashwp_fields_value` | `$value, $name, $type, $block_name, $args` | change what `easy_fields_get()` returns; it runs last, so escape yourself when `$args['html']` is `true` |
| `unleashwp_fields_visible` | `$visible, $name, $field, $data, $by_rules` | conditions hide nothing on the page until you use this filter; `return $by_rules` makes them |
| `easy_fields_link_url` | `$url` | change a link address on read |
| `easy_fields_object_id` | `$id, 'attachment'` | a translated attachment |
| `easy_fields_bindable_attributes` | `$names, $block_type, $attributes` | which attributes can take Block Bindings |
| `unleashwp_fields_types` | `$types` | add a field type named `vendor/name` |
| `unleashwp_fields_extend_type` | `$extension, $name` | add options or scripts to a type, never replace one |
| `unleashwp_fields_toolbar` | `$settings, $attribute, $block` | change or remove a field's toolbar button |

Action: `unleashwp_fields_loaded` with the library version.

## JavaScript

Editor only. Script handle `unleashwp-fields`; make your script depend on it. The script adds the object `unleashwp.fields` to the global object of the page. The first four rows are its functions.

| API | Use |
|---|---|
| `register( name, Component, { toolbar } )` | the control of a custom type. Returns `false` if the name is taken |
| `get( name )` | a registered control |
| `Control( props )` | draw a field in your own block; props `type`, `value`, `onChange`, `label`, `help`, `options` |
| `ToolbarButton( props )` | the toolbar variant of a type, or `null` |
| `wp.hooks.addFilter( 'unleashwp.fields.component', ns, ( Component, name ) => ... )` | wrap the control of a type |
| handle `unleashwp-fields-controls` | depend on it in a JavaScript block to load every type's control; add it only if `wp_script_is( 'unleashwp-fields-controls', 'registered' )` |

A control gets `data`, `field` (`id`, `label`, `type`, `options`) and `onChange( { [ field.id ]: value } )`. Registering a type in PHP:

```php
add_filter(
	'unleashwp_fields_types',
	static function ( $types ) {
		$types['acme/stars'] = array(
			'attribute_type' => 'integer',
			'options'        => array( 'max' ),
			'options_schema' => array( 'max' => array( 'type' => 'integer' ) ),
			'script'         => 'acme-stars',
			'sanitize'       => static fn( $value, $options ) => is_numeric( $value ) ? max( 0, min( (int) $value, (int) ( $options['max'] ?? 5 ) ) ) : 0,
		);
		return $types;
	}
);
```

Register the script `acme-stars` on `init` with `unleashwp-fields` as a dependency. A `check`, `schema`, `get` or `accepts` callable is optional.

If a type has its own `get`, Easy Fields does not escape for it. When `$args['html']` is `true`, `get` must return escaped HTML: `esc_html()` for text, `wp_kses_post()` for HTML. The same goes for `unleashwp_fields_value`: it runs last. The check of Easy Fields cannot see this mistake.

## Post fields in your own JavaScript

Post fields are registered post meta, so core's entity API reads and writes them in the post editor:

```js
const [ meta, setMeta ] = wp.coreData.useEntityProp( 'postType', postType, 'meta' );
setMeta( { ...meta, acme_subtitle: 'New' } );
```

## Command line

The plugin adds a command named `easy-fields` to WP-CLI. Its built-in help shows how to call it.

- `check` reads definitions and `render.php`, of all folders or of the paths you name. With the option `content` it reads stored values, with `post` only those of some posts. The option `format` gives JSON. It ends with 0 when clean, 1 with problems, 2 after a wrong call.
- `render` prints the HTML of a block. The option `attributes` takes its values as JSON.
