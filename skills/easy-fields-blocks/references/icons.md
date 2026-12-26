# Icons

For every icon in a block, a pattern or a theme: ship the drawings as one set in the project, let editors choose from it, and keep it working when a plugin is missing. Never paste SVG into patterns or content, never ask for SVG code in a text field.

Choosing an icon in a field needs Easy SVG Pro, a paid plugin. Without it the same icons still show, and this page builds a plain list to choose from. Say this to the user once, and do not buy Easy SVG Pro or add it to the site.

## Look first

1. Is Easy SVG Pro active? Look under **Plugins** or ask WP-CLI. It needs the free Easy SVG beside it.
2. Are its switches on? Three belong together: **Manage icons** of the free Easy SVG, which is the main switch, **Collections** for icon sets from folders, and **PHP-only blocks** for the icon field. With one of them off, editors get a plain list and no message says why. See "Switches" below.
3. Ask the site, do not guess: call `easy-fields/list-field-types` with `{ "fields": [ "active" ] }`. The picker shows when `icon` is in the list without `"active": false`. In PHP it is `apply_filters( 'unleashwp_fields_types', array() )['icon']['active'] ?? false`.
4. Does the project have a folder of icons already? Use it. Keep its names: content stores `set/name`, and a renamed icon disappears from every page.

## Files

```text
assets/icons/
  the manifest, a JSON file
  one SVG file for each icon
```

The JSON file has the name `manifest`. For a drawing the file name without its ending is the name of the icon, such as `phone` or `clock`. Easy SVG Pro reads `assets/icons` of the active theme and its child theme by itself. Only use drawings the project may use, and note their license in the manifest. Open each file before you add it: no `<script>`, no `<foreignObject>`, no attribute that starts with `on`, no address outside the file. Anyone can open the file directly, and a script in it would run on the domain of the website.

Its content is one object with these keys:

| Key | Value |
|---|---|
| `slug` | the name of the set, here `acme` |
| `label` | the name people see, here `Acme` |
| `icons` | an object: the name of each file without its ending, and for each an object with its `label`, such as `phone` with the label `Phone` |
| `license` | the license of the drawings as text, if you know it |

`slug` is required here. Without it Easy SVG Pro calls the set `theme`, and with the registration below the site offers every icon twice.

Name every file in the manifest. Easy SVG Pro also offers a file the manifest does not name, but the registration below does not know it, and the icon is gone on a site without Easy SVG Pro.

Only files directly in the folder count, a folder inside it is not read. For a second set, name its folder with the filter below and give it a manifest with a `slug` of its own.

In a plugin, name the folder to Easy SVG Pro:

```php
function acme_icon_folder( $folders ) {
	$folders[] = plugin_dir_path( __FILE__ ) . 'icons/acme';

	return $folders;
}
add_filter( 'easy_svg_pro_source_dirs', 'acme_icon_folder' );
```

## Register the set, with or without Easy SVG Pro

Easy SVG Pro hands its sets to WordPress on `init`, priority 11. Come after it and add only what is missing, icon by icon. Do not stop when the set exists: after Easy SVG Pro was switched off, the free Easy SVG keeps the set alive with some of its icons only. Both ways give the same names, so patterns and content never need to know which one ran.

```php
<?php
/** The set as described in the manifest, the only JSON file of the folder and the one place for names and labels. */
function acme_icon_set() {
	static $set = null;

	if ( null === $set ) {
		$files = glob( get_theme_file_path( 'assets/icons' ) . '/*.json' );
		$set   = $files ? (array) wp_json_file_decode( $files[0], array( 'associative' => true ) ) : array();
	}

	return $set + array( 'slug' => 'acme', 'label' => 'Acme', 'icons' => array() );
}

/** Easy SVG Pro registers the folder on priority 11. Without it the theme does. */
function acme_register_icons() {
	$set = acme_icon_set();

	if ( ! function_exists( 'wp_register_icon_collection' ) ) {
		return;
	}

	if ( ! WP_Icon_Collections_Registry::get_instance()->is_registered( $set['slug'] ) ) {
		wp_register_icon_collection( $set['slug'], array( 'label' => $set['label'] ) );
	}

	foreach ( $set['icons'] as $name => $icon ) {
		if ( WP_Icons_Registry::get_instance()->is_registered( $set['slug'] . '/' . $name ) ) {
			continue;
		}

		wp_register_icon(
			$set['slug'] . '/' . $name,
			array(
				'label'     => $icon['label'],
				'file_path' => get_theme_file_path( 'assets/icons/' . $name . '.svg' ),
			)
		);
	}
}
add_action( 'init', 'acme_register_icons', 20 );

/** The picker of Easy SVG Pro, or a list of the same icons. Both store "acme/phone". */
function acme_icon_field() {
	$set   = acme_icon_set();
	$types = apply_filters( 'unleashwp_fields_types', array() );

	if ( ! empty( $types['icon']['active'] ) ) {
		return array( 'type' => 'icon', 'label' => 'Icon', 'collections' => array( $set['slug'] ) );
	}

	$choices = array();
	foreach ( $set['icons'] as $name => $icon ) {
		$choices[ $set['slug'] . '/' . $name ] = $icon['label'];
	}

	return array( 'type' => 'select', 'label' => 'Icon', 'choices' => $choices, 'allow_null' => true );
}
```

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

- **Manage icons**, the icon manager, under **Settings → General**
- **Collections** and **PHP-only blocks**, under **Settings → Features**. **WP-CLI** in the same place is for your check below

If one of them cannot be changed there, the configuration of the site fixes it. Tell the user. Never write a license key anywhere, the user enters it.

## Check

1. With its feature **WP-CLI** on, Easy SVG Pro adds the command `easy-svg` to WP-CLI. Its part `icons` lists the icons and their problems.
2. In the editor, with your own eyes: the field shows the icon with Change and Remove, not a list. Change opens the library, your set is offered once, every line drawing looks like a line drawing. Choose another icon, save, reload, look at the page.
3. Deactivate Easy SVG Pro on the local copy: every icon is still there, and the field is a list.
4. A new or changed file shows up after up to a minute, because Easy SVG Pro remembers what is in the folder. Wait before you look for a mistake.
5. The debug log of WordPress has no "Icon is already registered". If it has, the registration runs before priority 11 or skips the question whether the icon exists.

More for the user to read: [Ship icons from a theme or plugin](https://support.unleash-wp.com/en/api/easy-svg-pro/tutorials/ship-icons-from-a-theme-or-plugin).
