# Field types

Every field is `'name' => array( 'type' => ..., 'label' => ..., ... )`. All types also take `default`, `help`, `required` (locks saving in the editor; on post fields and options also checked on the server) and `conditions`. A block field also takes `'edit_in' => 'sidebar'`, see `SKILL.md`. `toolbar` adds a block toolbar button. `validate` (a callable) works on post fields and options only. `translate` is for Polylang.

`easy_fields_get()` reads from a block, a post or an option. "Stored" is what the block comment holds; post meta and options store numbers and booleans as text.

| Type | `easy_fields_get()` gives | Options | Component |
|---|---|---|---|
| `string`, `integer`, `number`, `boolean` | the value (core control) | `enum` | core's own control, or `TextControl`; `SelectControl` with `enum` |
| `textarea` | text with line breaks; `'html' => true` gives it escaped, with `new_lines` applied | `rows`, `maxlength`, `new_lines` (`''`, `'br'` or `'wpautop'`) | `TextareaControl` |
| `wysiwyg` | HTML through `wp_kses_post()`; `'html' => true` gives it formatted, print it with `wp_kses( $html, easy_fields_printed_html() )` | `tabs`, `toolbar`, `media_upload` | no Gutenberg component: the classic editor of WordPress (TinyMCE) |
| `true_false` | `true` or `false` | `message` | `ToggleControl` |
| `select`, `radio`, `button_group` | the value; `'html' => true` gives the escaped label | `choices` (`value => label`, or a function that returns it), `multiple` (select) | `SelectControl`; `FormTokenField` for `multiple`; `radio`: `RadioControl`; `button_group`: `ToggleGroupControl` |
| `checkbox` | list of values; `'html' => true` gives the escaped labels joined by `, ` | `choices` | `CheckboxControl` |
| `image` | `id`, `url`, `alt`, `width`, `height` or `null`; `'html' => true` gives the escaped `img` | `size`, `mime_types`, `alt_required` | `MediaUpload` and `MediaReplaceFlow` of the block editor, `Button` |
| `file` | `id`, `url`, `filename`, `mime` or `null` | `mime_types` | `MediaUpload` of the block editor, `Card`, `Button` |
| `link` | the URL or `null`; `'format' => 'array'` gives `url`, `title`, `target`; `'html' => true` gives the escaped link | `'with_title' => true` keeps text, new tab; `'appearance' => 'button'` | `LinkControl` of the block editor, `Popover` |
| `color` | CSS color or `null`; `'html' => true` gives it escaped | | the color control of the block editor in a `Dropdown` |
| `date_picker`, `date_time_picker`, `time_picker` | `Y-m-d`, `Y-m-d H:i:s`, `H:i:s` or `null` | | `DatePicker`, `DateTimePicker`, `TimePicker` in a `Dropdown` |
| `oembed` | the address, `''` when empty; `'html' => true` gives the embed, print it with `wp_kses( ..., easy_fields_printed_html() )` | `width`, `height` | `TextControl` with a preview |
| `email`, `url`, `tel` | value or `null`; `'html' => true` gives a finished link with its text escaped, `''` when empty, print it with `wp_kses_post()`; `tel` with `'format' => 'number'` gives the number for your own `tel:` link | | `TextControl` |
| `tab`, `accordion`, `message` | nothing, they group later fields | `label`, `message` | `TabPanel`, `PanelBody` for `accordion`, `Text` for `message` |

Components come from the component library of WordPress, on the page `wp.components`, unless the table says "of the block editor", `wp.blockEditor`. A block with only `string`, `integer`, `number` and `boolean` fields is drawn by WordPress itself; inside Easy Fields' panels, and always when the block sets an `edit_mode` other than `sidebar`, those four use `TextControl`, `NumberControl` or `RangeControl`, and `ToggleControl`.

**A control of your own** (a custom type, see [functions.md](functions.md)): build it from `wp.components`. Rebuild no input, button or popover that WordPress has.

## `string`

Options: `enum`

Core text field for one line of plain text: `easy_fields_get()` removes HTML tags and line breaks. For line breaks take `textarea`, for links or bold text `wysiwyg`. Stored: string. Read: text, `''` when empty. `html`: escaped. With `enum` core shows a select; an entry outside it falls back to the default. Print with `esc_html()`.

```php
'title' => array( 'type' => 'string', 'label' => 'Title', 'default' => 'Hi', 'enum' => array( 'Hi', 'Bye' ) ),
```

## `integer`, `number`

Options: `enum`, `minimum`, `maximum`, `multipleOf`

