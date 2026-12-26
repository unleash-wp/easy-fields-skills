# Keep the content safe

Values live in post content (block fields), post meta (post fields) and options (options pages). A definition decides what is read and what the editor writes back. A careless change does not touch the database at once, it loses the value at the next save.

**Before a risky change:** say what can be lost, ask for a yes, and ask for a current backup (database). Run the check of Easy Fields with its option `content` before and after; it only reads. It names stored values a definition no longer accepts, and block values no field defines. It skips blocks whose fields are all plain `string`, `integer`, `number` or `boolean`. A clean result says nothing about them, search the post content for the old name.

## What happens to a stored value

| Change | Page (render) | Editor on the next save | Verdict |
|---|---|---|---|
| Label, help, order, tab, `edit_mode` | unchanged | unchanged | safe |
| New field | default or empty | stored when changed | safe |
| `string` to `textarea`, `select` that holds every used value, `link` | kept | kept | safe |
| `boolean` to `true_false` | kept | kept | safe |
| Field renamed | the new name is empty; the old value is still in the block | **old value dropped** | recipe 1 |
| Field removed | gone from your output | **value dropped** from the block; post meta and options stay in the database | recipe 2 |
| `string` to `integer`, `image`; `link` with title to plain `link` | empty, or the default | **value dropped** | recipe 3 |
| Choice removed from `select`, `radio`, `button_group` | empty, or the default | **value dropped** | recipe 4 |
| Choice removed from `checkbox` or `select` with `multiple` | the other choices | stays stored, but no longer counts | recipe 4 |
| `select` to `multiple` | empty list | **value dropped** | recipe 3 |
| `maxlength` lowered | a longer value reads as `''` or the default, whole, not cut | stays in the block until edited | recipe 4 |
| `default` changed | every block that never stored the value shows the new one | the same | ask first |
| `required` added | unchanged | saving is blocked until the field is filled | ask first |
| Block renamed | the old blocks show nothing | the old blocks are unknown | do not |
| Post type, `post_id` of an options page, field key of meta or options | old values are not read | old values stay under the old key | recipe 1 |

Post fields and options differ from block fields: the old row stays in the database until something writes the key. `update_post_meta()` with a value the field refuses, such as a text for a number, a number outside `minimum` and `maximum` or a choice that does not exist, changes nothing: the stored value stays. An empty value clears the field. Read the value back after a script, because `update_post_meta()` does not say why nothing was written.

## Recipes

1. **Rename.** Do not. Change the `label` instead. If the name must change, keep the old field, add the new one, and read `new ?: old` in the render. Move values with a reviewed one-off script on a copy of the site, then remove the old field only after the check with `content` is clean and, for a block with only plain fields, a search of the post content no longer finds the old name.
2. **Remove.** Take it out of the output first and leave the definition in place. Remove the definition only when the user says the values may go.
3. **Change the type.** Add a new field under a new name. Keep the old one and fall back to it until editors have filled the new one.
4. **Remove a choice or tighten a limit.** Keep the old choice, or first change the stored values, then remove it. The check with `content` lists who still holds it, except in blocks with only plain fields: search those.

## Without Easy Fields

- Block attributes, post meta and options stay in the database.

What happens to block fields depends on whether the editor still knows the block. It writes the values it knows, as soon as any block of the post is edited and the post is saved.

| The block | On the page | Save in the editor |
|---|---|---|
| `register_block_type()` in PHP without your own `autoRegister`, or a folder block | what your guarded render prints; a folder block prints nothing | **kept**: the editor does not know the block and leaves it as it is |
| Your own `autoRegister`, fields only through `easy_fields`, the post saved since the block got its fields | your output without them | **kept**: the copy in `metadata` brings them back |
| The same, not saved since then | your output without them | **values dropped** |
| Your own `autoRegister` and `inner_blocks` | the inner blocks inside your output | **inner blocks dropped**: never set it there |
| Your own `autoRegister` and the filter from [existing-blocks.md](existing-blocks.md) | your output without them | **kept** |
| Fields added with `easy_fields_extend_block()` | as before, without them | kept: the copy in `metadata` brings them back |

- The copy is made at every save of the post while Easy Fields is active: in the editor, over the REST API, by an ability, with WP-CLI or with `wp_update_post()`. Save posts that already hold such a block once before you switch the plugin off, in the editor together with another change such as the title, or with `wp_update_post()`. With version 1.0.0 of the plugin the editor does not offer **Save** when only field values of such a block changed, and they are lost: [existing-blocks.md](existing-blocks.md) says what to do. Only a write straight into the database makes no copy.
- Post meta written while the plugin is off is stored as sent, with no cleaning.
- With the plugin off, a field group made in the admin stays too, with all its values. Its fields are gone from the editor until the plugin is back, and a paragraph or heading connected to a field shows its own text.

## Before the user saves in the editor

After a change of definitions, a post that is opened shows only what the definitions know. Saving writes exactly that. If something is missing on screen that should be there, close without saving and fix the definition.
