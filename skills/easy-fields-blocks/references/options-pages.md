# Options pages

An admin page with fields, stored as options. Register the page first, then its fields, both on `init`, in `functions.php` or a plugin of your own.

```php
add_action(
	'init',
	static function () {
		if ( ! function_exists( 'easy_fields_register_options_page' ) ) {
			return;
		}
		easy_fields_register_options_page(
			array(
				'menu_slug'  => 'site-settings',
				'page_title' => 'Site settings',
			)
		);
		easy_fields_register_options_fields(
			'site-settings',
			array(
				'phone' => array( 'type' => 'tel', 'label' => 'Phone' ),
				'logo'  => array( 'type' => 'image', 'label' => 'Logo' ),
			)
		);
	}
);
```

- `menu_slug` takes letters, digits, `_` and `-`. The page needs `manage_options` unless you set another `capability`.
- Also possible: `menu_title`, `parent_slug`, `icon_url`, `position`, `post_id`, `autoload`.
- Group many fields with `tab`. `'placement' => 'left'` puts the tabs beside the fields.
- A save stores only the fields that changed, and never writes over an option that another plugin stored.
- Values are stored as `<post_id>_<field>`. The default `post_id` is `options`, so `phone` is `options_phone`.

Read where you print, and escape:

```php
if ( function_exists( 'easy_fields_get_option' ) ) {
	echo esc_html( (string) easy_fields_get_option( 'phone' ) );
}
```

To show the values on every page, such as the address in the footer, register a block with no fields of its own. It needs `autoRegister`, or the editor does not know it:

```php
function acme_render_contact() {
	if ( ! function_exists( 'easy_fields_get_option' ) ) {
		return '';
	}
	return sprintf( '<div %1$s>%2$s</div>', get_block_wrapper_attributes(), esc_html( (string) easy_fields_get_option( 'phone' ) ) );
}

add_action(
	'init',
	static function () {
		register_block_type(
			'acme/contact',
			array(
				'title'           => 'Contact',
				'supports'        => array( 'autoRegister' => true ),
				'render_callback' => 'acme_render_contact',
			)
		);
	}
);
```

Put `<!-- wp:acme/contact /-->` into `parts/footer.html`.

## Starter content

Fill a page from code with `easy_fields_update_option()`, not with `update_option()`: it checks and stores the value as the page does. The page and its fields must be registered in the same request, so run it after `init`, for example from a PHP file that WP-CLI runs once. Only on a local or test copy. Look at the stored value first, it has no revisions, and replace one that is filled only after a yes:

```php
<?php
$saved = easy_fields_update_option( 'phone', '+41 44 000 00 00' );
if ( is_wp_error( $saved ) ) {
	echo $saved->get_error_message();
}
```

Over a connection the same is `easy-fields/get-options-values` and `easy-fields/update-options-values` with the slug as `page`: they need the `capability` of the page, `dry_run` checks first, and `rejected` names what was not saved.

`easy_fields_update_option()` returns `true` or a `WP_Error`. It asks for no capability, so never pass it a visitor's input unchecked.

A page with another `post_id`: `easy_fields_get_option( 'phone', 'footer' )` and `easy_fields_update_option( 'phone', $value, 'footer' )`.
