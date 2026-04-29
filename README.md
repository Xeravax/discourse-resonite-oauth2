## discourse-resonite-oauth2

Discourse plugin for logging in with a [Resonite](https://resonite.com/) account via [OAuth / OpenID Connect](https://wiki.resonite.com/OAuth) on `account.resonite.com`. It is its own plugin (`discourse-resonite-oauth2`, provider **`resonite_oauth2`**): there is **no** migration or compatibility bridge from Discourse’s built-in `discourse-oauth2-basic`—those are separate installs with different callbacks and settings keys.

### Install

Clone or extract this repository under your Discourse plugins directory as **`discourse-resonite-oauth2`** (folder name must match the plugin id expected by Discourse):

```
cd /var/discourse
# or your Discourse container equivalent
```

Then add `discourse-resonite-oauth2` to your `app.yml` `plugins:` section (or symlink into `plugins/discourse-resonite-oauth2`), rebuild, and configure Admin → Settings → **Resonite login**.

### Redirect URI

Register this URL with Yellow Dog Man when you request OAuth credentials (see the wiki):

`https://YOUR_DISCOURSE_HOST/auth/resonite_oauth2/callback`

### Site settings

All settings use the prefix **`resonite_oauth2_`**. Defaults target Resonite’s OIDC endpoints (see [discovery](https://account.resonite.com/.well-known/openid-configuration)):

- Enable **`resonite_oauth2_enabled`**
- Set **`resonite_oauth2_client_id`** and **`resonite_oauth2_client_secret`**
- **`resonite_oauth2_callback_user_id_path`** defaults to **`id_token.sub`** (requires the `openid` scope so the token response includes `id_token`)
- User profile JSON comes from **`resonite_oauth2_user_json_url`** (default: `/connect/userinfo`)

Optional: use **`https://account.resonite.com/api/user/profile`** instead and set **`resonite_oauth2_json_*_path`** to match the Resonite user JSON (camelCase), e.g. `id`, `username`, `email`, `profile.iconUrl`, `isVerified`.

### Replacing discourse-oauth2-basic manually

If you move a forum from `discourse-oauth2-basic` to this plugin, Discourse will treat it as a **new** login method: users must link accounts again (or you maintain custom DB/scripts yourself). Register a **new** redirect URI (`…/auth/resonite_oauth2/callback`) with Resonite alongside your existing app credentials if your IdP allows multiple callbacks.

### Tests

From your Discourse root:

```
LOAD_PLUGINS=1 bundle exec rspec plugins/discourse-resonite-oauth2/spec/plugin_spec.rb
```

### License

MIT (inherits from discourse-oauth2-basic)
