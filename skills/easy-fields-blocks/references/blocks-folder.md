# One folder per block

A block can also be a folder. It registers itself, so it needs no `block.json` and no `register_block_type()`. This is the normal way for a new block. A project that registers its blocks with `register_block_type()` stays with that.

```
<theme>/blocks/<slug>/block.php   returns the block args with `easy_fields`
<theme>/blocks/<slug>/render.php  renders with core's $attributes, $content, $block
```

- Put it in the active theme (a child theme wins). For a plugin add the folder: `add_filter( 'easy_fields_block_folders', fn( $dirs ) => array_merge( $dirs, array( __DIR__ . '/blocks' ) ) );`
- Every folder directly in `blocks/` needs a `block.php`. Without one the check of Easy Fields reports `folder_missing_file` and ends with 1. What several blocks share, and the files of blocks you register yourself, stand elsewhere, such as in `assets/` or `inc/`.
- Set `name` (`acme/card`), else the namespace is the parent theme's folder.
- `return` the array last: not in both branches of an `if`, no function after it. Else nothing loads.
- Do not set `autoRegister`: Easy Fields does.
- CSS of one block: `'style' => 'file:./style.css'`.
- Do not register the same name with your own `register_block_type()` too: one of the two is refused.
- Without Easy Fields a folder block shows nothing and keeps its values.
- Run the check of Easy Fields with the path of the block folder, see "Check before you are done" in [SKILL.md](../SKILL.md).

## Examples

`blocks/teaser/block.php`

```php
<?php
// Teaser: an image and a title that links.

return array(
	'name'        => 'acme/teaser',
	'title'       => 'Teaser',
	'description' => 'A picture and a title that links.',
	'category'    => 'design',
	'icon'        => 'format-image',
	'example'     => array( 'attributes' => array( 'title' => 'Our workshop' ) ),
	'edit_mode'   => 'panel',
	'easy_fields' => array(
		'title' => array( 'type' => 'string', 'label' => 'Title' ),
		'image' => array( 'type' => 'image', 'label' => 'Image', 'size' => 'medium' ),
		// The title of the teaser is the text of the link, so no 'with_title' here.
		'link'  => array( 'type' => 'link', 'label' => 'Link' ),
	),
);
```

`blocks/teaser/render.php`

```php
<?php
defined( 'ABSPATH' ) || exit;

$acme_title = (string) easy_fields_get( 'title', $block );
$acme_url   = esc_url( (string) easy_fields_get( 'link', $block ) );
?>
<div <?php echo get_block_wrapper_attributes(); ?>>
	<?php echo easy_fields_get( 'image', $block, array( 'html' => true ) ); ?>
	<?php if ( '' !== $acme_title ) : ?>
		<h3>
			<?php if ( '' !== $acme_url ) : ?>
				<a href="<?php echo $acme_url; ?>"><?php echo esc_html( $acme_title ); ?></a>
			<?php else : ?>
				<?php echo esc_html( $acme_title ); ?>
			<?php endif; ?>
		</h3>
	<?php endif; ?>
</div>
```

`blocks/cta/block.php`

```php
<?php
// Call to action: the button link shows only while "Show button" is on.

$acme_when_on = array( array( array( 'field' => 'show_button', 'operator' => '==', 'value' => '1' ) ) );

return array(
	'name'        => 'acme/cta',
	'title'       => 'Call to action',
	'description' => 'A line of text with a button.',
	'category'    => 'design',
	'icon'        => 'megaphone',
	'example'     => array( 'attributes' => array( 'title' => 'Visit us' ) ),
	'edit_mode'   => 'panel',
	'easy_fields' => array(
		'title'       => array( 'type' => 'string', 'label' => 'Title' ),
		'show_button' => array( 'type' => 'true_false', 'label' => 'Show button' ),
		'link'        => array( 'type' => 'link', 'label' => 'Button link', 'with_title' => true, 'conditions' => $acme_when_on ),
	),
);
```

`blocks/cta/render.php`

```php
<?php
defined( 'ABSPATH' ) || exit;

$acme_link = (array) easy_fields_get( 'link', $block, array( 'format' => 'array' ) );
$acme_text = (string) ( ( $acme_link['title'] ?? '' ) ?: ( $acme_link['url'] ?? '' ) );
$acme_url  = esc_url( (string) ( $acme_link['url'] ?? '' ) );
$acme_tab  = '_blank' === ( $acme_link['target'] ?? '' ) ? ' target="_blank" rel="noopener"' : '';
// Conditions only hide fields in the editor; switch and address decide the output.
$acme_show = easy_fields_get( 'show_button', $block ) && '' !== $acme_url;
?>
<div <?php echo get_block_wrapper_attributes(); ?>>
	<h2><?php echo esc_html( (string) easy_fields_get( 'title', $block ) ); ?></h2>
	<?php if ( $acme_show ) : ?>
		<a class="wp-element-button" href="<?php echo $acme_url; ?>"<?php echo $acme_tab; ?>><?php echo esc_html( $acme_text ); ?></a>
	<?php endif; ?>
</div>
```