Core number field; with both `minimum` and `maximum` a slider with `multipleOf` as step. Stored: number (a number in post meta and options is text in the database). Read: `int` or `float`, `null` when empty. `html`: escaped text, `''` when empty. `0` is a value, so compare with `null`. A number outside the limits is not written, the stored one stays.

```php
'count' => array( 'type' => 'integer', 'label' => 'Count', 'minimum' => 1, 'maximum' => 10, 'multipleOf' => 1 ),
'price' => array( 'type' => 'number', 'label' => 'Price', 'enum' => array( 1.5, 2.5 ) ),
```

## `boolean`

Options: none

Core toggle. Stored: boolean (`1` or empty in post meta). Read: `true`, `false` or `null` when never set. `html` gives `''`: test with `if`.

```php
'featured' => array( 'type' => 'boolean', 'label' => 'Featured', 'default' => false ),
```

## `textarea`

Options: `placeholder`, `maxlength`, `rows`, `new_lines`

Stored: string, line breaks kept, no tags. Read: text, `''` when empty. `html`: escaped, then `new_lines` (`''`, `'br'`, `'wpautop'`). A value longer than `maxlength` is dropped whole and reads `''` or the default. `rows` 1 to 50.

```php
'text' => array( 'type' => 'textarea', 'label' => 'Text', 'placeholder' => 'Write', 'maxlength' => 300, 'rows' => 4, 'new_lines' => 'br' ),
```

## `wysiwyg`

Options: `tabs`, `toolbar`, `media_upload`

WordPress classic editor. Stored: HTML as typed for a user with `unfiltered_html`, else through `wp_kses_post()`. Read: cleaned HTML. `html`: formatted like `the_content`, shortcodes and embeds run; print with `wp_kses( $html, easy_fields_printed_html() )`. `tabs`: `all`, `visual`, `text`. `toolbar`: `full`, `basic` or a list of button names.

```php
'body' => array( 'type' => 'wysiwyg', 'label' => 'Body', 'tabs' => 'visual', 'toolbar' => 'basic', 'media_upload' => false ),
```

## `true_false`

Options: `message`

Toggle with a text beside it. Stored: boolean. Read: `true` or `false` (never `null`). `html` gives `''`. In `conditions` it is `'1'`.

```php
'show' => array( 'type' => 'true_false', 'label' => 'Show button', 'message' => 'Yes, show it' ),
```

## `select`

Options: `choices`, `allow_null`, `placeholder`, `multiple`

`choices`: `value => label`, a list of values, or `value`/`label` pairs. Stored: string; with `multiple => true` a list. Read: the value (`''` or `array()` when empty or unknown); `format` `label` or `array` gives labels. `html`: escaped labels joined by `, `. `required` and `allow_null` contradict.

```php
'size' => array( 'type' => 'select', 'label' => 'Size', 'choices' => array( 's' => 'Small', 'l' => 'Large' ), 'allow_null' => true, 'placeholder' => 'Choose', 'multiple' => false ),
```

**Choices from the database**, such as posts or terms: give `choices` a function instead of a list. This goes for `radio`, `button_group` and `checkbox` too.

```php
'people' => array(
	'type'     => 'select',
	'multiple' => true,
	'label'    => 'People',
	'choices'  => static fn() => wp_list_pluck( get_posts( array( 'post_type' => 'person', 'numberposts' => 200 ) ), 'post_title', 'ID' ),
),
```

- Only a function written like this one runs. The name of a function as text, such as `'date'`, is never called.
- Never put `get_posts()` straight into the array: a definition is read on every request, the function only where someone edits or writes, or when you ask for labels.
- Return only entries editors may see. They appear in the editor and in the replies of the abilities.
- On the page the list is not loaded, so a stored choice may be gone. Check it before you print: `get_post( (int) $id )` exists and its `post_status` is `publish`, or `get_term()` gives a `WP_Term`.

## `radio`, `button_group`

Options: `choices`, `allow_null`

One of the `choices`, shown as radio buttons or a button row. Stored: string. Read and `html` as `select`.

```php
'side' => array( 'type' => 'radio', 'label' => 'Side', 'choices' => array( 's' => 'Small', 'l' => 'Large' ), 'allow_null' => true ),
'align' => array( 'type' => 'button_group', 'label' => 'Align', 'choices' => array( 's' => 'Small', 'l' => 'Large' ) ),
```

## `checkbox`

Options: `choices`, `layout`

Several of the `choices`. Stored: list of values. Read: list, `array()` when empty; unknown values are left out. `html`: escaped labels joined by `, `. `layout`: `vertical` or `horizontal`.

```php
'days' => array( 'type' => 'checkbox', 'label' => 'Days', 'choices' => array( 's' => 'Small', 'l' => 'Large' ), 'layout' => 'horizontal' ),
```

