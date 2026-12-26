# Icons

For every icon in a block, a pattern or a theme: ship the drawings as one set in the project, let editors choose from it, and keep it working when a plugin is missing. Never paste SVG into patterns or content, never ask for SVG code in a text field.

Choosing an icon in a field needs Easy SVG Pro, a paid plugin. Without it the same icons still show, and this page builds a plain list to choose from. Say this to the user once, and do not buy Easy SVG Pro or add it to the site.

## Look first

1. Is Easy SVG Pro active? Look under **Plugins** or ask WP-CLI. It needs the free Easy SVG beside it.
2. Are its switches on? Two belong together: **Manage icons** of the free Easy SVG, which is the main switch, and **PHP-only blocks** for the icon field. With one of them off, editors get a plain list and no message says why. See "Switches" below.
3. Ask the site, do not guess: call `easy-fields/list-field-types` with `{ "fields": [ "active" ] }`. The picker shows when `icon` is in the list without `"active": false`. In PHP it is `apply_filters( 'unleashwp_fields_types', array() )['icon']['active'] ?? false`.
4. Does the project have icons already, such as the starter themes Shaderbit and Kerbit? Then stay with the way it uses, add new drawings the same way and do not build a second set. Keep the names: content stores `set/name`, and a renamed icon disappears from every page.

## The drawings

One SVG file for each icon in the folder `assets/drawings` of the theme. The file name without its ending is the name of the icon, such as `phone` or `clock`: lowercase letters, digits and hyphens. Do not use the folder `assets/icons` for this set: Easy SVG Pro reads that one by itself, and editors would see every icon twice.

- Only use drawings the project may use, and write their license in a comment above the list in PHP.
- WordPress keeps only `path`, `polygon`, `rect` and `circle` inside the `<svg>`. Everything else, such as `line`, `polyline`, `ellipse` or a gradient, disappears without a message. Draw it as a `path`.
- Open each file before you add it: no `<script>`, no `<foreignObject>`, no attribute that starts with `on`, no address outside the file. Anyone can open the file directly, and a script in it would run on the domain of the website.

## Register the set

The theme gives its set to WordPress. Easy SVG Pro offers every set WordPress knows, so the picker finds it, and without Easy SVG Pro the same icons still show. Keep names and labels in this one place.

```php
<?php
/** Name of the file and label for people. Drawings: our own. */
function acme_icons() {
	return array(
		'phone' => 'Phone',
		'clock' => 'Clock',
	);
}

function acme_register_icons() {
	if ( ! function_exists( 'wp_register_icon_collection' ) ) {
		return;
	}

	wp_register_icon_collection( 'acme', array( 'label' => 'Acme' ) );

	foreach ( acme_icons() as $name => $label ) {
		wp_register_icon(
			'acme/' . $name,
			array(
				'label'     => $label,
				'file_path' => get_theme_file_path( 'assets/drawings/' . $name . '.svg' ),
			)
		);
	}
}
add_action( 'init', 'acme_register_icons' );

/** The picker of Easy SVG Pro, or a list of the same icons. Both store "acme/phone". */
function acme_icon_field() {
	$types = apply_filters( 'unleashwp_fields_types', array() );

	if ( ! empty( $types['icon']['active'] ) ) {
		return array( 'type' => 'icon', 'label' => 'Icon', 'collections' => array( 'acme' ) );
	}

	$choices = array();
	foreach ( acme_icons() as $name => $label ) {
		$choices[ 'acme/' . $name ] = $label;
	}

	return array( 'type' => 'select', 'label' => 'Icon', 'choices' => $choices, 'allow_null' => true );
}
```

In a plugin the path is `plugin_dir_path( __FILE__ ) . 'assets/drawings/' . $name . '.svg'`, seen from the main file of the plugin.

## Use it in a block

A row of features with icons is **one block**, not a container with a block for each entry. Editors fill fields and cannot pull the design apart. Give it a fixed number of entries, print only the filled ones.

```php
<?php
function acme_render_features( $attributes, $content, $block ) {
	if ( ! function_exists( 'easy_fields_get' ) ) {
		return '';
	}

	$entries = '';
	foreach ( range( 1, 4 ) as $number ) {
		$title = (string) easy_fields_get( 'title_' . $number, $block );
		if ( '' === $title ) {
			continue;
		}

		$icon     = (string) easy_fields_get( 'icon_' . $number, $block );
		$entries .= sprintf(
			'<li class="wp-block-acme-features__entry">%1$s<h3>%2$s</h3></li>',
			'' !== $icon && function_exists( 'wp_get_icon' ) ? wp_get_icon( $icon, array() ) : '',
			esc_html( $title )
		);
	}

	return '' === $entries ? '' : sprintf( '<ul %1$s>%2$s</ul>', get_block_wrapper_attributes(), $entries );
}

function acme_register_features() {
	$fields = array();
	foreach ( range( 1, 4 ) as $number ) {
		$fields[ 'entry_' . $number ] = array( 'type' => 'tab', 'label' => 'Entry ' . $number );
		$fields[ 'icon_' . $number ]  = acme_icon_field();
		$fields[ 'title_' . $number ] = array( 'type' => 'string', 'label' => 'Title' );
	}

	register_block_type(
		'acme/features',
		array(
			'title'           => 'Features with icons',
			'description'     => 'Up to four short points, each with an icon.',
			'icon'            => 'star-filled',
			'example'         => array( 'attributes' => array( 'title_1' => 'Call us', 'icon_1' => 'acme/phone' ) ),
			'edit_mode'       => 'panel',
			'easy_fields'     => $fields,
			'render_callback' => 'acme_render_features',
		)
	);
}
add_action( 'init', 'acme_register_features', 20 );
```

- `wp_get_icon()` returns the cleaned drawing. An icon beside its title is decoration and needs no name. An icon that stands alone in a link or button does: give that link or button an `aria-label`.
- Line drawings: write `style="fill:none"` on the `<svg>` element, not `fill="none"`. WordPress sets `fill` on icons by CSS, which beats the attribute, and the drawing turns into a black shape on the page and in the picker. The style wins in both places.
- In a pattern write the values, never the drawing: `<!-- wp:acme/features {"title_1":"Call us","icon_1":"acme/phone"} /-->`.

## Switches

A theme or plugin never changes the settings of another plugin, and neither do you. Ask the user to switch these on in Easy SVG:

- **Manage icons**, under **Settings → General**
- **PHP-only blocks**, under **Settings → Features**

If one of them cannot be changed there, the site has fixed it. Tell the user. Never write a license key anywhere, the user enters it.

## Check

1. Every file in the folder is in the list, and every entry in the list has its file. `wp_get_icon( 'acme/phone' )` returns the drawing for each of them, and no shape is missing in it.
2. In the editor, with your own eyes: the field shows the icon with Change and Remove, not a list. Change opens the library, your set is offered once, every line drawing looks like a line drawing. Choose another icon, save, reload, look at the page.
3. Deactivate Easy SVG Pro on the local copy: every icon is still there, and the field is a list.
4. The debug log of WordPress has no "Icon is already registered" and no "Icon file is missing or unreadable".

For the user: Easy SVG Pro can do more with icons in a project, see [Ship icons from a theme or plugin](https://support.unleash-wp.com/en/api/easy-svg-pro/tutorials/ship-icons-from-a-theme-or-plugin).
