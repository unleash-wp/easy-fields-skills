# How Easy Fields works

## Parts

- The plugin brings the field types, the folders and the abilities. It loads a shared library on `plugins_loaded`. Its functions do not exist while plugin files are being loaded: check `function_exists()` inside a hook or a render, never at the top of a plugin file.
- WordPress does the rest: PHP-only blocks with `supports.autoRegister`, block attributes, the server preview, post meta, options and the REST API.

## From a definition to a block

1. You register a block with `register_block_type()` and add `easy_fields`, to a PHP definition or to the call for a `block.json` folder. A `blocks/<slug>/block.php` folder is a shortcut that registers for you.
2. The filter `register_block_type_args` turns each field into a block attribute, before WordPress marks which attributes get a control. Custom types get a marker `unleashwp` with their options. `autoRegister` is switched on if you did not set it, `supports.html` is always off.
3. After WordPress, Easy Fields takes its fields off core's generated controls and remembers them for the editor.
4. `easy_fields_extend_block()` adds attributes to another block, also one that is registered later.
5. In the editor a script draws the fields with WordPress components. Only the scripts of the types in use are loaded.
6. On the page `render_callback` (or `render.php`) gets `$attributes` and `$block`. WordPress drops a value its attribute schema refuses and puts the default there. `easy_fields_get()` then cleans the value by its type and returns data.

## Folders

`blocks/<slug>/block.php` and `fields/<post-type>/<field>/field.php` are read on `init` from the child theme, the theme and the folders from the two filters. The list is cached in the option `easy_fields_folders` and is rebuilt when a folder time or a file's time or size changes. A file must end with a `return` of an array at the top level, or it is not run.

## Post fields

`easy_fields_register_group()` becomes `register_post_meta()` with `single`, `show_in_rest`, a sanitizer and an auth check for `edit_post`. `custom-fields` support is added to the post type. Without `'public' => true` the value is in the REST API only for who may edit. The editor draws the group in the sidebar, below the content (`position` `main`) or as rows (`style` `rows`). A save goes through the REST API of the post, where `required` and `validate` are checked.

## Options pages

Each field is one option named `<post_id>_<field>`, with a reference option `_<post_id>_<field>`. The page saves through its own REST route, allowed to the page's `capability` (default `manage_options`). An option that exists without the reference is treated as someone else's and is not written.

## Cleaning and checks

| When | What runs |
|---|---|
| Block render | core's schema, then the type's cleaning in `easy_fields_get()` |
| Post meta write | the type's sanitizer, and a value it refuses leaves the stored one as it is; over REST also `required`, `validate` and the type's refusal text |
| Options write | `required`, `validate`, then the sanitizer |
| On request | the check of Easy Fields (definitions), with its option `content` (stored values) |

A block has no server check when it is saved: `validate` does nothing there and `required` only locks saving in the editor.