## `image`

Options: `size`, `mime_types`, `alt_required`

Media library picture. Stored: attachment ID (integer). Read: `id`, `url`, `alt`, `width`, `height` or `null` (also when the file is gone, private or not allowed). `size` default `large`. `html`: a finished `img`, `''` when empty, with `attr` for attributes. `alt_required` asks in the editor for alt text.

```php
'photo' => array( 'type' => 'image', 'label' => 'Photo', 'size' => 'medium', 'mime_types' => array( 'image/jpeg', 'image/png' ), 'alt_required' => true ),
```

## `file`

Options: `mime_types`

Media library file. Stored: attachment ID. Read: `id`, `url`, `filename`, `mime` or `null`. `html`: a link with type and size, `''` when empty.

```php
'flyer' => array( 'type' => 'file', 'label' => 'Flyer', 'mime_types' => array( 'application/pdf' ) ),
```

## `link`

Options: `with_title`, `appearance`

Core link control. Stored: the address as string; with `with_title => true` an object `url`, `title`, `opensInNewTab` (an older string still reads). Read: the address or `null`; `format => array` gives `url`, `title`, `target`. `html`: a finished escaped link (`rel="noopener"` for a new tab), `''` when empty. `appearance`: `inline` or `button` in the editor. With `button` a chosen link is one row with its text and address, and a click opens its settings. It changes nothing on the page. Print an address with `esc_url()`.

```php
'more' => array( 'type' => 'link', 'label' => 'Link', 'with_title' => true, 'appearance' => 'button' ),
```

## `color`

Options: `gradients`, `custom`

Theme colors. Stored: `var:preset|color|slug`; with `custom` a hex color, with `gradients` gradients. Read: CSS such as `var(--wp--preset--color--base)` or `null`. `html`: escaped. Put it in `style="background: ..."` through `esc_attr()`.

```php
'bg' => array( 'type' => 'color', 'label' => 'Background', 'gradients' => true, 'custom' => true ),
```

## `date_picker`, `date_time_picker`

Options: `first_day`

Stored: `Y-m-d` or `Y-m-d H:i:s` on the site clock. Read: that string or `null`; `format` gives a formatted date. `html`: the site formats, escaped, `null` when empty. `first_day` 0 (Sunday) to 6. Other shapes are refused.

```php
'day' => array( 'type' => 'date_picker', 'label' => 'Day', 'first_day' => 1 ),
'start' => array( 'type' => 'date_time_picker', 'label' => 'Start', 'first_day' => 1 ),
```

## `time_picker`

Options: none

Stored: `H:i:s`. Read: that string or `null`; `format` formats it. `html`: the site time format, `null` when empty.

```php
'opens' => array( 'type' => 'time_picker', 'label' => 'Opens' ),
```

## `oembed`

Options: `width`, `height`

An `http` or `https` address. Stored: string. Read: the address, `''` when empty. `html`: WordPress's embed of it; print with `wp_kses( $html, easy_fields_printed_html() )`, which allows the `iframe`.

```php
'video' => array( 'type' => 'oembed', 'label' => 'Video', 'width' => 640, 'height' => 360 ),
```

## `email`, `url`, `tel`

Options: none

Stored: trimmed string (email up to 254, url 2048, tel 40 characters). On post fields and options a value in the wrong form is refused with a message and the stored one stays. In a block it reads as empty. Read: the value or `null`. `html`: a finished `mailto:`, `tel:` or web link, `''` when empty; print with `wp_kses_post()`. `tel` with `format => number` gives the digits for your own link. `url` takes `http`, `https`, `mailto`, `tel`.

```php
'mail' => array( 'type' => 'email', 'label' => 'Email' ),
'site' => array( 'type' => 'url', 'label' => 'Website' ),
'phone' => array( 'type' => 'tel', 'label' => 'Phone' ),
```

## `tab`, `accordion`

Options: `label`, `placement`, `open`

Group the fields that follow them, up to the next one. They store nothing and read `null`. `placement` (`top`, `left`) is for tabs, `open` for accordions. `label` is required.

```php
't1' => array( 'type' => 'tab', 'label' => 'Content', 'placement' => 'top' ),
'title' => array( 'type' => 'string', 'label' => 'Title' ),
'a1' => array( 'type' => 'accordion', 'label' => 'More', 'open' => false ),
'note' => array( 'type' => 'string', 'label' => 'Note' ),
```

## `message`

Options: `message`, `label`

A text for editors. Stores nothing, reads `null`. `message` is required.

```php
'info' => array( 'type' => 'message', 'label' => 'Tip', 'message' => 'Use a square picture.' ),
```
